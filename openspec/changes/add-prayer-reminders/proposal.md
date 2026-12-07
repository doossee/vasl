# Add local prayer reminders

## Why

The offline timetable provides prayer instants but cannot alert a person. Issue #52 adds independent reminder preferences and local scheduling for the confirmed city. The contract lets #51 and #55 build their controls and preview before platform delivery is integrated.

## What changes

- Persist a delivery mode and lead time per obligatory prayer.
- Reconcile pending reminders against the current timetable, permission state and preferences.
- Expose permission and Android battery-management recovery through the reminder service.

## Impact

Affected capability: `prayer-reminders`. Reuses the timetable from #31 and the confirmed location from #73. Issue #53 verifies full adhan with approved audio. Issue #80 owns the separate Fajr wake-up alarm.
