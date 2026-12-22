# Verify the planner timeline (#56)

1. Confirm a prayer city with an available timetable. Open **Home → Habits → Day planner** (the planner icon). The date is the local civil date of the opening Maghrib, not necessarily today's civil date. The current prayer interval has a text label; it is not indicated by color alone.
2. With no planned activities, check that the empty message appears and the prayer intervals remain visible. If the timetable cannot provide the day, the screen instead shows an unavailable message and offers **Retry**.
3. When a saved activity is available for the day, check its title, local start time, duration and life area under the right prayer heading. An activity with a missing prayer anchor appears separately, without an invented start time. Sunrise does not start a new interval.
4. Leave the screen open across local Maghrib. The planner date changes at Maghrib, but it does not change again at midnight. An activity scheduled for 08:00 between Fajr at 06:10 and Dhuhr at 12:20 belongs under Fajr, even if sunrise was at 07:30.

Activity editing, prayer quick entry and browsing other dates are separate issues (#57, #60 and #62).

## Automated verification

From `app/`:

```sh
flutter test test/ui/habits/widgets/planner_timeline_test.dart test/data/services/planner_timeline_local_test.dart
flutter test integration_test/planner_timeline_device_test.dart -d <android-device-id>
```

The widget tests use the December 8–9, 2026 timetable fixture, exercise live rollover, and check the current interval's semantics at 320 × 568 dp with 2× text in all four locales. The Android test verifies both empty and populated states with local SQLite storage. To reproduce the screenshots on Android:

```sh
flutter drive --driver=test_driver/planner_screenshot_driver.dart --target=integration_test/planner_timeline_device_test.dart -d <android-device-id> --dart-define=VASL_PLANNER_SCREENSHOTS=true
```

The driver writes `56-planner-empty.png` and `56-planner-populated.png` in `app/build/planner-screenshots/` by default. Set `VASL_PLANNER_SCREENSHOT_DIR` to choose another directory.

## Test-first record

Before implementation, the three original widget tests failed because the Day planner action was missing (`+0 -3: Some tests failed`).

## Verification record

```text
Formatter: Formatted 235 files (0 changed).
Analyzer: No issues found!
Focused Flutter suite: +14: All tests passed!
Full Flutter suite: +508: All tests passed!
Android emulator drive: All tests passed.
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```

The Android run captured both screenshots. Local iOS compilation and device checks were not run on Windows.
