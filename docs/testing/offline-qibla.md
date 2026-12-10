# Offline qibla compass verification

The confirmed prayer city supplies the origin of the qibla bearing. To use compass guidance while traveling, confirm the city closest to the actual device location. The numeric bearing works without a sensor, a network connection or a location grant.

Android estimates true north using the OS declination model for that city. iOS uses the true heading Core Location calculates from the phone's current position. A location grant is optional. On iOS the live compass stays unavailable until Core Location supplies true heading under an existing foreground grant. Opening the compass does not prompt for location. Neither platform stores compass or location samples.

## Android and iOS phone check

1. Run `flutter test -d <device> integration_test/qibla_compass_device_test.dart` in `app/` to smoke-test the native subscription. An emulator or simulator can report unavailable.
2. With the #63 screen, confirm the local city, enable airplane mode and place the phone flat away from metal. On iOS, allow foreground location before entering airplane mode.
3. Check the numeric bearing against a true-north reference. Rotate across north in both directions and verify that the requested turn follows the shortest path. Move within 5° of the target and verify alignment. Tilt or move near a magnetic interference source to exercise calibration.
4. Background and reopen the screen. Confirm the reading resumes without stale alignment. On iOS, deny location in Settings and confirm the numeric bearing stays visible while live guidance becomes unavailable.

## Recorded verification

- Android API 36 emulator: the debug APK built and the subscription smoke test passed (`+1: All tests passed!`), including cancellation and a fresh subscription.
- Physical compass accuracy and interference remain part of the phone check with the #63 screen.
