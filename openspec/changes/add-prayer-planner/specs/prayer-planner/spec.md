## ADDED Requirements

### Requirement: Sunset-to-sunset planner date

The planner SHALL name each day after the local civil date of its opening Maghrib. Each day SHALL include its opening Maghrib and exclude its closing Maghrib.

#### Scenario: Today changes at Maghrib but not at midnight

- **WHEN** local Maghrib is 17:00 on 2026-12-08 and 17:01 on 2026-12-09
- **THEN** 2026-12-08 at 16:59 belongs to planner date 2026-12-07
- **AND** 2026-12-08 at 17:00 and 2026-12-09 at 00:00 belong to planner date 2026-12-08
- **AND** 2026-12-09 at 17:01 belongs to planner date 2026-12-09

#### Scenario: Missing sunset

- **WHEN** the timetable for 2026-12-09 has no Maghrib
- **THEN** the planner day opening on 2026-12-08 is unavailable

### Requirement: Prayer interval timeline

The planner SHALL expose intervals from available obligatory prayers within the requested day. An activity SHALL belong to the interval that contains its resolved start.

#### Scenario: Classify a morning activity

- **WHEN** on 2026-12-09 Fajr is 06:10, sunrise is 07:30 and Dhuhr is 12:20
- **AND** an activity starts at 08:00 at the same location
- **THEN** the activity belongs to the Fajr interval from 06:10 inclusive to 12:20 exclusive

### Requirement: Resolve activities after a confirmed city change

The planner SHALL keep a pending fixed-clock activity at its stored local date and time in the confirmed city. It SHALL resolve a pending prayer-relative activity from that city's prayer and stored offset. It SHALL preserve a completed activity's actual scheduled instant until reopened.

#### Scenario: Fixed and prayer-relative starts during travel

- **WHEN** on 2026-12-08 a pending activity is fixed at 09:00, another is 15 minutes after Dhuhr, and a third was completed with a resolved start at 09:30 UTC
- **AND** the person confirms a move from UTC+05:00 where Dhuhr is 12:20 to UTC+04:00 where Dhuhr is 12:40
- **THEN** the pending fixed start becomes 05:00 UTC and the pending prayer-relative start becomes 08:55 UTC
- **AND** the completed start remains 09:30 UTC

#### Scenario: Missing prayer anchor

- **WHEN** an activity is set for 15 minutes after Fajr on 2026-12-09 and the timetable has no Fajr that day
- **THEN** the activity is available as unresolved with no scheduled instant

### Requirement: Activity changes persist locally

The planner SHALL store one-off activity fields and completion locally. Cancelling an unsaved draft SHALL leave saved data unchanged. Cancelling a saved activity SHALL remove it.

#### Scenario: Edit, complete, cancel and reopen storage

- **WHEN** a person saves Reading in category learning for 20 minutes at 09:00 on 2026-12-08, edits its duration to 30 minutes and completes it
- **AND** the app is closed and reopened
- **THEN** one activity is present with the edited duration, learning category and completion
- **AND** reopening the activity clears its completion
- **AND** cancelling the saved activity leaves no activity after another restart

#### Scenario: Cancel a draft

- **WHEN** a draft for Reading on 2026-12-08 inherits Maghrib, keeps its fields when the editor opens, and is then cancelled
- **THEN** the saved activities for that day are unchanged
