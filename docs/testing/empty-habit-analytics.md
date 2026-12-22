# Verify empty Habits and Analysis

Open **Home → Habits** with no scheduled habits. Check that the empty message and reading example are separate from the personal summary. With TalkBack or another screen reader, navigate to the example and confirm it is announced as an example before **Add activity**. Open the form and choose **Cancel**. Habits should stay empty.

Open **Analysis** from Habits. With no completed activity in the displayed periods, check that the example explains 14 minutes of reflection while **Total duration** shows zero. Open **Add activity**, enter **Reflection**, **09:00**, **14** minutes and **Spiritual**, and save. Analysis should reappear with an **Activity added** announcement. The new activity is scheduled and the personal duration remains zero until a completed activity falls within the selected period.

The widget tests use provider overrides to cover the two routes, form validation, save failure and retry, a real comparison with an empty current period, and all four locales at 320 × 568 dp with 2× text. The Android test fixes the date to December 5, 2026, and verifies the saved record directly in an isolated SQLite database.

Run from `app/`.

```sh
flutter test test/ui/habits/widgets/habit_analysis_test.dart test/ui/habits/widgets/habit_calendar_test.dart
flutter test integration_test/habit_analysis_device_test.dart -d <android-device-id>
```

## Test-first record

The five new widget cases failed on the missing examples before implementation. The run ended with `00:19 +14 -5: Some tests failed.`

## Verification record

```text
Formatter: Formatted 230 files (0 changed).
Analyzer: No issues found!
Focused widget tests: 01:00 +30: All tests passed!
Full Flutter suite: 07:40 +500: All tests passed!
Android drive: All tests passed.
Firmware host tests: ALL PASSED
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```

The Android 16 emulator run captured the Habits example, the Analysis example, and the populated entry form. Local iOS compilation requires a macOS host.
