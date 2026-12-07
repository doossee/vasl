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
