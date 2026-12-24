# Verify missed fasts and make-up (#49)

With a confirmed prayer city, open **Prayer → Prayer journal** and tap **Fasting ledger** at the bottom, below the seven-day overview.

| Flow | What to check |
|---|---|
| Empty | Shows **No fasts to make up**, **No missed fasts recorded.** and **Add missed fast**. |
| Add | Tap **Add missed fast**. The missed date defaults to yesterday and can be changed with the date picker (no future dates). **Reason (optional)** may be left empty. **Save** adds the entry with its date, reason when present, **Not made up yet** and **Record make-up**, and the balance counts it. |
| Make-up | Tap **Record make-up** on an outstanding entry. The make-up date defaults to today and cannot be before the missed date. **Save** marks the entry **Made up on <date>**, replaces the button with **Undo make-up**, and lowers the outstanding balance. |
| Undo | Tap **Undo make-up**. The entry returns to **Not made up yet** with **Record make-up**, and the outstanding balance rises by exactly one. The entry stays outstanding after reopening the app. |
| Recovery | While saving, the add and entry buttons are disabled and **Saving the fasting record.** is shown; duplicate taps save once. A failed save shows **Could not save the fasting record.** with **Retry**, which saves once. A failed load shows **Could not load the fasting ledger.** with **Retry**. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/prayer/widgets/prayer_fasting_test.dart
flutter test
```

The widget tests cover all four locales, both themes and 320 × 568 dp at text scale 2.0.

## Test-first record

Before implementation, the fasting tests failed because the journal had no fasting ledger entry. The entry lives in the Prayer journal so the existing Prayer timetable layout stays unchanged.

## Verification record

```text
Formatter: Formatted 255 files (0 changed)
Analyzer: No issues found!
Focused Flutter suite: +7: All tests passed!
Full Flutter suite: +585: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
