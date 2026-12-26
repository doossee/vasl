# Verify monthly and custom repeat previews (#61)

Open the activity editor while adding an activity or editing a recurring occurrence with **This and future occurrences**.

| Flow | What to check |
|---|---|
| Monthly | Under **Repeat**, choose **Monthly**. The preview shows the next occurrence date, the occurrence count for the current civil month, and the duration of each occurrence. A schedule anchored on the 31st skips short months: on 2027-02-01 the preview shows next occurrence **Wednesday, March 31, 2027**, **No occurrences this month**, and the activity duration. |
| Custom weekdays | Choose **Custom weekdays** and select one or more weekdays with the weekday chips. Saving with no weekday shows **Choose at least one weekday.** and writes nothing. Selecting Tuesday and Thursday from Monday 2026-12-07 previews **Tuesday, December 8, 2026**, 8 occurrences in December, and the duration. |
| Preview states | Incomplete fields show **Complete the activity to see its preview.**; an ambiguous date shows **Choose the activity date when saving to see the preview.**; a preview load failure shows **Could not load the preview.** with **Retry**. |
| Accessibility and localization | Weekday chips expose selected semantics; monthly/custom labels, preview text and errors are localized in `uz`, `uz_Cyrl`, `ru` and `en`, both themes, and fit 320 x 568 dp at text scale 2.0. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/habits/widgets/planner_recurrence_test.dart
flutter test
flutter drive --driver=test_driver/planner_screenshot_driver.dart --target=integration_test/planner_monthly_preview_device_test.dart -d <device> --dart-define=VASL_PLANNER_SCREENSHOTS=true
```

The driver writes `61-monthly-preview.png` and `61-custom-preview.png` under `app/build/planner-screenshots/` by default.

## Test-first record

Before implementation, all 4 new monthly/custom preview widget tests failed because the editor had no monthly/custom controls or preview section; the Russian plural regression test also failed before the fix. After implementation all 33 recurrence widget tests pass, including the 8 localized small-screen tests and the Russian 21/31 plural check.

## Verification record

```text
Formatter: Formatted 270 files (0 changed)
Analyzer: No issues found!
Focused recurrence suite: +33: All tests passed!
Full Flutter suite: +658: All tests passed!
Android emulator integration test: +2: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
