# Verify life-area analysis

From `app/`, run the widget and Android integration tests.

```sh
flutter test test/ui/habits/widgets/habit_analysis_test.dart
flutter test integration_test/habit_analysis_device_test.dart -d <android-device-id>
```

The Android test uses an isolated SQLite database. Open **Habits** from Home, then tap the Analysis icon in the app bar. The fixture always labels the period November 28 through December 4, 2026.

| Fixture | Expected result |
| --- | --- |
| No completed activity | An empty message and five values of 0 minutes. |
| Only Reflection with 14 completed minutes | Spiritual shows 14 minutes. The other four areas show 0. |
| Also complete Walk, Visit, Budget, and Reading | Physical shows 30 minutes, social 20, financial 10, educational 25, and spiritual 14. |

The widget tests use the published provider fake. They cover loading, retry, reopening after a correction, the confirmed-city date boundary, time below one minute, grouping existing category keys, and a separate Other time value. The rows announce each label and value once. All four locales are exercised at 320 × 568 dp with 2× text across both themes.

## Test-first record

Before the Analysis entry and screen were implemented, the ten widget tests failed at the missing action or its tooltip. The last line was `00:11 +0 -10: Some tests failed.`

## Verification record

The Android 16 emulator passed the three states using the SQLite analytics service. Screenshots were captured for the empty and populated states. An iOS build was unavailable on the Windows host.

```text
dart format .: Formatted 226 files (0 changed).
flutter analyze: No issues found! (ran in 28.4s)
Habits widget tests: 00:15 +20: All tests passed!
flutter test: 03:39 +490: All tests passed!
Android drive: All tests passed.
firmware host tests: ALL PASSED
OpenSpec: Totals: 18 passed, 0 failed (18 items)
```
