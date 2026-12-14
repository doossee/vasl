# Edit prayer calculation settings

## Why

The Prayer tab shows the offline schedule, but the calculation settings supported by #31 are unavailable in the app. Issue #34 lets a person see the active settings and apply deliberate overrides.

## What changes

- Add an editor in the Prayer tab for method, Asr rule, high-latitude rule, Fajr and Isha twilight angles, and signed minute offsets for the six timetable entries.
- Show the saved values when opening the editor. Save a complete replacement on confirmation and refresh the timetable and its next prayer. Cancelling discards the draft.
- Verify the editor against the bundled local timetable and the existing foreground city confirmation flow.

## Scope

Frontend #34. See product SPEC §3.2 and §7 and app design §7 and §9. The change uses the existing calculator, local tables, city picker and storage. It adds no dependency, font or asset.

## Decision for approval

The backend contract defines field types and unset values. It gives no permitted ranges for twilight angles or minute offsets. Confirm the input limits before implementation.
