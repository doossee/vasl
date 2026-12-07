## ADDED Requirements

### Requirement: Publish the current prayer widget snapshot

The app SHALL provide the confirmed city, its adjusted civil-day timetable and next obligatory prayer for the prayer timetable destination. A missing confirmed city SHALL yield an unavailable snapshot.

#### Scenario: Read without a confirmed city

- **WHEN** a refresh at 2026-12-07 12:00 UTC has no confirmed city
- **THEN** the snapshot is unavailable and the destination is the prayer timetable

#### Scenario: Replace the current timetable

- **GIVEN** the 2026-12-07 Tashkent timetable has Isha at 13:12 UTC
- **WHEN** a settings change moves Isha to 13:17 UTC and the snapshot is refreshed at 12:00 UTC
- **THEN** both the timetable entry and the next prayer show 13:17 UTC
- **AND** the destination is the prayer timetable

### Requirement: Indicate and refresh stale data

The app SHALL expire snapshots when the recorded next prayer arrives or the confirmed city's civil day ends, whichever is earlier, and refresh at those boundaries when active. Readers SHALL be able to detect expiry independently of refresh.

#### Scenario: Pass the last prayer

- **GIVEN** the 2026-12-07 Tashkent snapshot's next prayer is Isha at 13:12 UTC
- **WHEN** it is read at 13:12 UTC before a refresh
- **THEN** it is stale
- **AND** on refreshing at 13:12 UTC the next prayer is Fajr at 01:06 UTC on 2026-12-08 and the new snapshot stays current until 19:00 UTC on 2026-12-07

#### Scenario: Roll over in the selected city

- **GIVEN** Tashkent's 2026-12-07 snapshot expires at 19:00 UTC
- **WHEN** the active app reaches 19:00 UTC on 2026-12-07
- **THEN** the published timetable is for 2026-12-08

#### Scenario: Clear a previously published city

- **GIVEN** Tashkent's 2026-12-07 snapshot was published at 12:00 UTC
- **WHEN** a refresh finds no confirmed city
- **THEN** the snapshot is unavailable and carries no city timetable