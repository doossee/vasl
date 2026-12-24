# Verify prayer pause and resume (#48)

With a confirmed prayer city, open **Prayer → Prayer journal** from the Prayer timetable.

| Flow | What to check |
|---|---|
| Pause | Tap **Pause tracking**. The day becomes exempt: all five rows read **Exempt**, the day message is **Prayer tracking is paused for this day.**, the banner reads **Paused since <date>**, the week row for today reads **Exempt**, and **Resume tracking** replaces **Pause tracking**. |
| Resume from today | Tap **Resume tracking** and choose **Resume from today**. The pause is removed, the prayer rows return to **Not recorded** and **Pause tracking** returns. |
| Resume from tomorrow | Tap **Resume tracking** and choose **Resume from tomorrow**. Today stays exempt with the resume action until the day ends; the next tracked day is tomorrow. The state survives restarting the app. |
| Cancel | Dismiss the resume dialog. The pause stays in place and nothing is saved. |
| Recovery | While saving, the controls are disabled and **Saving the pause.** is announced; duplicate taps save once. A failed pause shows **Could not save the pause.** with **Retry**, which saves again. |

Exemption boundaries follow the approved `add-prayer-journal` spec: the start and last exempt day are inclusive, the resume date is the first tracked day, and no reason or other personal data is stored.

## Automated verification

From `app/`:

```sh
flutter test test/ui/prayer/widgets/prayer_pause_test.dart
flutter test test/ui/prayer/widgets/prayer_journal_test.dart
flutter test
```

The widget tests cover all four locales, both themes and 320 × 568 dp at text scale 2.0.

## Test-first record

Before implementation, all six pause tests failed (`+0 -6: Some tests failed.`), because the journal had no pause or resume controls.

## Verification record

```text
Formatter: Formatted 253 files (0 changed)
Analyzer: No issues found!
Focused Flutter suite: +18: All tests passed!
Full Flutter suite: +578: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
