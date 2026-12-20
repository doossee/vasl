# Verify activity period comparison

From `app/`, run the widget test and the Android integration test.

```sh
flutter test test/ui/habits/widgets/habit_analysis_test.dart
flutter test integration_test/habit_analysis_device_test.dart -d <android-device-id>
```

The Android test fixes the clock to December 5, 2026 and uses an isolated SQLite database. To inspect the screen in the app, open **Home → Habits → Analysis**. The dates below are for the test fixture.

| Action | Expected result |
| --- | --- |
| Open Analysis with no completed activities | The seven-day view shows November 28 through December 4, an empty message and five zero values. |
| Add a completed 14-minute spiritual activity on December 4 and reopen Analysis | The current week shows one completion, 14 minutes and a two-minute daily average. The chart shows only the current series and the screen explains that there are no previous records. |
| Also add the four current-week activities and the two completed activities on November 26 from the test fixture | The current summary shows 99 minutes. November 21 through November 27 shows 67 minutes. The chart distinguishes the current circles and previous squares on the same scale. Physical changes by −30 minutes and spiritual changes by +7 minutes. |
| Choose 30 days, then 90 days | Both ranges end on December 4 and start on November 5 and September 6 respectively. Both show 166 minutes. The 90-day daily average is 1.84 minutes. |

The widget tests also exercise a previous period with records and zero completions, a failed request and retry for the selected period, a late response after switching periods, numeric alternatives to the chart, and all four locales at 320 × 568 dp with 2× text across both themes.

## Test-first record

The first widget run failed on the missing selector and summaries in the four comparison scenarios. The remaining nine Analysis tests passed. The last line was `00:12 +9 -4: Some tests failed.`

## Verification record

The Android 16 emulator captured the first week, the current and previous summaries and chart, and the signed changes by life area. An iOS build requires a macOS host and was unavailable for this run.

```text
Formatter: Formatted 226 files (0 changed).
flutter analyze: No issues found! (ran in 73.8s)
flutter test: 03:58 +494: All tests passed!
Android drive: All tests passed.
firmware host tests: ALL PASSED
OpenSpec: Totals: 19 passed, 0 failed (19 items)
```
