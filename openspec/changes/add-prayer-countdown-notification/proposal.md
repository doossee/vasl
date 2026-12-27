# Add the lock-screen prayer countdown notification

## Why

Issue #65 needs a glanceable live countdown on the lock screen. Android has no lock-screen app widgets, so the approved Android surface is an ongoing public notification with a live Chronometer driven by the #79 snapshot.

## What Changes

- Post an ongoing, silent, public Android notification with the next prayer title, city and local time and a live countdown.
- Show localized stale and unavailable guidance when the snapshot expires or is missing; tapping opens the prayer timetable.
- Update the notification when the app publishes or expires the snapshot and on app resume.

## Capabilities

### New Capabilities

- `prayer-countdown-notification`: Android lock-screen countdown notification.

## Impact

Frontend issue #65 consumes the existing `vasl_prayer_widget` snapshot and `WidgetNavigation`. iOS WidgetKit/ActivityKit lock-screen surfaces remain a recorded iPhone/macOS check (see `docs/testing/lock-screen-countdown.md`). No new package or recording is needed; the notification uses one small vector status icon `app/android/app/src/main/res/drawable/ic_stat_countdown.xml` listed in the design.
