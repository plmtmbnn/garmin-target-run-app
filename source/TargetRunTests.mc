import Toybox.Test;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;
import Toybox.WatchUi;

(:test)
class TestSession {
    var recording = true;
    var laps = 0;
    var saveOk = true;
    var discardOk = true;
    var stopOk = true;
    var startOk = true;
    var lapOk = true;
    function isRecording() { return recording; }
    function addLap() { if (!lapOk) { return false; } laps += 1; return true; }
    function stop() { if (!stopOk) { return false; } recording = false; return true; }
    function start() { if (!startOk) { return false; } recording = true; return true; }
    function save() { return saveOk; }
    function discard() { return discardOk; }
}

(:test)
class TestInfo {
    var elapsedDistance = null;
    var timerTime = null;
    var currentHeartRate = null;
    var averageHeartRate = null;
    var currentSpeed = null;
}

(:test)
class TestRunView extends TargetRunView {
    var pulses = 0;
    var completions = 0;
    function initialize() { TargetRunView.initialize(); }
    function feedback(completed) { if (completed) { completions += 1; } else { pulses += 1; } }
    function refresh() {
        if (startedAt != null) { currentElapsed = Time.now().subtract(startedAt).value(); }
        if (currentElapsed - lastPaceAt >= 5) { calculatePace(); }
        checkAutoLap();
        checkGoal();
    }
}

(:test)
class TestNoGpsView extends TargetRunView {
    function initialize() { TargetRunView.initialize(); }
    function onPosition(info as Position.Info) as Void { gpsFixAt = null; }
}

// Supply a fixture fix while exercising a real disposable simulator recording.
(:test)
class TestStartView extends TestRunView {
    function initialize() { TestRunView.initialize(); }
    function onPosition(info as Position.Info) as Void { gpsFixAt = Time.now(); }
}

(:test)
function nativeStartResetsGoalAndConfirmsOnce(logger) {
    var v = new TestStartView();
    v.goalAnnounced = true;
    v.page = 3;
    v.startRun();
    Test.assert(v.mode == 1 && v.session != null && v.session.isRecording());
    Test.assert(!v.goalAnnounced);
    Test.assertEqual(v.page, 0);
    Test.assertEqual(v.pulses, 1);
    v.startRun();
    Test.assertEqual(v.pulses, 1);
    v.page = 2;
    v.togglePause();
    Test.assertEqual(v.mode, 2);
    v.togglePause();
    Test.assertEqual(v.mode, 1);
    Test.assertEqual(v.page, 2);
    Test.assertEqual(v.pulses, 3);
    Test.assert(v.finish(false));
    return true;
}

(:test)
function gpsFreshnessAndStartGuard(logger) {
    var v = new TestNoGpsView();
    Test.assert(!v.gpsReady());
    v.gpsFixAt = Time.now();
    Test.assert(v.gpsReady());
    v.gpsFixAt = new Time.Moment(Time.now().value() - 11);
    Test.assert(!v.gpsReady());
    v.gpsFixAt = new Time.Moment(Time.now().value() + 60);
    Test.assert(!v.gpsReady());
    // Reject Start even if the simulator itself is currently streaming a good fix.
    v.startRun();
    Test.assert(v.mode == 0 && v.session == null);
    return true;
}

(:test)
function requiredPaceAndTargetStatus(logger) {
    var v = new TargetRunView();
    v.currentDistance = 2000.0;
    v.currentElapsed = 500;
    v.calculatePace();
    Test.assertEqual(v.lastPace, "5:13");
    Test.assertEqual(v.targetLabel(), "Ahead");
    Test.assertEqual(v.targetValue(), "1:40");
    v.currentElapsed = 700;
    Test.assertEqual(v.targetLabel(), "Behind");
    Test.assertEqual(v.targetValue(), "1:40");
    v.currentElapsed = 600;
    Test.assertEqual(v.targetLabel(), "On target");
    Test.assertEqual(v.targetValue(), "0:00");
    v.currentElapsed = 3001;
    v.calculatePace();
    Test.assertEqual(v.lastPace, "Over time");
    Test.assertEqual(v.targetState(), "Over time");
    v.currentDistance = 10000;
    v.calculatePace();
    Test.assertEqual(v.lastPace, "Finished");
    Test.assertEqual(v.targetState(), "Finished");
    Test.assertEqual(v.clock(86400), "24:00:00");
    return true;
}

(:test)
function pausedTimeAndFiveSecondCadence(logger) {
    var v = new TestRunView();
    v.session = new TestSession();
    v.mode = 1;
    v.startedAt = new Time.Moment(Time.now().value() - 100);
    v.togglePause();
    Test.assertEqual(v.mode, 2);
    v.lastPace = "sentinel";
    v.lastPaceAt = v.currentElapsed;
    v.startedAt = new Time.Moment(Time.now().value() - 104);
    v.refresh();
    Test.assertEqual(v.lastPace, "sentinel");
    v.startedAt = new Time.Moment(Time.now().value() - 105);
    v.refresh();
    Test.assertEqual(v.currentElapsed, 105);
    Test.assertEqual(v.lastPace, "4:50");
    Test.assertEqual(v.activeSeconds, 0);
    v.togglePause();
    Test.assertEqual(v.mode, 1);
    Test.assert(v.session.isRecording());
    return true;
}

(:test)
function autoAndManualLapsPreserveTarget(logger) {
    var v = new TestRunView();
    v.session = new TestSession();
    v.mode = 1;
    v.currentDistance = 600.0;
    v.activeSeconds = 180;
    Test.assert(v.markLap("Manual lap"));
    Test.assertEqual(v.nextAutoLap, 1000.0);
    v.currentDistance = 1002.0;
    v.activeSeconds = 300;
    v.checkAutoLap();
    Test.assertEqual(v.session.laps, 2);
    Test.assertEqual(v.lapNumber, 3);
    Test.assertEqual(v.nextAutoLap, 2000.0);
    Test.assert(!v.markLap("Manual lap"));
    v.currentDistance = 2001.0;
    v.checkAutoLap();
    Test.assertEqual(v.session.laps, 3);
    Test.assertEqual(v.distanceMeters, 10000);
    Test.assertEqual(v.targetSeconds, 3000);
    v.mode = 2;
    v.currentDistance = 3001.0;
    v.checkAutoLap();
    Test.assertEqual(v.session.laps, 3);
    return true;
}

(:test)
function swipesOnlyChangePages(logger) {
    var v = new TargetRunView();
    v.session = new TestSession();
    v.mode = 1;
    var controls = new TargetRunControls(v);
    for (var nextPage = 1; nextPage <= v.PAGE_COUNT; nextPage += 1) {
        controls.onNextPage();
        Test.assertEqual(v.page, nextPage % v.PAGE_COUNT);
    }
    controls.onPreviousPage();
    Test.assertEqual(v.page, v.PAGE_COUNT - 1);
    var directions = [WatchUi.SWIPE_UP, WatchUi.SWIPE_LEFT, WatchUi.SWIPE_DOWN, WatchUi.SWIPE_RIGHT];
    for (var i = 0; i < directions.size(); i += 1) {
        var oldPage = v.page;
        controls.advance(directions[i]);
        Test.assert(v.page != oldPage);
        Test.assertEqual(v.mode, 1);
        Test.assertEqual(v.session.laps, 0);
    }
    v.mode = 2;
    controls.advance(WatchUi.SWIPE_RIGHT);
    Test.assertEqual(v.mode, 2);
    var page = v.page;
    controls.onBack();
    Test.assert(v.page != page);
    Test.assertEqual(v.mode, 2);
    Test.assertEqual(v.session.laps, 0);
    return true;
}

(:test)
class TestFeedbackSettings {
    var vibrateOn = true;
    var doNotDisturb = false;
}

(:test)
function persistentStatusAndFeedback(logger) {
    var v = new TestRunView();
    v.mode = 2;
    v.notify("Auto lap 1");
    Test.assertEqual(v.runStatus(), "Paused, no GPS");
    v.gpsFixAt = Time.now();
    Test.assertEqual(v.runStatus(), "Paused");
    v.mode = 1;
    Test.assertEqual(v.runStatus(), "Recording");
    v.gpsFixAt = null;
    Test.assertEqual(v.runStatus(), "Run / GPS lost");
    v.session = new TestSession();
    v.page = 2;
    v.togglePause();
    v.togglePause();
    Test.assertEqual(v.page, 2);
    Test.assertEqual(v.pulses, 2);
    v.session.stopOk = false;
    v.togglePause();
    Test.assertEqual(v.mode, 1);
    Test.assertEqual(v.pulses, 2);
    v.currentDistance = 500;
    v.session.lapOk = false;
    Test.assert(!v.markLap("Manual lap"));
    Test.assertEqual(v.pulses, 2);
    v.session.lapOk = true;
    Test.assert(v.markLap("Manual lap"));
    Test.assertEqual(v.pulses, 3);
    v.currentDistance = v.distanceMeters;
    v.checkAutoLap();
    v.checkGoal();
    v.checkGoal();
    Test.assertEqual(v.pulses, 3);
    Test.assertEqual(v.completions, 1);
    var settings = new TestFeedbackSettings();
    Test.assertEqual(v.feedbackAllowed(settings), Attention has :vibrate);
    settings.vibrateOn = false;
    Test.assert(!v.feedbackAllowed(settings));
    settings.vibrateOn = true;
    settings.doNotDisturb = true;
    Test.assert(!v.feedbackAllowed(settings));
    return true;
}

// Use actual device font metrics to catch clipping and label/value collisions.
(:test)
class TestLayoutView extends TargetRunView {
    var boxes as Lang.Array<Lang.Array> = [];
    var drawn = [];
    var metricCount = 0;
    function initialize() { TargetRunView.initialize(); }
    function render(dc) {
        boxes = []; drawn = []; metricCount = 0; onUpdate(dc);
        Test.assertMessage(metricCount <= 3, "More than three stats on page " + page);
    }
    function heroMetric(dc, cx, label, value, numeric) {
        metricCount += 1;
        var font = fittedFont(dc, cx, 166, numeric ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_LARGE, value, 310, 100);
        Test.assertMessage(dc.getFontHeight(font) > dc.getFontHeight(Graphics.FONT_XTINY), "Hero smaller than label: " + value);
        TargetRunView.heroMetric(dc, cx, label, value, numeric);
    }
    function runMetric(dc, x, y, label, value) {
        metricCount += 1;
        var font = fittedFont(dc, x, y, Graphics.FONT_NUMBER_MILD, supportValue(value), 148, 56);
        var labelFont = fittedFont(dc, x, y + 44, Graphics.FONT_XTINY, label, 148, 32);
        Test.assertMessage(dc.getFontHeight(font) > dc.getFontHeight(labelFont), "Stat smaller than label: " + value);
        TargetRunView.runMetric(dc, x, y, label, value);
    }
    function fittedText(dc, x, y, preferred, value, color, maxWidth, maxHeight) {
        var font = fittedFont(dc, x, y, preferred, value, maxWidth, maxHeight);
        var width = dc.getTextWidthInPixels(value, font);
        var height = dc.getFontHeight(font);
        var dx = (x - 195).abs() + width / 2.0;
        var dy = (y - 195).abs() + height / 2.0;
        if (dx * dx + dy * dy > 187 * 187) {
            Test.assertMessage(false, "Round bounds: " + value + " at " + x + "," + y + " size " + width + "," + height);
        }
        var box = [x - width / 2.0, y - height / 2.0, x + width / 2.0, y + height / 2.0];
        for (var i = 0; i < boxes.size(); i += 1) {
            var other = boxes[i] as Lang.Array;
            Test.assertMessage(box[0] >= other[2] || box[2] <= other[0] || box[1] >= other[3] || box[3] <= other[1],
                "Text overlap: " + value + " at " + x + "," + y);
        }
        boxes.add(box);
        drawn.add(value);
        TargetRunView.fittedText(dc, x, y, preferred, value, color, maxWidth, maxHeight);
    }
}

(:test)
function roundLayoutAndLongValues(logger) {
    var bitmap = Graphics.createBufferedBitmap({:width => 390, :height => 390});
    var dc = bitmap.get().getDc();
    var v = new TestLayoutView();
    v.mode = 2;
    v.targetSeconds = 86400;
    v.currentElapsed = 86400;
    v.currentDistance = 0.5;
    v.activeSeconds = 86400;
    v.lapNumber = 99999;
    v.lastPace = "24:00:00";
    v.notify("Distance reached");
    for (var page = 0; page < v.PAGE_COUNT; page += 1) { v.page = page; v.render(dc); }
    Test.assert(v.drawn.indexOf("Paused, no GPS") >= 0);
    Test.assert(v.drawn.indexOf("Distance reached") >= 0);
    v.page = 0;
    v.render(dc);
    Test.assert(v.drawn.indexOf("Over time") >= 0);
    v.currentElapsed = 1;
    v.render(dc);
    v.currentDistance = v.distanceMeters;
    v.render(dc);
    Test.assert(v.drawn.indexOf("Finished") >= 0);
    v.currentDistance = 100000;
    v.currentElapsed = 864000;
    v.activeSeconds = 864000;
    v.currentHr = 250;
    v.averageHr = 250;
    v.currentSpeed = 0.01;
    for (var detailPage = 0; detailPage < v.PAGE_COUNT; detailPage += 1) { v.page = detailPage; v.render(dc); }
    v.mode = 1;
    v.gpsFixAt = Time.now();
    v.currentDistance = 2000;
    v.currentElapsed = 500;
    v.targetSeconds = 3000;
    v.page = 0;
    v.calculatePace();
    v.render(dc);
    Test.assert(v.drawn.indexOf("Ahead") >= 0);
    Test.assert(v.drawn.indexOf("1:40") >= 0);
    v.page = 2;
    v.render(dc);
    Test.assert(v.drawn.indexOf("5:13") >= 0);
    v.page = 0;
    v.currentElapsed = 700;
    v.render(dc);
    Test.assert(v.drawn.indexOf("Behind") >= 0);
    v.currentElapsed = 600;
    v.render(dc);
    Test.assert(v.drawn.indexOf("On target") >= 0);
    v.mode = 2;
    v.gpsFixAt = null;
    v.distanceMeters = 100000;
    v.targetSeconds = 86400;
    v.currentElapsed = 0;
    v.currentDistance = 0;
    v.render(dc);
    v.messageUntil = 0;
    for (var quietPage = 0; quietPage < v.PAGE_COUNT; quietPage += 1) { v.page = quietPage; v.render(dc); }
    v.mode = 0;
    v.render(dc);
    v.editing = true;
    v.selected = 0;
    v.render(dc);
    v.selected = 1;
    v.render(dc);
    return true;
}

(:test)
class TestArcDc {
    var sweeps as Lang.Array<Lang.Number> = [];
    function setPenWidth(width) {}
    function setColor(foreground, background) {}
    function drawArc(x, y, radius, direction, start, end) {
        sweeps.add((start - end).toNumber());
    }
}

(:test)
function progressArcClampsToDistance(logger) {
    var v = new TargetRunView();
    v.currentDistance = -1;
    Test.assertEqual(v.distanceProgress(), 0.0);
    v.currentDistance = 5000;
    Test.assertEqual(v.distanceProgress(), 0.5);
    v.currentDistance = 15000;
    Test.assertEqual(v.distanceProgress(), 1.0);
    var dc = new TestArcDc();
    v.currentDistance = 0.00001;
    v.drawProgress(dc, 195);
    Test.assertEqual(dc.sweeps.size(), 1);
    v.currentDistance = 5000;
    v.drawProgress(dc, 195);
    Test.assertEqual(dc.sweeps[2], 135);
    v.currentDistance = 15000;
    v.drawProgress(dc, 195);
    Test.assertEqual(dc.sweeps[4], 270);
    return true;
}

(:test)
function missingSensorsAndPausedDistance(logger) {
    var v = new TargetRunView();
    var info = new TestInfo();
    v.mode = 1;
    v.currentDistance = 1234.0;
    v.currentHr = 150;
    v.applyInfo(info);
    Test.assertEqual(v.currentDistance, 1234.0);
    Test.assertEqual(v.hrText(v.currentHr), "--");
    Test.assertEqual(v.hrText(0), "--");
    info.elapsedDistance = 1240.0;
    info.currentSpeed = 3.0;
    info.currentHeartRate = 155;
    v.applyInfo(info);
    Test.assert(v.currentSpeed == null);
    Test.assertEqual(v.currentHr, 155);
    v.gpsFixAt = Time.now();
    v.applyInfo(info);
    Test.assertEqual(v.currentSpeed, 3.0);
    v.mode = 2;
    info.elapsedDistance = 1300.0;
    v.applyInfo(info);
    Test.assertEqual(v.currentDistance, 1240.0);
    Test.assert(v.currentSpeed == null);
    v.applyInfo(null);
    Test.assert(v.currentHr == null);
    return true;
}

(:test)
function failedSaveRetainsSessionForRetry(logger) {
    var v = new TestRunView();
    var session = new TestSession();
    v.session = session;
    v.mode = 1;
    session.saveOk = false;
    Test.assert(!v.finish(true));
    Test.assert(v.session == session && v.mode == 2);
    session.saveOk = true;
    Test.assert(v.finish(true));
    Test.assert(v.session == null && v.mode == 0);
    v.session = new TestSession();
    v.mode = 1;
    v.session.discardOk = false;
    Test.assert(!v.finish(false));
    Test.assert(v.session != null);
    v.session.discardOk = true;
    Test.assert(v.finish(false));
    return true;
}

(:test)
function setupEditingAndBounds(logger) {
    var v = new TargetRunView();
    var controls = new TargetRunControls(v);
    Test.assert(!controls.onSelect());
    Test.assert(!v.editing);
    controls.tap(195, 100);
    Test.assert(v.editing && v.selected == 0);
    controls.tap(265, 240);
    Test.assertEqual(v.distanceMeters, 10500);
    controls.tap(125, 240);
    Test.assertEqual(v.distanceMeters, 10000);
    controls.tap(195, 310);
    Test.assert(!v.editing);
    controls.tap(195, 164);
    Test.assert(!v.editing);
    controls.tap(195, 175);
    controls.tap(265, 240);
    Test.assertEqual(v.targetSeconds, 3060);
    v.targetSeconds = 60;
    v.adjust(-1);
    Test.assertEqual(v.targetSeconds, 60);
    v.distanceMeters = 500;
    v.selected = 0;
    v.adjust(-1);
    Test.assertEqual(v.distanceMeters, 500);
    return true;
}
