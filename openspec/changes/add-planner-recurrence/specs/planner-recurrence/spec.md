## ADDED Requirements

### Requirement: Expand recurring schedules

The planner SHALL expand daily, weekday, weekly, monthly and custom weekday schedules from their first eligible civil date. Fixed-clock starts SHALL retain their local time. Prayer-relative starts SHALL retain their prayer and offset.

#### Scenario: Expand the first week of a schedule

- **WHEN** a schedule beginning on Monday 2026-12-07 is queried through Sunday 2026-12-13
- **THEN** daily includes December 7 through 13
- **AND** weekdays includes December 7 through 11
- **AND** weekly includes December 7
- **AND** custom Tuesday and Thursday includes December 8 and 10

### Requirement: Preview a recurring schedule

The planner SHALL expose the next occurrence, occurrence count in a selected month and duration without creating a saved schedule.

#### Scenario: Preview weekly reading

- **WHEN** a 20-minute weekly activity starting Monday 2026-12-07 at 09:00 is previewed from 2026-12-08 for December 2026
- **THEN** its next occurrence is 2026-12-14 at 09:00
- **AND** the month contains four occurrences with a duration of 20 minutes each
- **AND** no activity is saved

### Requirement: Preserve previous occurrences

Editing a saved series or a single occurrence SHALL preserve occurrences before the effective edit.

#### Scenario: Edit a daily schedule from a selected date

- **WHEN** a daily activity starts at 09:00 from 2026-12-07 and is changed to 10:00 from 2026-12-09
- **THEN** the December 7 and 8 occurrences still start at 09:00
- **AND** the December 9 and 10 occurrences start at 10:00 after reopening storage

#### Scenario: Edit a single occurrence

- **WHEN** a daily activity starts at 09:00 and only its 2026-12-09 occurrence is moved to 10:00
- **THEN** the December 8 and 10 occurrences still start at 09:00
- **AND** the December 9 occurrence starts at 10:00 after reopening storage

### Requirement: Skip unavailable monthly dates

The planner SHALL omit a monthly occurrence when the selected day of month does not exist, and retain the original day for subsequent months.

#### Scenario: The 31st across short months

- **WHEN** an activity repeats monthly starting 2027-01-31
- **THEN** the occurrences through May are 2027-01-31, 2027-03-31 and 2027-05-31
- **AND** a preview from 2027-02-01 returns 2027-03-31 and a February count of zero

#### Scenario: February 29 in a leap year

- **WHEN** an activity repeats monthly starting 2027-01-29
- **THEN** the next occurrence from 2027-02-01 is 2027-03-29
- **AND** the next occurrence from 2028-02-01 is 2028-02-29, with a February count of one

### Requirement: Resolve recurring activities within a planner day

The planner SHALL assign resolved occurrences to the day between opening Maghrib inclusive and closing Maghrib exclusive. An occurrence with a missing prayer anchor SHALL have no scheduled instant.

#### Scenario: Occurrences at Maghrib

- **WHEN** Maghrib is 17:00 on 2026-12-08 and on 2026-12-09 and a daily activity starts 15 minutes after Maghrib
- **AND** another daily activity starts exactly at Maghrib
- **THEN** the planner day opening on 2026-12-08 contains starts at 17:00 and 17:15 on December 8
- **AND** the December 9 starts belong to the next planner day
