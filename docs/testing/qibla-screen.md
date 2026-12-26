# Verify the offline qibla screen (#63)

The confirmed prayer city supplies the offline bearing. Open the **Qibla** tab; the screen combines the numeric bearing with phone compass guidance and never requests location permission.

| Flow | What to check |
|---|---|
| Turning | With a confirmed city at 21.42250° N, 38.82618° E and bearing **89.82°**, heading 80° asks to **Turn 10° clockwise**; the compass semantics announce the same turn in degrees. Heading 90° asks to **Turn 10° counterclockwise**. |
| Aligned | Heading within 5° inclusive shows **You are facing the qibla.** and vibrates briefly once on entering alignment, not on repeated aligned readings. |
| Calibration | An unreliable OS reading shows **Calibrate the compass: move the phone in a figure-eight motion.** while keeping the numeric bearing visible. |
| Unavailable sensor | Without a usable compass heading, **Compass unavailable. The numeric bearing still shows the qibla direction.** appears and the numeric bearing stays readable. |
| Location unavailable | With no confirmed city, **Choose a city to calculate the qibla direction.** appears with **Choose a city**, which opens the prayer city picker. |
| Loading and errors | Loading shows **Finding the qibla direction…**; a stream error or empty stream shows **Could not load the qibla direction.** with **Retry**. |
| Lifecycle | Changing the confirmed city or resuming the app reopens the guidance stream; leaving the tab cancels it. |
| Tips | The app-bar info button opens **Qibla tips** with guidance to hold the phone flat, refresh the confirmed city while travelling, and move away from metal and electronics. |
| Accessibility and localization | Compass and bearing expose labels and values to screen readers, status text is a live region, and all four languages, both themes and 320 x 568 dp at text scale 2.0 render without overflow. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/qibla/widgets/qibla_screen_test.dart
flutter test
flutter test -d <android-device-id> integration_test/qibla_screen_device_test.dart
flutter drive --driver=test_driver/qibla_screenshot_driver.dart --target=integration_test/qibla_screen_device_test.dart -d <android-device-id> --dart-define=VASL_QIBLA_SCREENSHOTS=true
```

The screenshot driver writes the turning, aligned, calibration, heading-unavailable, tips, location-unavailable and dark aligned PNGs under `app/build/qibla-screenshots/` by default.

## Physical compass check

The widget and device tests use provider overrides for compass states. Physical compass accuracy, interference, airplane-mode alignment and iOS true heading remain part of the phone check in [Offline qibla compass verification](offline-qibla.md).

## Test-first record

Before implementation, the new Qibla widget tests failed because the app had no Qibla tab or screen (`+1 -18: Some tests failed.` across the Qibla and shell suites). After implementation all 15 Qibla widget tests pass, including the 8 localized small-screen cases.

## Verification record

```text
Formatter: Formatted 275 files (0 changed) in 3.42 seconds.
Analyzer: No issues found! (ran in 7.0s)
Focused qibla suite: +15: All tests passed!
Full Flutter suite: +673: All tests passed!
Android emulator integration and screenshot drive: +2: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```

The Android 16 `vasl_frontend_verify_20261222` emulator captured turning, aligned, calibration, heading-unavailable, tips, location-unavailable and dark aligned screenshots. Physical compass alignment, interference, airplane-mode and iOS true-heading checks remain recorded in the physical compass check above.
