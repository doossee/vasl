## ADDED Requirements

### Requirement: Replace the pending wake-up alarm

The app SHALL keep at most one pending Fajr wake-up alarm and replace it when a confirmed city or civil date change produces a different next trigger.

#### Scenario: Confirming a new city replaces the pending alarm once

- **WHEN** a wake-up alarm is pending at 2026-12-07 01:50 UTC
- **AND** a confirmed city change produces a next trigger of 2026-12-07 02:05 UTC
- **AND** reconciliation runs twice
- **THEN** exactly one wake-up alarm is pending at 2026-12-07 02:05 UTC

### Requirement: Cancel the disabled wake-up alarm

The app SHALL cancel its pending Fajr wake-up alarm when disabled and preserve independently configured prayer reminders.

#### Scenario: Disabling preserves the Fajr prayer reminder

- **WHEN** a wake-up alarm is pending at 2026-12-07 01:50 UTC and a Fajr prayer reminder is pending at 2026-12-07 01:40 UTC
- **AND** the person disables the wake-up alarm
- **THEN** zero wake-up alarms are pending
- **AND** the Fajr prayer reminder remains pending at 2026-12-07 01:40 UTC

### Requirement: Report scheduling permission failures

The app SHALL report when a platform permission prevents scheduling a Fajr wake-up alarm.

#### Scenario: The platform denies exact alarm access

- **WHEN** scheduling the next wake-up alarm at 2026-12-07 01:50 UTC fails because Android exact alarm access is denied
- **THEN** the app reports the exact alarm permission failure and no wake-up alarm is pending

### Requirement: Preview within the Fajr window

The app SHALL accept whole-minute offsets from Fajr through one minute before sunrise. The default offset SHALL be ten minutes. A stored offset outside a date's window SHALL make that date ineligible. The next preview SHALL use a future instant.

#### Scenario: Initial and boundary offsets

- **WHEN** Fajr is at 2026-12-07 01:30 UTC, sunrise is at 02:00 UTC and the current time is 01:00 UTC
- **THEN** the default offset previews 01:40 UTC and the maximum offset is 29 minutes
- **AND** offset 0 previews 01:30 UTC and offset 29 previews 01:59 UTC
- **AND** offsets 30 and 31 have no trigger on that date

#### Scenario: Skip a shortened window

- **WHEN** the saved offset is 30 minutes and on 2026-12-07 Fajr is at 01:30 UTC and sunrise is at 02:00 UTC
- **AND** on 2026-12-08 Fajr is at 01:35 UTC and sunrise is at 02:10 UTC
- **THEN** the next preview is 2026-12-08 02:05 UTC

#### Scenario: Replace an elapsed trigger

- **WHEN** it is 2026-12-07 01:40 UTC and that date's trigger is 01:40 UTC
- **AND** the next date's eligible trigger is 2026-12-08 01:42 UTC
- **THEN** the next pending wake-up alarm is at 2026-12-08 01:42 UTC
