# Fajr wake-up alarm device check

Issue #80 keeps one pending wake-up alarm at the next future trigger allowed by the confirmed city's Fajr and sunrise. The person can choose whole minutes starting at Fajr. The default is ten minutes. A date is skipped when its window cannot fit the saved offset. The search considers one year of civil dates to cover seasonal window changes. Rescheduling runs on app open or resume, after city, timetable or system clock changes, and while the app is active at the city's midnight or after the notification is delivered. Open the app again to schedule later occurrences after leaving it inactive.

## Android

The wake-up alarm uses the system exact alarm clock and a dedicated notification channel with the system alarm sound. Notifications and exact alarm access are both required. The app reports the denied permission and opens its settings. The system controls sound, channel settings and interruption behavior.

## iOS

The wake-up alarm uses a system local notification with sound. It requires notification authorization and follows the device's notification and sound settings. A local notification does not provide an alarm that overrides silent mode.

## Scheduling and cancellation check

Use a debug install on a test device or emulator with notification permission and, on Android, exact alarm access. The integration test schedules an independent prayer reminder, replaces the wake-up alarm, then cancels it while verifying the prayer reminder stays pending.

```sh
flutter test -d <device> integration_test/fajr_alarm_device_test.dart
```

## App screen check (#54)

From the Prayer tab, tap the alarm icon in the app bar to open **Fajr alarm**.

| Flow | What to check |
|---|---|
| Preview | For 2026-12-07 01:00 UTC with Fajr 01:30 UTC and sunrise 02:00 UTC in Tashkent, the disabled default previews **06:40** on Monday, 7 December 2026, with **Fajr 06:30**, **Sunrise 07:00**, **10 minutes after Fajr** and today's 29-minute window. |
| Enable and disable | Turning **Wake-up alarm** on schedules 01:40 UTC; turning it off cancels it and keeps the preview and offset. |
| Offset choices | The whole-minute slider covers 0 through today's maximum: 0 previews **06:30** (At Fajr) and 29 previews **06:59** (one minute before sunrise). |
| Next day | A saved 30-minute offset skips a 29-minute day and previews **07:05** on Tuesday, 8 December 2026 (Fajr 06:35, sunrise 07:10). |
| City change | Changing the confirmed city replaces the preview and the single pending alarm while preserving the offset. |
| Permissions | Unsupported, notification and exact-alarm blocks show their own message; notification and exact-alarm blocks offer the matching settings recovery and report opening or failure. |
| Errors and empty states | Loading, load failure with Retry, missing timetable and no upcoming trigger for the offset are distinct states. A held save disables both controls; a failed save keeps the stored preference and offers Retry. |
| Accessibility and localization | The switch and offset control expose labels, values and adjustable actions; all four languages, both themes and 320 x 568 dp at text scale 2.0 render without overflow. |

## Reference offset check

Pillars' Fajr Smart Alarm is a Premium iPhone feature (Pillars FAQ, checked 26 December 2026); its Android build on the connected test phone has per-prayer Silent, Notification and Athan modes but no Fajr alarm screen. Verifying the reference's slider offset choices therefore requires an iPhone and remains open for #54.

## Automated verification (#54)

From `app/`:

```sh
flutter test test/ui/prayer/widgets/fajr_alarm_test.dart
flutter test
flutter analyze
flutter drive --driver=test_driver/fajr_alarm_screenshot_driver.dart --target=integration_test/fajr_alarm_screen_device_test.dart -d <device> --dart-define=VASL_FAJR_ALARM_SCREENSHOTS=true
```

The screenshot driver writes the preview, next-day and permission-blocked PNGs under `build/fajr-alarm-screenshots` by default. The device test passed on the `vasl_frontend_verify_20261222` Android emulator. Installing the debug APK on the connected Xiaomi 2201116PG physical phone was blocked by MIUI with `INSTALL_FAILED_USER_RESTRICTED: Install canceled by user`; the iPhone reference check above also remains.

## Test-first record

Before implementation, all 20 initial widget tests failed because the Prayer screen had no Fajr alarm entry. After implementation all 27 pass, including the resumed lifecycle, loading, post-persistence retry, unreadable-state reload, trigger/midnight refresh, Russian plural forms and localization/small-screen cases.

## Verification record

```text
Formatter: Formatted 264 files (0 changed)
Analyzer: No issues found!
Focused Flutter suite: +27: All tests passed!
Android device/emulator integration test: +2: All tests passed!
Full Flutter suite: +623: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
