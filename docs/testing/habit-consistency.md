# Verify habit consistency

From `app/`, run the app-shell widget tests and the Android integration test.

```sh
flutter test test/ui/habits/widgets/habit_calendar_test.dart
flutter test integration_test/habit_calendar_device_test.dart -d <android-device-id>
```

The Android test uses an isolated SQLite database and December 4, 2026 as the last closed day. The summary period runs from September 6 through December 4, 2026.

| Step | Expected result in Habits |
| --- | --- |
| Open Habits from Home with only Reading stored. Its first scheduled day is December 5. | Longest streak is 0 days, active habits is 0, and completion says “No scheduled days”. |
| Return to Home. Seed Reflection with completed occurrences on December 1 and 3, then reopen Habits. | Longest streak is 2 days, completion is 100%, and active habits is 1. The calendar still shows the last 60 closed days. |
| Return to Home. Clear the December 3 completion and reopen Habits. | Longest streak is 1 day, completion is 50%, and active habits is still 1. December 3 is missed. |

The widget tests also exercise the weighted percentage with two active habits, 0% when a scheduled day is missed, retry, screen-reader labels, and all four locales at 320 × 568 dp with 2× text.

## Test-first record

Before the summary was implemented, the existing calendar test passed and nine summary tests failed because the summary was absent. Flutter ended with `00:20 +1 -9: Some tests failed.`.

## Verification record

The Android 16 emulator passed the three states above using the SQLite analytics service. Screenshots show the populated summary, the correction, and the empty schedule. The Windows runner could not build iOS.

```text
dart format .: Formatted 222 files (0 changed).
flutter analyze: No issues found! (ran in 18.7s)
Habits widget tests: 00:17 +10: All tests passed!
flutter test: 03:05 +480: All tests passed!
Android drive: All tests passed.
OpenSpec: Totals: 17 passed, 0 failed (17 items)
```
