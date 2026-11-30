# Validation — 30 November 2026

## Sports-instrument redesign

The current layout keeps Target, Run, Heart rate, and Lap as four separate pages.
Setup and both editors also received the new palette and larger touch regions.
Normal and test builds passed without warnings with SDK 9.3.0, Java 17,
`-d vivoactive5 -w`. The simulator suite passed **12 tests, 0 failures, 0 errors**.

The font-metric layout test now covers the setup screen and both editors as
well as every running page. It includes the maximum 100 km/24 hour setup,
long elapsed/lap/pace values, missing sensors, visible notifications, and
simultaneous pause/GPS loss. All text bounds remain inside the 187 px inset
circle without collisions. Drawing and tap handling share the setup bounds;
the gap between the two settings does not open an editor.

The progress test covers negative, halfway, and excessive distance plus a tiny
positive distance. A sub-degree progress reading must draw no filled arc:
Garmin would otherwise interpret equal integer angles as a full circle.

Measured color contrasts: primary/black **19.45:1**, secondary/black **10.38:1**,
lime/black **16.10:1**, warning/black **12.47:1**, and secondary/disabled
**6.14:1**. The neutral arc/control outline has **4.02:1** against black and
**3.38:1** against the control surface. The primary action uses black on lime.

Inspected all four running screens, setup, and both editors in the simulator
using an isolated preview outside the project. It holds synthetic sensor data
and a fixture GPS fix. Interactive checks observed:

- Menu glyph tap opened native Run actions.
- Pause changed the persistent footer to Paused; Resume restored Recording.
- Manual lap displayed its confirmation separately from status.
- Finish run opened Save/Discard/Return; Discard opened a second confirmation;
  Return canceled the discard and retained the paused run.
- Save returned to setup with Activity saved. A subsequent Start created a
  real disposable simulator recording; Finish/Save also succeeded for it.
- Distance opened its editor; plus changed 10.0 to 10.5, minus restored 10.0,
  and Done returned to setup.
- Finish time opened its editor; plus changed 50:00 to 51:00, minus restored
  50:00, and Done returned to setup.

The preview is not shipped. Its fixed sensor/GPS values do not validate
reception, routes, recorded metrics, or outdoor usability. Swipe/Back behavior
is covered by the automated delegate tests; physical swipe accuracy, the final
discard selection, and hardware-button input were not all manually retested.
Physical-watch readability, vibration strength, battery use, and Garmin Connect
sync remain outstanding. See the physical-watch checks below.

## Earlier four-page layout

Normal and test builds passed with Connect IQ SDK 9.3.0, Java 17,
`-d vivoactive5 -w`, targeting API 5.2, without compiler warnings.
The current sideload binary is `bin/targetrun.prg`.

The simulator suite passed **11 tests, 0 failures, 0 errors**. It retains the
previous GPS, timing, lap, sensor-loss, setup, and save/discard recovery cases.
New coverage includes:

- Forward/backward wraparound through four pages without changing recording
  or creating laps; page retention across pause/resume.
- Ahead/on-target/behind values, terminal-state precedence, and actual strings
  drawn on the Target page, including the required-pace row.
- Paused plus GPS lost remaining visible while a lap notification is active.
- Successful pause/resume/lap confirmations; no confirmations after failed
  pause/lap operations; once-only completion feedback and simultaneous-lap
  suppression; vibration-off and Do Not Disturb policy.
- A real disposable simulator recording: start resets the completion latch and
  selected page, a repeated Start does nothing, native pause/resume succeeds,
  and discard succeeds. Its GPS fix is a fixture; this does not prove reception.
- All four run pages rendered to an offscreen bitmap using the device's actual
  font metrics. Every text rectangle must stay within an inset circle of radius
  187 px and avoid every other text rectangle. Cases include `24:00:00`,
  `240:00:00`, Lap 99999, long pace values, missing HR, 100 km, terminal states,
  and simultaneous pause/GPS/notification text.

Visually inspected Target, Run, Heart rate, and Lap in a separate simulator
preview built from the current view, plus the setup screen and native Run
actions menu. Synthetic preview values were used to hold the screens still;
the preview code is outside the project and is not in the sideload binary.
The main Target value, required pace, supporting values, status, and transient
message were visible together without overlap. Interactive touch navigation
and the full save/discard menu flow were not fully revalidated in this pass;
the previous interactive results below are historical.

No new dependency, manifest permission, or activity data format was introduced.
A development signing key was generated outside the project at
`%LOCALAPPDATA%\Garmin\ConnectIQ\TargetRunDev\developer_key.der`.

Physical-watch checks remain outstanding: outdoor quick-glance readability,
moving/wet touch accuracy, vibration strength and settings, GPS reception,
wrist HR, battery use, and Garmin Connect/FIT synchronization. Verify all four
pages and a simultaneous pause/GPS-loss/lap-message state on the watch.
Verify a normal confirmation pulse and the two-pulse distance completion;
repeat with vibration disabled and with Do Not Disturb enabled.

## Historical validation — 25 November 2026

The following records the earlier three-page version. Its interactive and FIT
results are retained for reference, not claimed as rerun on the redesign.

## Build

Built with Connect IQ SDK 9.3.0, Java 17, `-d vivoactive5 -w`, targeting API 5.2.
Normal and test builds passed without compiler warnings. The sideload binary is
`bin/targetrun.prg`. A local development signing key outside this project was
used; no key was added to the source directory.

## Setup and GPS

Interactive simulator checks passed: distance and finish-time editors, visible
plus/minus buttons, Done, selection outlines, gray unavailable Start, and green
Start after GPS Ready. With GPS quality Not Available, both tapping Start and
pressing the simulated hardware button on selected Start stayed in setup.
Starting with Good quality and an active data stream opened a recording.

## Screens and controls

Inspected the round-device Target, Run, and Lap pages. Corrected the initial
label/value collision and clipped paused/editor headings, then checked the
revised layouts. Left/up and right swipes navigated pages without laps or finish
actions. Tested the simulated top hardware button opening Run actions. Tested
tap actions, manual lap, pause, resume, Finish, Save, and the two-stage Discard
flow on separate disposable runs. Paused status occupies the footer, not a long
heading. Garmin touch selection falls through to coordinate-based onTap handling;
right-swipe/Back only navigates while a run is active.

## Target timing and laps

The eight Monkey C tests cover GPS freshness/start blocking, required pace and
ahead/behind arithmetic, five-second recalculation cadence, paused target time,
automatic/manual laps preserving the target, swipe/Back isolation, missing
sensors, paused distance, save/discard failure retention and retries, and setup
editing/bounds. Result: **8 passed, 0 failed, 0 errors**.

The simulator's live recording also advanced from Lap 2 (after a manual lap) to
Lap 3 at the automatic kilometer boundary. Lap time froze while paused and
continued on resume. Native recording pause/resume/save succeeded. The saved
FIT files appeared under the simulator's `GARMIN/Activities` directory (8,123
and 3,513 bytes). Both passed FIT signature/header-length checks; full FIT
decoding and Garmin Connect sync were not performed.

## Sensor loss

Changed GPS quality from Good to Not Available during recording: GPS lost
appeared and the recording survived. Restoring Good recovered normal status.
Missing/null/zero HR and missing speed/distance were exercised with simulator
unit-test fixtures. Live simulated HR and average HR were visible on Run.

Simulator GPS quality is manually selected, and location events require an
active Activity Data stream (bottom Play icon). This does not model satellite
acquisition time, antenna reception, or actual watch sensor dropout/recovery.

## Final diff review

Reviewed against baseline copies taken before editing: app/view lifecycle,
GPS permission and start gate, timing, lap boundaries, input dispatch, round
layout, recording transitions, and failure retention. No dependencies added.
The real project has no Git repository, so comparison used `git diff --no-index`.
No push or publication was performed. Generated files remain under `bin`;
pre-existing `source/targetrun.prg` is stale and must not be sideloaded.

## Physical watch: setup and GPS

1. Install `bin/targetrun.prg`. Indoors, before a fix, select Start and try touch
   and the top button. Confirm no activity begins and Start stays gray.
2. Edit both settings. Try a value over one hour as well as a short target;
   check all labels and values fit, and minus/plus hit areas work reliably.
3. Go outdoors with a clear sky. Wait for GPS Ready, then Start. Confirm the
   initial required pace equals target time divided by target kilometers.

## Physical watch: screens and actions

1. Swipe each direction while moving and paused. Check that only pages change,
   the lap number stays stable, and no finish menu or save/discard occurs.
2. Check all four pages outdoors and at normal wrist distance, including long
   elapsed times, the separate Heart rate page, and the round margins.
3. Open Run actions by touch and the top button. Verify Pause, Resume, Manual
   lap, and Finish; verify Back navigates pages rather than finishing.

## Physical watch: target, laps, and pauses

1. Use a short distance target. Mark a manual lap before 1 km, then cross 1 km
   and 2 km overall. Confirm automatic laps still occur, totals never reset,
   and current lap metrics restart at each lap.
2. Pause for 30 seconds. Remaining target time must fall by 30 seconds while
   distance and lap time stay fixed. Required pace must update within five
   seconds. Resume and verify recording and lap time continue.
3. Reach the target distance; then separately exceed the target time first.
   Confirm Finished/Over time remain readable and recording stays controllable.

## Physical watch: sensors and saved activity

1. Remove the watch briefly to exercise missing HR, then wear it again. When
   Garmin reports no HR, check `--`; verify recovery and average HR.
2. Pass through a short area of poor GPS reception. Check GPS lost and absent
   current pace, then recovery without session or target resets. Garmin may
   keep estimating activity distance during the loss.
3. Save a run after a manual lap and pause/resume. Sync it and inspect distance,
   elapsed/recording time, HR, route, and lap boundaries in Garmin Connect.
4. Discard a separate disposable run. Verify Return cancels the confirmation
   and the explicit discard removes only that unsaved activity.

Not checked on physical hardware: reception, wrist HR, battery use, real FIT
sync, or long-duration readability. Lap boundaries are sampled each second;
large distance jumps cannot be backdated into exact historical kilometer laps.
