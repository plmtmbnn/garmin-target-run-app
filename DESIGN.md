# Target Run wearable design

Target: the 390 x 390 round AMOLED display on Garmin vivoactive 5.
Direction: a bold sports instrument with one dominant number per page.
Energy 2, rhythm 1, motion 1. Stable layouts support quick glances while running.

## Screen structure

- Keep four separate run screens: Target, Run, Heart rate, and Lap.
- Target leads with ahead/behind time, then required pace and remaining distance/time.
- Run leads with total distance, then elapsed time and current pace.
- Heart rate leads with current bpm, then average bpm.
- Lap leads with active lap time, then lap distance and average pace.
- Recording, pause, and GPS status stay in a fixed footer.
- Brief notifications replace the page heading, never the status or running metrics.
- Four short marks show the current page. A menu glyph identifies the existing tap action.

## Visual choices

- Black saves illuminated AMOLED area and keeps the running data prominent.
- Warm white and sage-gray system text provide hierarchy without extra decoration.
- Lime highlights distance progress, required pace, selection, and the primary setup action.
- Amber marks pause, GPS loss, and being behind. Text also identifies every state.
- A 270-degree perimeter arc shows actual distance progress on Target and Run only.
- Garmin system numeric fonts keep digits crisp without shipping font assets.
- The main number uses the 99 px line-height font when it fits; longer values shrink without truncation.
- Setup has two clear edit regions and one primary action. Shared bounds drive drawing and touch handling.
- Motion is limited to data updates and native navigation. No decorative animation or forced backlight.

Use semantic color constants in the view. Verify normal text at 4.5:1 contrast or better.
Keep text inside the 187 px inset circle and prevent label/value collisions.
