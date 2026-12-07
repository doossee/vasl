# Local prayer reminder design

## Consumer contract

Keep value types in `app/lib/domain/models/prayer_reminder.dart`. Reuse `PrayerTime` from the timetable. A `PrayerReminderPreference` holds a `PrayerReminderMode` (off, vibration, short adhan or full adhan) and a non-negative `Duration` before the prayer. It provides `triggerFor(DateTime)` for #55. An absent preference is off and uses a zero lead time. Reject sunrise as an input to preference methods.

`PrayerReminderStatus` reports whether local scheduling is supported, notifications are permitted, exact alarms are permitted where applicable, and Android battery restrictions are active. Battery restrictions are separate from notification and exact alarm permissions. Recovery actions are notifications, exact alarms and battery settings.

Define the service in `app/lib/data/services/notifications/prayer_reminders.dart`:

```dart
abstract interface class PrayerReminders {
  Future<PrayerReminderPreference> loadPreference(PrayerTime prayer);
  Future<void> savePreference(PrayerTime prayer, PrayerReminderPreference preference);
  Future<PrayerReminderStatus> status();
  Future<void> openSettings(PrayerReminderRecovery recovery);
  Future<void> reconcile();
}
```

Wire `prayerRemindersProvider` in `app/lib/config/dependencies.dart`. Publish `FakePrayerReminders` under `app/testing/fakes/`. Follow the architecture's provider override pattern until the platform integration lands. Saving a preference persists it and reconciles immediately. Errors reach the caller. Returning from system settings triggers reconciliation through the app's foreground lifecycle.

## Reconciliation and delivery

Read the confirmed city's timetable, including manual calculation offsets, and subtract the configured lead time from each available obligatory prayer. Cover seven selected-city civil dates starting with the current date, and keep future trigger instants only. For 2026-12-07 the last covered civil date is 2026-12-13. Skip dates without a timetable and prayers without an instant. Store preferences locally using shared preferences; use the injected clock and the selected city's civil dates. Reconcile on foreground entry, confirmed-city changes, calculation-setting changes and preference changes. Read permission status again on each pass.

Use a stable platform reminder identifier derived from the prayer and its civil date. Compare with already pending prayer reminders, keep unchanged entries, replace changed entries, and remove stale entries, including when a permission is lost. Serialize reconciliation so overlapping requests converge on the latest state. Reserve a namespace separate from other features' notifications. Never request background location or send data off the device.

Use Android exact alarms when allowed and local notifications on iOS. Use the system sound for adhan modes in development until approved audio is available. Issue #53 owns delivery with approved audio and physical full-adhan verification. Expose Android settings for battery-management recovery and test the recovery on the physical target. The UI for permission recovery belongs to #51.
