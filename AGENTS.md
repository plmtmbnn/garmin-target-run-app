# Target Run contributor instructions

## Project and scope

Target Run is a Garmin Connect IQ watch app for vivoactive5, a 390 x 390 round
AMOLED device. It uses Monkey C and Garmin APIs, with no runtime dependencies.
Inspect the current source and Git diff before editing. Preserve unrelated work.

- `source/TargetRun.mc`: app lifecycle, GPS, recording, targets, laps, drawing, and input.
- `source/TargetRunTests.mc`: simulator tests, fake recording sessions, and device-font layout checks.
- `manifest.xml` and `monkey.jungle`: supported device, permissions, and build configuration.
- `resources/`: strings and launcher icon.
- `DESIGN.md`: visual rules; `TESTING.md`: evidence and physical-watch checks.
- `docs/images/`: real simulator screenshots used by README.

Keep changes small, follow existing conventions, and avoid new abstractions or
dependencies unless necessary. When available, apply Ponytail for implementation
simplicity and Caveman for concise communication. Apply UI skills according to
their scope; preserve DESIGN.md and explicit user requirements.

## Behavior that must remain intact

- Start must be visibly disabled and rejected in code without a fresh, valid GPS fix.
- Required pace updates every five seconds. Target elapsed time includes pauses and menus.
- Auto laps use overall 1 km thresholds; manual laps never reset the overall target.
- Swipes and Back only change running pages. Lap and finish require explicit actions.
- Preserve pause/resume, save, confirmed discard, and retry after failed save.
- Handle missing HR and temporary GPS loss without losing the recording.
- Each running page has at most three labeled stats; values are larger than labels.
- Keep text within round safe margins, using actual Garmin font measurements.
- Do not replace Garmin activity distance with coordinate-based distance estimates.

## Build and verify

Use the PowerShell commands in README.md with your own signing key outside the
repository. The target is `vivoactive5`; build normal and test variants with `-w`.
Run the Monkey C tests in the simulator after behavior or layout changes.
For UI changes, inspect actual simulator rendering and exercise relevant controls.
Update screenshots when the UI changes, and label simulated data honestly.

Never commit signing keys, generated binaries, device activity files, or private
location data. Keep generated output under ignored `bin/`. Do not edit an old
`.prg` to make a source change.

Record build/test results and unperformed checks in TESTING.md. Simulator GPS is
synthetic; never claim it proves real satellite acquisition, wrist HR, haptics,
or outdoor readability. Review `git diff --check` and the final staged diff.

## Commit and publication convention

Use Conventional Commits 1.0.0 for new commit messages. Follow
CONTRIBUTING.md for syntax, types, scopes, and breaking-change notation.
Do not rewrite existing history solely to adopt the convention.
Do not commit, push, publish, or create a release unless the user requests it.
