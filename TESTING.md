# Validation: 8 December 2026

## Three-stat running refresh

Normal and test builds passed for vivoactive5 on SDK 9.3.0. All 12 Monkey C
simulator tests passed. The layout test now asserts a maximum of three stats
per page and that each value's actual device font is taller than its label.
It also checks round bounds and text collisions with missing sensors, paused
status, goal completion, overtime, long durations, and large lap numbers.
Five-page forward/backward navigation and recording behavior remain covered.

Interactive simulator review: acquired synthetic GPS, started a run, swiped
through Target, Run, Pace, Heart rate, and Lap, paused/resumed, made a manual
lap, finished, and saved. The app showed Activity saved and returned to setup.
Garmin's native action menus retain the device's own light menu styling;
the custom setup and running screens use the dark theme.

Calculated sRGB contrast: secondary labels are 10.38:1 on black and 8.71:1
on the supporting panel. Primary values are 19.45:1 and 16.31:1 respectively.
Yellow and amber text also exceed 4.5:1 on both backgrounds.

Target has three stats; Run two; Pace three; Heart rate two; Lap three.
Lap average pace moved to Pace so the Lap page can retain lap number without
exceeding the limit. Long supporting durations use compact hours/minutes.

The existing findings below describe the previous four-page layout and are
retained as history. Physical-watch readability and touch checks must be
repeated for the new five-page layout.

### Antislop delivery gate (during)

Scope: native 390px round watch UI. Web-only requirements are marked N/A.
Physical-watch checks remain explicitly unperformed.

- R-02 PASS: running labels contain no em dashes.
- R-03 PASS: device-font bounds and collision tests pass on all five pages.
- R-17 PASS: metrics come from activity data and target calculations.
- R-18 PASS: no testimonials.
- R-23 PASS: five-page navigation implements the requested stat regrouping; no invented assets.
- R-24 PASS: N/A, no navbar or links.
- R-25 PASS: measured text contrast exceeds AA; ratios recorded above.
- R-26 PASS: simulator swipe, pause, resume, manual lap, finish, and save work.
- R-27 PASS: missing sensors, GPS search/loss, pause, and save failure have explicit states.
- R-28 PASS: N/A, no FAQ.
- R-32 PASS: native button/page handlers retained; five-page forward/backward tests pass. Browser keys N/A.
- R-33 PASS: source changes written with apply_patch, no source-rewriting scripts.
- R-34 PASS: dark custom screens; no theme toggle.
- R-35 PASS: normal/test builds and 12 tests pass; running UI click-through recorded above; setup/discard checks retained below.
- R-36 PASS: no security, compliance, or performance claims added.
- R-37 PASS: user supplied direction and reference; DESIGN.md records dials.
- R-38 PASS: no fabricated realistic content.
- R-39 PASS: labeled native controls, visible selected/disabled states retained; no new animation. HTML/ARIA N/A.
- R-40 PASS: no media or third-party scripts; no unmeasured performance numbers.
- R-01 PASS: no gradients or UI glows; screenshot glow is the simulator cursor.
- R-04 PASS: existing menu glyph identifies the tap action; no decorative icons added.
- R-06 PASS: Garmin numeric fonts chosen for glanceable digits, recorded in DESIGN.md.
- R-07 PASS: no background pattern.
- R-08 PASS: no decorative arrows.
- R-09 PASS: no promotional badges.
- R-10 PASS: no glass effects.
- R-12 PASS: no shadows.
- R-13 PASS: no UI glow.
- R-14 PASS: repeated metric geometry supports predictable glances, documented in DESIGN.md.
- R-19 PASS: no animation loop; immediate page changes match MOTION 1.
- R-22 PASS: no illustrations.
- Dials PASS: ENERGY 2 / RHYTHM 1 / MOTION 1 explicit in DESIGN.md.
- Dial consistency PASS: bold main numerals, repeated composition, restrained motion.
- Focal point PASS: one hero value per page, visually checked in simulator.
- Whitespace PASS: separate heading, hero, support panel, footer, and page indicators.
- Accent PASS: warm yellow selects actions and identifies the current page.
- Identity PASS: distance arc and repeated numeric instrument layout retained.
- Design Read PASS: declared before implementation, informed by supplied reference and AMOLED use.
- C-1 PASS: major choices have written reasons in DESIGN.md.
- C-2 PASS: native controls retained; interactive review and behavior tests pass.
- C-3 PASS: every page contains requested run data.
- C-4 PASS: missing sensors, long values, pause/GPS loss, and completion layouts pass device-font tests.
- C-5 PASS: evidence limited to actual build, tests, calculations, and simulator observations.
- R-05 PASS: composition follows the three-stat running constraint, not a web template.
- R-11 PASS: panel, setting, and button radii serve distinct grouping/action purposes.
- R-15 PASS: actions name their behavior: Start, Pause, Resume, Manual lap, Save activity.
- R-16 PASS: no marketing copy added.
- R-20 PASS: distance arc, target delta, and required pace identify this running tool.
- R-21 PASS: user explicitly requested dark theme.
- R-29 PASS: semantic palette uses black/charcoal, white/sage, yellow accent, amber warnings.
- R-30 PASS: reference adapted to the round running instrument, not copied.
- R-31 PASS: color, typography, spacing, panel, and motion reasons recorded in DESIGN.md.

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
