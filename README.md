<img src="resources/drawables/icon.png" alt="Target Run pace dial logo" width="64" height="64">

# Target Run for vívoactive 5

Connect IQ running app for the vívoactive 5's 390 × 390 round display (API 5.2).
Records a running FIT activity against a distance and wall-clock finish target.
The sports-instrument layout uses large Garmin numerals, a black AMOLED
background, and warm yellow accents. The visual rules are recorded in [DESIGN.md](DESIGN.md).

Set a distance and finish time, wait for GPS, then follow your changing required
pace. Pause, mark laps, and save the activity without losing the original target.

## Screenshots

Actual 390 x 390 captures from the Garmin vivoactive5 simulator, using synthetic
GPS/activity data. These are app screenshots, not photographs of the watch.

| Setup | Target during a run |
| --- | --- |
| <img src="docs/images/setup.png" alt="Setup with distance, finish time, GPS Ready, and Start" width="300" height="300"> | <img src="docs/images/target.png" alt="Target page with ahead time, kilometers left, and time left" width="300" height="300"> |

## Requirements

- Garmin vívoactive 5 with Connect IQ API 5.2 or later.
- Garmin Connect IQ SDK and the vivoactive5 device package for development.
- Java supported by your SDK and a Connect IQ developer signing key.
- GPS access outdoors for starting a real run. HR is optional; missing readings show `--`.

Development validation used SDK 9.3.0 and Java 17. Only vivoactive5 is declared
in the manifest; other Garmin models have not been built or tested.

## Setup

Tap Distance or Finish time to open its editor. Use the visible minus/plus
buttons, then Done. Distance steps are 0.5 km (0.5–100 km); time steps are
one minute (1 minute–24 hours). Swiping selects a setting; the top/select
button edits the selected setting or activates Start.

Start stays gray until **GPS Ready**. It requires good GPS quality, a location,
and a fix timestamp no older than 10 seconds. Start checks the current GPS
information again before creating a recording. Missing, stale, poor, or
last-known fixes keep **Searching for GPS** visible and cannot start a run.

## During a run

Swipe up/left for the next page; down/right for the previous page:

1. **Target:** ahead/behind duration, remaining kilometers, and remaining time.
2. **Run:** total distance and wall-clock elapsed time.
3. **Pace:** required pace, current pace, and average lap pace, all per kilometer.
4. **Heart rate:** current HR and average HR, both in bpm.
5. **Lap:** active lap time, lap number, and lap distance.

Each page has at most three labeled stats, including lap number. Values are
larger than their labels. Supporting durations of ten hours or more use hours
and minutes, such as `24h00`; main time values retain seconds.

Five short marks show the current page. The perimeter arc on Target and Run
shows distance progress toward the configured goal; it clamps at 100%.
Recording/Paused and GPS loss have a fixed footer. Lap and other notifications
briefly replace the page heading and cannot replace these states or the metrics.
A menu glyph identifies the actions shortcut. Fields use measured Garmin font
sizes and round-screen margins. Main values fit using smaller system fonts when
needed; long supporting durations use the compact format described above.

Tap the screen or use the top/select or Menu button for **Run actions**.
Choose Pause/Resume, Manual lap (while recording), or Finish run. Finish pauses
recording and opens Save activity, Discard activity, and Return. Discard requires
a second explicit selection. Return leaves the run paused; Resume continues it.
The Back button navigates to the previous page during a run because this device
also maps a right-swipe to Back. Swiping never records a manual lap or finishes.

Successful start, pause/resume, and lap creation give a 120 ms vibration.
Reaching the distance gives two 200 ms pulses, 100 ms apart, once per run;
a simultaneous automatic lap shares that completion vibration. Feedback checks
device support and respects vibration-off and Do Not Disturb settings. Page
changes and ordinary taps do not vibrate. Vibration does not end the recording.

The target and elapsed clocks include pauses and time in menus. Required pace
is recalculated every five seconds as remaining seconds / remaining kilometers.
Ahead/behind compares distance progress with the original evenly paced target.
Remaining values clamp at zero; reaching the distance shows Finished, and
exceeding the time first shows Over time. These terminal states replace the
large ahead/behind value; distance completion takes precedence. Neither
automatically ends recording.

Automatic laps use overall 1 km thresholds. Manual laps reset only the lap
metrics; they leave the target and the next kilometer threshold intact. Lap time
and average lap pace use recording time, excluding pauses. Sampling runs every
second, including while menus are open. FIT lap boundaries use the first sample
at/after a threshold. A GPS/distance jump across several thresholds produces one
lap at that sample, rather than fabricated zero-length laps.

Missing HR displays `--`. GPS loss displays GPS lost, suppresses current pace,
and preserves the session, target, and accumulated distance. Distance continues
to use Garmin's activity distance, including device estimates during GPS loss;
it is never reconstructed from jumps between location coordinates.

## Build and run

Open this directory in VS Code with Garmin's Monkey C extension. Select
`vivoactive5` and your developer signing key. Use Build for Device / Run App,
or these PowerShell commands from the project directory:

```powershell
$sdk = (Get-Content "$env:APPDATA/Garmin/ConnectIQ/current-sdk.cfg").Trim()
$developerKey = 'C:/path/to/your/developer_key.der'
& "$sdk/bin/monkeyc.bat" -f monkey.jungle -d vivoactive5 -o bin/targetrun.prg -y $developerKey -w
& "$sdk/bin/connectiq.bat"
& "$sdk/bin/monkeydo.bat" bin/targetrun.prg vivoactive5
```

Keep your signing key outside the project and use the same key for later builds.
Signing keys and generated binaries are ignored by Git.

For simulator location events, choose Settings → Set GPS Quality → Good, then
Simulation → Activity Data → Data Simulation and press the bottom **Play** icon.
The separate Data Field Timer Start button is not the app's Start control.
Changing quality alone does not start the location stream. The real watch
acquires satellites outdoors; it has no simulation Play step.

Run the Monkey C tests in the simulator:

```powershell
& "$sdk/bin/monkeyc.bat" -f monkey.jungle -d vivoactive5 -t -o bin/targetrun-tests.prg -y $developerKey -w
& "$sdk/bin/monkeydo.bat" bin/targetrun-tests.prg vivoactive5 /t
```

Test annotations exclude test code from normal builds. Copy **bin/targetrun.prg**
to `GARMIN/APPS` on the watch for sideload testing. The older
`source/targetrun.prg` is a pre-existing build and is not updated by these commands.
See [TESTING.md](TESTING.md) for results and physical-watch checks.

## Validation and limits

The 8 December 2026 vivoactive5 normal and test builds passed. All 12 simulator
tests passed, covering GPS start guards, five-second pace updates, pause timing,
laps, swipe navigation, sensor loss, failed-save recovery, and round layout.
Layout tests check a maximum of three stats and values taller than their labels.
Interactive review also covered all five running pages and saving an activity.

Before relying on a new build, check real GPS acquisition/loss, HR dropouts,
readability while moving, touch/button behavior, automatic 1 km laps, vibration,
and saved activity data on the watch. Simulator results cannot prove these.
Garmin's native action menus may retain the device's light styling even though
the custom setup and running screens are dark.

## Contributing

Read [AGENTS.md](AGENTS.md) for repository rules and [DESIGN.md](DESIGN.md) for UI
constraints. Follow [CONTRIBUTING.md](CONTRIBUTING.md) for Conventional Commits
and local hook setup. Keep signing keys, activity files, and generated builds
out of commits. Record new validation evidence in [TESTING.md](TESTING.md).
