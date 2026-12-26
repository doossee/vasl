# Verify the home-screen prayer widgets (#64)

The app publishes the confirmed city's timetable and next prayer to `vasl_prayer_widget`. Two Android home-screen widgets read only that payload: **Next prayer** (compact) and **Today's prayers** (six-row day list). Both open the Prayer tab when tapped. No network, location or coordinate is used by a widget.

## Android home-screen check

1. Install a debug build on an Android device or emulator with the app opened at least once and a confirmed city published.
2. Long-press the home screen, open **Widgets**, find **vasl**, and place **Next prayer** and **Today's prayers**.
3. With the Tashkent fixture for 2026-12-07 (Fajr 01:06, Sunrise 02:29, Dhuhr 07:19, Asr 10:12, Maghrib 11:57, Isha 13:12 UTC; next Isha at 13:12 UTC), **Next prayer** shows **Tashkent**, **Next prayer**, **Isha**, **18:12**. **Today's prayers** shows Fajr 06:06, Sunrise 07:29, Dhuhr 12:19, Asr 15:12, Maghrib 16:57, Isha 18:12 in that order.
4. After Isha at 13:12 UTC the next-prayer widget replaces the old upcoming prayer with **Out of date. Open Vasl to refresh.**; the list keeps its rows and shows the same stale line. With no stored snapshot or an unknown payload version both widgets show **Prayer times unavailable. Open Vasl to choose a city.**
5. Change the calculation method or city in the app, or let the app refresh after Isha. The widgets redraw with the new city, time or next Fajr from the replacement snapshot. Publishing the snapshot also schedules a native expiry update at `validUntil`, so the widget turns stale even while the app is inactive.
6. Tap either widget. The app opens on the **Prayer** tab, both from a cold launch and from another tab in the running app.
7. Screen readers announce the root content description, for example **Next prayer: Isha at 18:12 in Tashkent. Open prayer timetable.** and **Prayer times for Tashkent. Next prayer Isha at 18:12. Open prayer timetable.** Stale and unavailable descriptions keep the timetable action.
8. Switch the system language to each of `en`, `ru`, `uz` and `uz_Cyrl`: labels, prayer names, guidance and descriptions are localized. Both light and dark system themes use the Vasl palette. The next-prayer widget fits one cell at 180 x 70 dp and at 2x font scale in a 267 x 104 dp cell. The list widget uses a compact two-column grid, advertises a 180 dp (three-cell) minimum height and is measured for current and stale states at 250 x 180 dp and at 2x font scale in a 360 x 344 dp launcher cell.

## Automated verification

From `app/`:

```sh
flutter test test/data/services/widgets/prayer_widget_launch_test.dart
flutter test test/ui/shell/vasl_shell_test.dart
flutter test
flutter test -d <android-device-id> integration_test/prayer_home_widget_device_test.dart
```

The device integration test publishes fixture snapshots through the real Android snapshot store, asserts the presenter and inflated RemoteViews texts, content descriptions, clickability, compact and large-text layout fit, update requests, scheduled expiry with an injected native test clock, all four locales, stale and unavailable boundaries, and the widget-to-app timetable channel. The screenshots for the PR are stored on the `evidence/64-home-screen-widgets` branch.

## Scope note

The published snapshot contract from #79 is an Android app-private store. The Android widgets are implemented and verified here. An iOS WidgetKit home-screen extension needs an App Group container, Xcode target setup and macOS verification; that additional platform surface remains outside this Android snapshot contract.

## Test-first record

Before implementation, the new shell navigation tests failed because the shell had no widget launch handling (`+4 -2: Some tests failed.`). The widget launch channel and Android device integration tests were added with the native widgets and pass against the real Android bridge.

## Verification record

```text
Formatter: Formatted 280 files (0 changed) in 3.81 seconds.
Analyzer: No issues found! (ran in 11.9s)
Focused widget launch and shell suites: +10: All tests passed!
Android emulator integration test: +1: All tests passed!
Full Flutter suite: +679: All tests passed!
Strict OpenSpec: Totals: 21 passed, 0 failed (21 items)
```

The Android 16 `vasl_frontend_verify_20261222` emulator placed both widgets on the home screen, showed the current, stale and unavailable states and opened the app from the widget. The screenshots cover next prayer, day list, stale list and unavailable list.
