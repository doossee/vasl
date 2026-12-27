# Prayer countdown notification design

`app/android/app/src/main/kotlin/uz/vasl/app/PrayerCountdownPresenter.kt` reads the published snapshot and reuses `PrayerWidgetPresenter` for state, city, prayer name, local time and accessibility summaries. Current snapshots format localized `Next prayer: {prayer}` and `{city} · {time}` plus `Time remaining`; stale snapshots show `Prayer times are out of date` / `Open Vasl to refresh.`; missing or unknown payloads show `Prayer times unavailable` / `Open Vasl to choose a city.`.

`PrayerCountdownNotifier.kt` posts notification id `6501` on channel `vasl_prayer_countdown` with `VISIBILITY_PUBLIC`, `setOngoing(true)`, `onlyAlertOnce`, silent mode, a custom RemoteViews layout containing `Chronometer` in countdown mode (`elapsedRealtime + remaining`), localized titles, text and content descriptions, and the `WidgetNavigation.timetable` PendingIntent. It skips posting when notifications are disabled or the Android 13+ permission is not granted.

`PrayerWidgetUpdater.updateAll` and `PrayerWidgetSnapshotStore.publish` call `PrayerCountdownNotifier.update`, so app refreshes, city/settings changes, expiry alarms and resume keep the notification aligned. Tapping opens the Prayer tab through the existing widget launch channel. Strings live in Android resources for `en`, `ru`, `uz` and `uz_Cyrl`.

The debug channel `uz.vasl.app/prayer_countdown_test` exposes localized presentation, active notification facts and update/cancel for the Android integration test. `docs/testing/lock-screen-countdown.md` records the verification, screenshots and the remaining iPhone/iOS check.
