# Prayer reminder device check

Issue #52 schedules reminders for seven confirmed-city dates starting today. The scheduler reconciles absolute UTC instants after changes to the confirmed city, calculation settings, device time zone and app foreground state. A reminder suppressed because of missing authorization can be restored before its trigger. Reopening the app also restores the future Android schedule after a reboot.

## Android

Use a debug build on a physical Android device. Install it with a temporary, distinct application ID if a regular Vasl installation is already on the device. Grant notification permission and exact alarm access to the test package. Start with standard battery optimization for the package.

1. Run `flutter test -d <device> integration_test/prayer_reminder_device_test.dart`. It checks that an earlier replacement leaves one Fajr alarm and that cancelling Dhuhr removes its pending alarm. It also opens the system battery optimization settings.
2. Exempt only the test package in those settings, return to the app and rerun with `--dart-define=VASL_TEST_BATTERY_EXEMPT=true`. The app should now report unrestricted battery access and the pending test alarm should still be unique.
3. While outside the test app, confirm one Fajr notification arrives and no cancelled Dhuhr notification arrives. Remove the temporary test package afterward.

## Apple platforms and audio

iOS uses system local notifications. The vibration preference schedules a silent notification. iOS controls whether a silent notification produces haptic feedback. The adhan modes use the default notification sound until approved recordings are available. Full adhan playback, interruption and device evidence with those recordings are tracked in #53.
