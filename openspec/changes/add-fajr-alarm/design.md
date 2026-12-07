# Fajr wake-up alarm design

The approved policy uses a whole-minute offset after Fajr, beginning at zero and ending one minute before sunrise. The initial offset is ten minutes. A date is ineligible when the saved offset falls outside its window. Only future instants are scheduled. Use the confirmed city's adjusted timetable and preserve the offset across city changes and shortened windows.

## Contract

In `app/lib/domain/models/fajr_alarm.dart`, add `FajrAlarmPreference`, `FajrAlarmPreview` and `FajrAlarmState`. The preview carries Fajr, sunrise and the trigger as UTC instants. The state carries the preference, today's maximum offset, the next preview, and the platform permission failure if any. Disabled alarms still have a preview.

Add `FajrAlarm` in `app/lib/data/services/notifications/fajr_alarm.dart` with `read()`, `save(preference)`, `reconcile()` and `openSettings(recovery)`. Add `fajrAlarmProvider` in `config/dependencies.dart`, `FakeFajrAlarm` under `app/testing/fakes/`, and shared tests under `app/test/data/services/`.

## Production

Implement `LocalFajrAlarm` in `app/lib/data/services/notifications/fajr_alarm_local.dart` with the prayer repository, injected clock, SharedPreferences, and the existing platform scheduler channel. Give it a dedicated identifier and system sound channel. Isolate that identifier from per-prayer reminder reconciliation. Refresh on entry, resume, confirmed city and timetable changes, and confirmed-city midnight and trigger while active. Use exact Android alarms and iOS local notification authorization. Document platform limitations.
