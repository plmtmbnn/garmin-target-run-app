# Target Run for vívoactive 5

Connect IQ running app for the vívoactive 5's 390 × 390 round display (API 5.2).
Records a running FIT activity against a distance and wall-clock finish target.
The sports-instrument layout uses large Garmin numerals, a black AMOLED
background, and lime accents. The visual rules are recorded in [DESIGN.md](DESIGN.md).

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

1. **Target:** large ahead/behind duration against the original target schedule,
   required pace (`Need … /km`), and remaining distance/time (`Left …`).
2. **Run:** large total distance, wall-clock elapsed time, and current pace.
3. **Heart rate:** large current HR and average HR, both in bpm.
4. **Lap:** current lap number, large active lap time, distance, and average pace.

Four short marks show the current page. The perimeter arc on Target and Run
shows distance progress toward the configured goal; it clamps at 100%.
Recording/Paused and GPS loss have a fixed footer. Lap and other notifications
briefly replace the page heading and cannot replace these states or the metrics.
A menu glyph identifies the actions shortcut. Fields use measured Garmin font sizes and round-screen margins;
long durations switch to smaller system fonts without truncating their values.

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

The 30 November development build uses a local signing key at
`%LOCALAPPDATA%\Garmin\ConnectIQ\TargetRunDev\developer_key.der`.
Keep the signing key outside the project and use the same key for later builds.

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
