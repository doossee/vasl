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
