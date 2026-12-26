## 1. Recurring planner backend (#76)

- [x] 1.1 Specify exact recurrence, short-month, sunset, preview and history scenarios.
- [x] 1.2 Write and run failing contract tests before publishing the interface, provider and reusable fake for #58 and #61.
- [x] 1.3 Implement recurrence expansion and verify preview dates, counts and duration.
- [x] 1.4 Implement local persistence and edits. Verify history and occurrence identity after reopen, and test the migration against existing data.

## 2. Recurring habit controls and edit scope — #58

- [x] 2.1 Offer one-time, daily, weekdays and weekly-on-selected-weekday controls when adding an activity. With provider overrides, daily from Monday 2026-12-07 produces December 7–13, weekdays produces December 7–11, weekly produces December 7, and the one-off repository stays empty.
- [x] 2.2 Show recurring occurrences in the planner day and explain edit scope in a scrollable dialog. Editing only 2026-12-08 changes its duration from 20 to 30 minutes while December 7, 9 and 10 stay 20; editing this and future occurrences changes December 8 onward to 10:00 and 45 minutes while December 7 stays 09:00 and 20 minutes; cancelling leaves the series unchanged. Future edits load the effective segment's repeat rule so a weekly series changed to daily from December 14 keeps weekly when edited from December 7.
- [x] 2.3 Show retryable recurrence-day load errors, repeat-rule load errors and recurrence save errors with the form preserved. Derive the weekly label from the resolved activity date, keeping it generic when two dates are possible. Test controls and dialog strings and screen-reader states in uz, uz_Cyrl, ru and en across both themes at 320 x 568 dp with text scale 2.0.
- [x] 2.4 Verify recurrence creation, single-occurrence exceptions and edit scope on an Android device and capture screenshots.

## 3. Monthly, custom repeats and preview — #61

- [x] 3.1 Offer monthly and custom weekday controls alongside existing patterns. From Monday 2026-12-07, custom Tuesday and Thursday previews 2026-12-08 and saves occurrences on December 8 and 10; saving with no custom weekday shows an error and writes nothing. Monthly from 2026-12-31 previews 2026-12-31 and saves December 31 and January 31.
- [x] 3.2 Show a live schedule preview with next occurrence, current-month count and duration, including a zero-count month for the 31st across short months (on 2027-02-01, next 2027-03-31 and no occurrences this month). Show incomplete and preview-load failure states with Retry, preserving the form.
- [x] 3.3 Test weekday chip selection semantics, localized monthly/custom labels and preview strings in uz, uz_Cyrl, ru and en, both themes, at 320 x 568 dp with text scale 2.0.
- [x] 3.4 Verify monthly and custom previews on an Android device and capture screenshots.
