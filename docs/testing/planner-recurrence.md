# Verify recurring planner habits (#58)

With a confirmed prayer city, open **Home → Habits → Day planner**.

| Flow | What to check |
|---|---|
| Create a pattern | Choose **Add activity**. Under **Repeat**, keep **Does not repeat** for a one-off, or select **Daily**, **Weekdays (Mon–Fri)** or **Weekly on {weekday}**. Saving creates the recurring series instead of a one-off activity. |
| Weekly anchor | **Weekly on {weekday}** repeats on the weekday of the activity's anchor date. Daily from Monday 2026-12-07 expands to December 7–13, weekdays to December 7–11, and weekly to December 7. |
| Timeline occurrence | A recurring occurrence appears under its prayer interval with its local time, duration and life area, just like a one-off activity. A recurrence loading failure shows the planner error with **Retry**. |
| Edit scope | Tapping a recurring occurrence opens **Edit recurring activity** and explains that earlier occurrences stay as they were. Choose **This occurrence only** to change one exception, or **This and future occurrences** to change the effective date onward. The editor loads the effective segment's full repeat rule for future edits, including custom weekdays. |
| Earlier history | Editing only 2026-12-08 keeps December 7, 9 and 10 unchanged. Editing from 2026-12-08 keeps December 7 at its old time and duration while December 8 onward uses the new values. Cancelling the scope dialog changes nothing. |
| Weekly label | On a browsed planner day, the weekly label uses the resolved activity date; when two civil dates are possible it stays **Weekly** until the date is chosen. |
| Failure | A failed recurring save shows **Could not save the activity. Try again.**, keeps the form open and allows retry. A repeat-rule load failure shows **Could not load the repeat rule.** with **Retry** in the editor. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/habits/widgets/planner_recurrence_test.dart test/ui/habits/widgets/planner_timeline_test.dart
flutter test
flutter drive --driver=test_driver/planner_screenshot_driver.dart --target=integration_test/planner_recurrence_device_test.dart -d <device> --dart-define=VASL_PLANNER_SCREENSHOTS=true
```

The driver writes `58-recurring-occurrence.png`, `58-edit-scope.png` and `58-recurring-editor.png` under `app/build/planner-screenshots/` by default.

## Test-first record

Before implementation, all 15 initial recurrence widget tests failed because the editor had no repeat controls and the timeline did not show recurring occurrences. After implementation all 20 pass, including effective-segment repeat loading, custom-rule preservation, retryable repeat-rule loading, resolved weekly labels, recurrence-day load failure, localization and 320 x 568 dp at text scale 2.0.

## Verification record

```text
Formatter: Formatted 268 files (0 changed)
Analyzer: No issues found!
Focused recurrence suite: +20: All tests passed!
Full Flutter suite: +645: All tests passed!
Android emulator integration test: +2: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
