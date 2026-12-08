import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Application;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Math;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

class TargetRunApp extends Application.AppBase {
    var view;
    function initialize() { AppBase.initialize(); }
    function getInitialView() {
        view = new TargetRunView();
        view.begin();
        return [view, new TargetRunControls(view)];
    }
    function onStop(state) { if (view != null) { view.shutdown(); } }
}

class TargetRunView extends WatchUi.View {
    const PAGE_COUNT = 5;
    const BACKGROUND = 0x000000;
    const PRIMARY = 0xF5F7F0;
    const SECONDARY = 0xB1B9A9;
    const ACCENT = 0xFFDA45;
    const SURFACE = 0x17191C;
    const TRACK = 0x65705B;
    const WARNING = 0xFFBA67;
    const DISABLED = 0x30362D;
    const SETTING_X = 65;
    const SETTING_WIDTH = 260;
    const SETTING_HEIGHT = 90;
    const DISTANCE_Y = 72;
    const TIME_Y = 173;
    const EDITOR_Y = 236;
    const ACTION_Y = 310;
    var distanceMeters = 10000;
    var targetSeconds = 3000;
    var selected = 0;
    var editing = false;
    var mode = 0; // 0 setup, 1 recording, 2 paused
    var page = 0;
    var session = null;
    var startedAt = null;
    var ticker;
    var lapNumber = 1;
    var lapStartDistance = 0.0;
    var lapStartSeconds = 0;
    var nextAutoLap = 1000.0;
    var currentDistance = 0.0;
    var currentElapsed = 0;
    var activeSeconds = 0;
    var currentHr = null;
    var averageHr = null;
    var currentSpeed = null;
    var lastPace = "--:--";
    var lastPaceAt = -5;
    var gpsFixAt = null;
    var message = "";
    var messageUntil = 0;
    var goalAnnounced = false;

    function initialize() { View.initialize(); ticker = new Timer.Timer(); }
    function begin() {
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
        ticker.start(method(:tick), 1000, true);
    }
    function shutdown() {
        ticker.stop();
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }
    // Menus hide this view; keep the target clock and lap detection alive.
    function onShow() { WatchUi.requestUpdate(); }
    function onPosition(info as Position.Info) as Void {
        gpsFixAt = (info != null && info.accuracy == Position.QUALITY_GOOD &&
            info.position != null) ? info.when : null;
        WatchUi.requestUpdate();
    }
    function gpsReady() {
        if (gpsFixAt == null) { return false; }
        var age = Time.now().subtract(gpsFixAt).value();
        return age >= 0 && age <= 10;
    }
    function notify(text) {
        message = text;
        messageUntil = Time.now().value() + 4;
        WatchUi.requestUpdate();
    }
    function tick() {
        if (mode != 0) { refresh(); }
        WatchUi.requestUpdate();
    }
    function refresh() {
        applyInfo(Activity.getActivityInfo());
        // Time.now() continues across pauses; target finish time is a wall-clock goal.
        if (startedAt != null) { currentElapsed = Time.now().subtract(startedAt).value(); }
        if (currentElapsed - lastPaceAt >= 5) { calculatePace(); }
        checkAutoLap();
        checkGoal();
    }
    function applyInfo(info) {
        currentHr = null;
        averageHr = null;
        currentSpeed = null;
        if (info == null) { return; }
        if (mode == 1) {
            if (info.elapsedDistance != null && info.elapsedDistance >= currentDistance) {
                currentDistance = info.elapsedDistance;
            }
            if (info.timerTime != null) { activeSeconds = info.timerTime / 1000.0; }
            if (gpsReady()) { currentSpeed = info.currentSpeed; }
        }
        currentHr = info.currentHeartRate;
        averageHr = info.averageHeartRate;
    }
    function calculatePace() {
        var leftMeters = distanceMeters - currentDistance;
        var leftSeconds = targetSeconds - currentElapsed;
        if (leftMeters <= 0) { lastPace = "Finished"; }
        else if (leftSeconds <= 0) { lastPace = "Over time"; }
        else { lastPace = pace(leftSeconds * 1000.0 / leftMeters); }
        lastPaceAt = currentElapsed;
    }
    function checkAutoLap() {
        // FIT laps are stamped at the current sample; never emit empty catch-up laps.
        if (mode == 1 && currentDistance >= nextAutoLap && markLap("Auto lap")) {
            nextAutoLap = ((currentDistance / 1000).toNumber() + 1) * 1000.0;
        }
    }
    function checkGoal() {
        if (mode != 0 && currentDistance >= distanceMeters && !goalAnnounced) {
            goalAnnounced = true;
            notify("Distance reached");
            feedback(true);
        }
    }
    function feedbackAllowed(settings) {
        return (Attention has :vibrate) && settings.vibrateOn &&
            (!(settings has :doNotDisturb) || !settings.doNotDisturb);
    }
    function feedback(completed) {
        if (feedbackAllowed(System.getDeviceSettings())) { vibrate(completed); }
    }
    function vibrate(completed) {
        var pattern = completed ? [new Attention.VibeProfile(50, 200),
            new Attention.VibeProfile(0, 100), new Attention.VibeProfile(50, 200)] :
            [new Attention.VibeProfile(50, 120)];
        Attention.vibrate(pattern);
    }
    function startRun() {
        if (mode != 0) { return; }
        onPosition(Position.getInfo());
        if (!gpsReady()) { WatchUi.requestUpdate(); return; }
        session = ActivityRecording.createSession({
            :name => "Target Run", :sport => Activity.SPORT_RUNNING,
            :subSport => Activity.SUB_SPORT_GENERIC
        });
        if (session == null || !session.start()) {
            if (session != null) { session.discard(); }
            session = null;
            notify("Could not start");
            return;
        }
        startedAt = Time.now();
        lapNumber = 1;
        nextAutoLap = 1000.0;
        lapStartDistance = 0.0;
        lapStartSeconds = 0;
        currentDistance = 0.0;
        currentElapsed = 0;
        activeSeconds = 0;
        currentHr = null;
        averageHr = null;
        currentSpeed = null;
        calculatePace();
        message = "";
        mode = 1;
        page = 0;
        goalAnnounced = false;
        feedback(false);
        WatchUi.requestUpdate();
    }
    function markLap(kind) {
        if (mode != 1 || session == null || !session.isRecording() ||
            currentDistance <= lapStartDistance || !session.addLap()) { return false; }
        notify(kind + " " + lapNumber);
        lapStartDistance = currentDistance;
        lapStartSeconds = activeSeconds;
        lapNumber += 1;
        // A kilometer lap at the goal shares the completion vibration.
        if (currentDistance < distanceMeters || goalAnnounced) { feedback(false); }
        return true;
    }
    function togglePause() {
        if (session == null) { return; }
        refresh();
        if (mode == 1 && session.stop()) { mode = 2; currentSpeed = null; feedback(false); }
        else if (mode == 2 && session.start()) { mode = 1; feedback(false); }
        else { notify("Action failed"); }
        WatchUi.requestUpdate();
    }
    function finish(saveActivity) {
        if (session == null) { return false; }
        refresh();
        if (session.isRecording() && !session.stop()) { notify("Could not stop"); return false; }
        mode = 2;
        var ok = saveActivity ? session.save() : session.discard();
        if (!ok) { notify(saveActivity ? "Save failed" : "Discard failed"); return false; }
        session = null;
        startedAt = null;
        mode = 0;
        editing = false;
        selected = 0;
        notify(saveActivity ? "Activity saved" : "Discarded");
        return true;
    }
    function adjust(direction) {
        if (selected == 0) { distanceMeters = clamp(distanceMeters + direction * 500, 500, 100000); }
        else { targetSeconds = clamp(targetSeconds + direction * 60, 60, 86400); }
        WatchUi.requestUpdate();
    }
    function clamp(value, low, high) { return value < low ? low : (value > high ? high : value); }
    function pad(value) { return (value < 10 ? "0" : "") + value.toString(); }
    function clock(seconds) {
        var total = clamp(seconds.toNumber(), 0, 864000);
        if (total >= 3600) {
            return (total / 3600).toNumber() + ":" + pad((total % 3600 / 60).toNumber()) + ":" + pad(total % 60);
        }
        return (total / 60).toNumber() + ":" + pad(total % 60);
    }
    function pace(secondsPerKm) { return clock((secondsPerKm + 0.5).toNumber()); }
    function hrText(hr) { return hr == null || hr <= 0 ? "--" : hr.toString(); }
    function targetDelta() { return currentDistance * 1.0 / distanceMeters * targetSeconds - currentElapsed; }
    function targetLabel() {
        var delta = targetDelta();
        return delta.abs() < 1 ? "On target" : (delta > 0 ? "Ahead" : "Behind");
    }
    function targetValue() { return clock(targetDelta().abs()); }
    function targetState() {
        if (currentDistance >= distanceMeters) { return "Finished"; }
        return currentElapsed >= targetSeconds ? "Over time" : "";
    }
    function runStatus() {
        if (mode == 2) { return gpsReady() ? "Paused" : "Paused, no GPS"; }
        return gpsReady() ? "Recording" : "Run / GPS lost";
    }
    function text(dc, x, y, font, value, color) {
        fittedText(dc, x, y, font, value, color, dc.getWidth(), dc.getFontHeight(font));
    }
    function fittedText(dc, x, y, font, value, color, width, height) {
        font = fittedFont(dc, x, y, font, value, width, height);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
    function fittedFont(dc, x, y, preferred, value, width, height) {
        var fonts = [preferred, Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE, Graphics.FONT_MEDIUM,
            Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
        var radius = dc.getWidth() / 2 - 8;
        for (var i = 0; i < fonts.size(); i += 1) {
            var font = fonts[i];
            var fontHeight = dc.getFontHeight(font);
            if (fontHeight > height || fontHeight > dc.getFontHeight(preferred)) { continue; }
            var dy = (y - dc.getHeight() / 2).abs() + fontHeight / 2.0;
            if (dy >= radius) { continue; }
            var roundWidth = 2 * (Math.sqrt(radius * radius - dy * dy) - (x - dc.getWidth() / 2).abs());
            if (dc.getTextWidthInPixels(value, font) <= width &&
                dc.getTextWidthInPixels(value, font) <= roundWidth) { return font; }
        }
        return Graphics.FONT_XTINY;
    }
    function runMetric(dc, x, y, label, value) {
        fittedText(dc, x, y, Graphics.FONT_NUMBER_MILD, supportValue(value), PRIMARY, 148, 56);
        fittedText(dc, x, y + 44, Graphics.FONT_XTINY, label, SECONDARY, 148, 32);
    }
    function supportValue(value) {
        // Keep long supporting durations larger than labels; the hero keeps seconds.
        var length = value.length();
        return length >= 8 ? value.substring(0, length - 6) + "h" + value.substring(length - 5, length - 3) : value;
    }
    function supportPanel(dc) {
        dc.setColor(SURFACE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(40, 216, 310, 104, 24);
    }
    function heroMetric(dc, cx, label, value, numeric) {
        text(dc, cx, 96, Graphics.FONT_XTINY, label, SECONDARY);
        fittedText(dc, cx, 166, numeric ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_LARGE,
            value, PRIMARY, 310, 100);
    }
    function currentPace() {
        return currentSpeed != null && currentSpeed > 0 ? pace(1000.0 / currentSpeed) : "--:--";
    }
    function lapPace() {
        return currentDistance > lapStartDistance ?
            pace((activeSeconds - lapStartSeconds) * 1000.0 / (currentDistance - lapStartDistance)) : "--:--";
    }
    function distanceProgress() { return clamp(currentDistance * 1.0 / distanceMeters, 0.0, 1.0); }
    function drawProgress(dc, cx) {
        dc.setPenWidth(5);
        dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, 195, 188, Graphics.ARC_CLOCKWISE, 225, -45);
        var sweep = (270 * distanceProgress()).toNumber();
        // Garmin draws a full circle when the integer start and end angles match.
        if (sweep > 0) {
            dc.setColor(ACCENT, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, 195, 188, Graphics.ARC_CLOCKWISE, 225, 225 - sweep);
        }
        dc.setPenWidth(1);
    }
    function drawPageMarks(dc, cx) {
        dc.setPenWidth(4);
        for (var i = 0; i < PAGE_COUNT; i += 1) {
            dc.setColor(i == page ? ACCENT : TRACK, Graphics.COLOR_TRANSPARENT);
            var x = cx - (PAGE_COUNT * 16 - 6) / 2 + i * 16;
            dc.drawLine(x, 374, x + 10, 374);
        }
        dc.setPenWidth(1);
    }
    function drawMenuHint(dc) {
        dc.setColor(SECONDARY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 0; i < 3; i += 1) { dc.drawLine(288, 52 + i * 6, 304, 52 + i * 6); }
        dc.setPenWidth(1);
    }
    function button(dc, x, y, width, label, enabled, focused) {
        var primary = label.equals("Start") || label.equals("Done");
        dc.setColor(enabled ? (primary ? ACCENT : SURFACE) : DISABLED, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y, width, 52, 10);
        dc.setPenWidth(focused ? 2 : 1);
        dc.setColor(focused ? PRIMARY : TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, y, width, 52, 10);
        dc.setPenWidth(1);
        if (focused) {
            dc.setColor(PRIMARY, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(x - 6, y + 18, x - 6, y + 34);
        }
        text(dc, x + width / 2, y + 26, Graphics.FONT_SMALL, label,
            enabled && primary ? BACKGROUND : (enabled ? PRIMARY : SECONDARY));
    }
    function onUpdate(dc) {
        dc.setColor(BACKGROUND, BACKGROUND);
        dc.clear();
        var cx = dc.getWidth() / 2;
        // All coordinates use the 390px round vivoactive5 display as their canvas.
        if (mode == 0) { drawSetup(dc, cx); return; }
        if (page <= 1) { drawProgress(dc, cx); }
        var titles = ["Target", "Run", "Pace /km", "Heart rate", "Lap"];
        var title = titles[page];
        if (Time.now().value() < messageUntil) {
            text(dc, cx, 56, Graphics.FONT_XTINY, message, PRIMARY);
        } else {
            text(dc, cx, 56, Graphics.FONT_XTINY, title, SECONDARY);
            drawMenuHint(dc);
        }
        if (page == 0) {
            var state = targetState();
            var targeting = state.equals("");
            heroMetric(dc, cx, targeting ? targetLabel() : "Target", targeting ? targetValue() : state, targeting);
            supportPanel(dc);
            runMetric(dc, cx - 80, 250, "Km left", (clamp(distanceMeters - currentDistance, 0, distanceMeters) / 1000.0).format("%.2f"));
            runMetric(dc, cx + 80, 250, "Time left", clock(targetSeconds - currentElapsed));
        } else if (page == 1) {
            heroMetric(dc, cx, "Total distance / km", (currentDistance / 1000.0).format("%.2f"), true);
            supportPanel(dc);
            runMetric(dc, cx, 250, "Elapsed", clock(currentElapsed));
        } else if (page == 2) {
            heroMetric(dc, cx, "Required /km", lastPace, targetState().equals(""));
            supportPanel(dc);
            runMetric(dc, cx - 80, 250, "Current", currentPace());
            runMetric(dc, cx + 80, 250, "Lap avg", lapPace());
        } else if (page == 3) {
            heroMetric(dc, cx, "Current / bpm", hrText(currentHr), true);
            supportPanel(dc);
            runMetric(dc, cx, 250, "Average / bpm", hrText(averageHr));
        } else {
            heroMetric(dc, cx, "Lap time", clock(activeSeconds - lapStartSeconds), true);
            supportPanel(dc);
            runMetric(dc, cx - 80, 250, "Number", lapNumber.toString());
            runMetric(dc, cx + 80, 250, "Lap km", ((currentDistance - lapStartDistance) / 1000.0).format("%.2f"));
        }
        text(dc, cx, 340, Graphics.FONT_XTINY, runStatus(), mode == 2 || !gpsReady() ? WARNING : SECONDARY);
        drawPageMarks(dc, cx);
    }
    function setting(dc, cx, y, label, value, focused) {
        dc.setColor(SURFACE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(SETTING_X, y, SETTING_WIDTH, SETTING_HEIGHT, 10);
        dc.setColor(focused ? ACCENT : TRACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(focused ? 2 : 1);
        dc.drawRoundedRectangle(SETTING_X, y, SETTING_WIDTH, SETTING_HEIGHT, 10);
        dc.setPenWidth(1);
        text(dc, cx, y + 19, Graphics.FONT_XTINY, label, SECONDARY);
        text(dc, cx, y + 63, Graphics.FONT_SMALL, value, PRIMARY);
    }
    function drawSetup(dc, cx) {
        text(dc, cx, 46, Graphics.FONT_XTINY, editing ? (selected == 0 ? "Distance" : "Finish time") :
            (Time.now().value() < messageUntil ? message : "Target Run"), PRIMARY);
        if (editing) {
            fittedText(dc, cx, 140, Graphics.FONT_NUMBER_MEDIUM,
                selected == 0 ? (distanceMeters / 1000.0).format("%.1f") : clock(targetSeconds), PRIMARY, 310, 100);
            text(dc, cx, 208, Graphics.FONT_XTINY, selected == 0 ? "km / 0.5 km steps" : "Step: 1 min", SECONDARY);
            button(dc, cx - 120, EDITOR_Y, 100, "-", true, false);
            button(dc, cx + 20, EDITOR_Y, 100, "+", true, false);
            button(dc, cx - 80, ACTION_Y, 160, "Done", true, true);
            return;
        }
        setting(dc, cx, DISTANCE_Y, "Distance", (distanceMeters / 1000.0).format("%.1f") + " km", selected == 0);
        setting(dc, cx, TIME_Y, "Finish time", clock(targetSeconds), selected == 1);
        text(dc, cx, 286, Graphics.FONT_XTINY, gpsReady() ? "GPS Ready" : "Searching for GPS", gpsReady() ? ACCENT : SECONDARY);
        button(dc, cx - 100, ACTION_Y, 200, "Start", gpsReady(), selected == 2);
    }
    function showActions(stage) {
        var menu = new WatchUi.Menu2({:title => stage == 0 ? "Run actions" : (stage == 1 ? "Finish run" : "Discard run?")});
        if (stage == 0) {
            menu.addItem(new WatchUi.MenuItem(mode == 1 ? "Pause" : "Resume", null, :pause, {}));
            if (mode == 1) { menu.addItem(new WatchUi.MenuItem("Manual lap", null, :lap, {})); }
            menu.addItem(new WatchUi.MenuItem("Finish run", null, :finish, {}));
        } else if (stage == 1) {
            menu.addItem(new WatchUi.MenuItem("Save activity", null, :save, {}));
            menu.addItem(new WatchUi.MenuItem("Discard activity", null, :confirmDiscard, {}));
        } else { menu.addItem(new WatchUi.MenuItem("Discard activity", "Cannot be undone", :discard, {})); }
        menu.addItem(new WatchUi.MenuItem("Return", null, :return, {}));
        WatchUi.pushView(menu, new TargetRunMenu(self), WatchUi.SLIDE_IMMEDIATE);
    }
}

// Some Garmin devices map right-swipe to Back; both only navigate run pages.
class TargetRunControls extends WatchUi.BehaviorDelegate {
    var view;
    function initialize(v) { BehaviorDelegate.initialize(); view = v; }
    function onTap(event) {
        var p = event.getCoordinates();
        return tap(p[0], p[1]);
    }
    function tap(x, y) {
        if (view.mode != 0) { view.showActions(0); return true; }
        if (view.editing) {
            if (y >= view.EDITOR_Y && y <= view.EDITOR_Y + 52) {
                if (x >= 75 && x <= 175) { view.adjust(-1); }
                else if (x >= 215 && x <= 315) { view.adjust(1); }
            } else if (y >= view.ACTION_Y && y <= view.ACTION_Y + 52 && x >= 115 && x <= 275) { view.editing = false; }
        } else {
            if (x >= view.SETTING_X && x <= view.SETTING_X + view.SETTING_WIDTH) {
                if (y >= view.DISTANCE_Y && y <= view.DISTANCE_Y + view.SETTING_HEIGHT) { view.selected = 0; view.editing = true; }
                else if (y >= view.TIME_Y && y <= view.TIME_Y + view.SETTING_HEIGHT) { view.selected = 1; view.editing = true; }
            }
            if (y >= view.ACTION_Y && y <= view.ACTION_Y + 52 && x >= 95 && x <= 295) { view.startRun(); }
        }
        WatchUi.requestUpdate();
        return true;
    }
    // Let touch selection reach onTap so setup uses the tapped button's bounds.
    function onSelect() { return false; }
    function onKey(event) {
        var key = event.getKey();
        if (key != WatchUi.KEY_ENTER && key != WatchUi.KEY_START) { return false; }
        if (view.mode != 0) { view.showActions(0); }
        else {
            if (view.editing) { view.editing = false; }
            else if (view.selected == 2) { view.startRun(); }
            else { view.editing = true; }
        }
        WatchUi.requestUpdate();
        return true;
    }
    function onBack() {
        if (view.mode != 0) { return advance(WatchUi.SWIPE_RIGHT); }
        if (!view.editing) { return false; }
        view.editing = false;
        WatchUi.requestUpdate();
        return true;
    }
    function onMenu() {
        if (view.mode != 0) { view.showActions(0); }
        return true;
    }
    function onNextPage() { return advance(WatchUi.SWIPE_UP); }
    function onPreviousPage() { return advance(WatchUi.SWIPE_DOWN); }
    function onNextMode() { return advance(WatchUi.SWIPE_LEFT); }
    function onPreviousMode() { return advance(WatchUi.SWIPE_RIGHT); }
    function onSwipe(event) { return advance(event.getDirection()); }
    function advance(direction) {
        var step = direction == WatchUi.SWIPE_UP || direction == WatchUi.SWIPE_LEFT ? 1 : -1;
        if (view.mode != 0) { view.page = (view.page + step + view.PAGE_COUNT) % view.PAGE_COUNT; }
        else if (!view.editing) { view.selected = (view.selected + step + 3) % 3; }
        WatchUi.requestUpdate();
        return true;
    }
}

class TargetRunMenu extends WatchUi.Menu2InputDelegate {
    var view;
    function initialize(v) { Menu2InputDelegate.initialize(); view = v; }
    function onSelect(item) {
        var id = item.getId();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        if (id == :pause) { view.togglePause(); }
        else if (id == :lap) { view.refresh(); if (!view.markLap("Manual lap")) { view.notify("Lap unavailable"); } }
        else if (id == :finish) {
            if (view.mode == 1) { view.togglePause(); }
            if (view.mode == 2) { view.showActions(1); }
        } else if (id == :save || id == :discard) { view.finish(id == :save); }
        else if (id == :confirmDiscard) { view.showActions(2); }
    }
}
