## ADDED Requirements

### Requirement: Prayer timetable for the selected city and day

The Prayer tab SHALL show the confirmed city, the civil and Hijri dates and the six daily rows. The person SHALL be able to browse dates and return to today. Missing rows SHALL be labeled unavailable. A missing city SHALL offer the city picker, and a failed load SHALL offer retry.

#### Scenario: Browse a date

- **WHEN** the person opens the Prayer tab for Tashkent on 2026-12-06 and selects the next day
- **THEN** the screen shows 2026-12-07 and its timetable
- **AND** Today restores 2026-12-06

### Requirement: A live countdown for today's next prayer

The timetable SHALL use the provider's next obligatory prayer and update its countdown with the clock. At the selected city's civil midnight the screen SHALL roll to the new day in Today mode.

#### Scenario: After Isha and across midnight

- **WHEN** Tashkent is selected at 2026-12-06 13:16 UTC and next Fajr is at 2026-12-07 01:10 UTC
- **THEN** the screen shows Fajr with 11 hours and 54 minutes remaining
- **AND** at 2026-12-06 19:00 UTC it shows the civil date 2026-12-07 and the countdown is 6 hours and 10 minutes

### Requirement: Manual Hijri correction

The screen SHALL display the timetable's Hijri date and allow a correction of minus one, zero or plus one day. A successful save SHALL refresh the timetable. A failed write SHALL keep the prior correction and show an error. The screen SHALL read back the correction if updating related services fails.

#### Scenario: Correct the date at sunset

- **WHEN** the Tashkent fixture at 2026-12-06 11:57 UTC shows 1448-06-26 with zero correction and the person saves plus one
- **THEN** the screen shows 1448-06-27 and the other calculation settings are retained
