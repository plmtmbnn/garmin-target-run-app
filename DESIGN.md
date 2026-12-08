# Target Run wearable design

Target: the 390 x 390 round AMOLED display on Garmin vivoactive 5.
Direction: a bold sports instrument with one dominant number per page.
Energy 2, rhythm 1, motion 1. Stable layouts support quick glances while running.

## Screen structure

- Keep five separate run screens, each with no more than three labeled stats.
- Target: ahead/behind time, remaining kilometers, and remaining time.
- Run: total distance and elapsed time.
- Pace: required pace, current pace, and average lap pace, all per kilometer.
- Heart rate leads with current bpm, then average bpm.
- Lap: active lap time, lap number, and lap distance. Lap number counts toward the three-stat limit.
- Recording, pause, and GPS status stay in a fixed footer.
- Brief notifications replace the page heading, never the status or running metrics.
- Five short marks show the current page. A menu glyph identifies the existing tap action.

## Visual choices

- Black saves illuminated AMOLED area and keeps the running data prominent.
- Warm white and sage-gray system text provide hierarchy without extra decoration.
- Warm yellow highlights progress, selection, and primary actions, adapting the supplied reference to dark AMOLED.
- Amber marks pause and GPS loss. Text also identifies ahead/behind states.
- A 270-degree perimeter arc shows actual distance progress on Target and Run only.
- Garmin system numeric fonts keep digits crisp without shipping font assets.
- The main number uses the 99 px line-height font when it fits; longer values shrink without truncation.
- Setup has two clear edit regions and one primary action. Shared bounds drive drawing and touch handling.
- Motion is limited to data updates and native navigation. No decorative animation or forced backlight.

Use semantic color constants in the view. Verify normal text at 4.5:1 contrast or better.
Keep text inside the 187 px inset circle and prevent label/value collisions.

## Running refresh, 8 December 2026

- Black and one yellow accent give the reference's bold contrast without lighting the entire AMOLED face.
- Each page has one dominant number. Supporting values are taller than their labels, checked with device font metrics.
- A charcoal panel with 24 px corners groups supporting values and softens the geometry without shadows or nested cards.
- Fixed hero, panel, footer, and page-mark positions keep updates stable and swipes responsive.
- Supporting durations of ten hours or more show hours/minutes, for example 24h00; the main time value keeps seconds.
- ENERGY 2 / RHYTHM 1 / MOTION 1: bold at a glance, predictable composition, restrained motion. No new animation loop or image assets.
