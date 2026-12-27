## ADDED Requirements

### Requirement: Show a live next-prayer countdown notification

Android SHALL post an ongoing, silent, public notification showing the confirmed city, next prayer and local time from the current snapshot, with a live countdown to the next prayer. Tapping SHALL open the prayer timetable.

#### Scenario: Current countdown

- **WHEN** the Tashkent snapshot for 2026-12-07 has Isha at 13:12 UTC and validity through 13:12 UTC, and the countdown renders at 12:00 UTC
- **THEN** the notification title is "Next prayer: Isha", text is "Tashkent · 18:12" and the countdown starts at 1 hour 12 minutes
- **AND** the notification is ongoing, public on the lock screen, silent and opens the timetable when tapped

### Requirement: Show stale and unavailable countdown states

The notification SHALL show stale guidance at or after `validUntil` and unavailable guidance when no readable version 1 snapshot exists, keeping the timetable destination.

#### Scenario: Stale at the validity boundary

- **WHEN** the countdown renders the Tashkent snapshot at 13:12 UTC on 2026-12-07
- **THEN** the title is "Prayer times are out of date" and the text is "Open Vasl to refresh."
- **AND** the countdown is hidden

#### Scenario: No readable snapshot

- **WHEN** the countdown renders without a stored snapshot
- **THEN** the title is "Prayer times unavailable" and the text is "Open Vasl to choose a city."

### Requirement: Update with snapshot changes and localize

Publishing or expiring a snapshot SHALL update the notification, and its text and content descriptions SHALL be localized in `en`, `ru`, `uz` and `uz_Cyrl`.

#### Scenario: Update after a settings change

- **WHEN** the app replaces the Tashkent snapshot with Isha at 13:17 UTC
- **THEN** the notification text shows 18:17

#### Scenario: Localized notification

- **WHEN** the countdown renders the current Tashkent snapshot in `ru`
- **THEN** the title is "Следующий намаз: Иша" and the text is "Tashkent · 18:12"
