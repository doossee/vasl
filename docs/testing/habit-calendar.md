# Verify the habit calendar

From `app/`, run the app-shell widget tests and the Android device test.

```sh
flutter test test/ui/habits/widgets/habit_calendar_test.dart
flutter test integration_test/habit_calendar_device_test.dart -d <android-device-id>
```

The Android test seeds an isolated database through the planner repository. It uses December 4, 2026 as the last closed day.

1. Open Habits from the calendar icon on Home. Check the Reflection row, the legend and the latest 60 closed days, October 6 to December 4, 2026. Scroll the row toward the older dates to reach October 6.
2. Check the separate 90-day streak period, September 6 to December 4, 2026.
3. Read December 1 through 4. The states are completed, unscheduled, completed and unscheduled. Listen to the corresponding day announcements with TalkBack when available.
4. Return to Home, clear the December 3 occurrence in the test fixture and reopen Habits. December 3 is missed and December 1 is still completed.

The widget tests also exercise loading, retry, empty results, confirmed-city dates, and the four supported locales at 320 × 568 dp with 2× text.

## Test-first record

Before implementation, the eight app-shell tests failed because Home had no Habits entry. Flutter ended the run with `00:05 +0 -8: Some tests failed.`.

## Verification record

The Android 16 emulator passed using the local SQLite analytics service. It showed the 60-day grid and the September 6 to December 4 streak period. Clearing December 3 changed its visible mark and accessibility label to missed. December 1 remained completed. Screenshots were captured before and after the correction.

```text
Android drive: All tests passed.
Flutter test: 04:50 +478: All tests passed!
Flutter analyze: No issues found!
OpenSpec: Totals: 16 passed, 0 failed (16 items)
```
