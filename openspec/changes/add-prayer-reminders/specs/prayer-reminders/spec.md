## ADDED Requirements

### Requirement: Independent prayer reminder preferences

The app SHALL store an independent delivery mode and lead time for each obligatory prayer on the device. It SHALL default to off with no lead time and exclude sunrise. Trigger time SHALL be the prayer instant minus the configured lead time.

#### Scenario: Changing Fajr leaves Dhuhr enabled

- **WHEN** Fajr has vibration 10 minutes before and Dhuhr has short adhan 5 minutes before
- **AND** the person saves Fajr as off and then reloads the preferences
- **THEN** Fajr is off and Dhuhr still has short adhan 5 minutes before

#### Scenario: Preview subtracts the lead time

- **WHEN** Fajr is scheduled for 2026-12-07 00:30 UTC and its lead time is 10 minutes
- **THEN** its preview trigger is 2026-12-07 00:20 UTC

#### Scenario: Sunrise has no reminder preference

- **WHEN** the person requests a preference for sunrise
- **THEN** the app rejects that request

### Requirement: Reconcile pending reminders

The app SHALL reconcile future prayer reminders after foreground entry and confirmed city, timetable settings, permission or reminder preference changes. The app SHALL keep at most one pending reminder per prayer and civil date, remove stale reminders and preserve pending entries that still match.

#### Scenario: Repeat reconciliation and then move Fajr

- **WHEN** 2026-12-07 Fajr is at 00:30 UTC with a 10-minute lead and reconciliation runs twice
- **THEN** one Fajr reminder is pending at 00:20 UTC
- **AND** when a location, time-zone or method change moves Fajr to 00:45 UTC, only the replacement at 00:35 UTC is pending

#### Scenario: Cover seven civil dates

- **WHEN** reconciliation runs on 2026-12-07 in the confirmed city and future Fajr instants are available through 2026-12-14
- **THEN** 2026-12-13 is the last civil date with a pending Fajr reminder

#### Scenario: Disable one prayer

- **WHEN** 2026-12-07 has pending Fajr and Dhuhr reminders and Fajr is turned off
- **THEN** the Fajr reminder is cancelled and the Dhuhr reminder stays pending

### Requirement: Permission and battery recovery

The app SHALL expose notification permission, Android exact alarm permission and Android battery restriction state separately. It SHALL support opening the corresponding device settings, remove pending prayer reminders when scheduling permission is lost and reconcile again on returning to the foreground.

#### Scenario: Restore exact alarm access

- **WHEN** Android notification permission is allowed, exact alarm access is denied and battery restrictions are active
- **THEN** the app reports the three states independently
- **AND** opening exact alarm settings sends the person to that settings screen

#### Scenario: Permission loss clears prayer reminders

- **WHEN** 2026-12-07 has one pending Fajr reminder and exact alarm access is revoked
- **THEN** reconciliation leaves no pending prayer reminder
- **AND** when access is restored before the trigger and the app returns to the foreground, reconciliation restores one Fajr reminder
