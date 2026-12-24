# Verify per-prayer reminder timing (#55)

Open **Prayer → Prayer reminders** from the Prayer timetable. Each obligatory prayer shows its sound (mode) and a timing control such as **Timing: 10 minutes before** or **Timing: On time**. Sunrise is not listed.

| Flow | What to check |
|---|---|
| Timing choices | Tap the timing control on a prayer. The dialog offers **On time**, **5 minutes before**, **10 minutes before**, **15 minutes before** and **30 minutes before**, with the current choice checked. Choosing one saves it and the row updates. |
| Sound preserved | Change the timing, then reopen the screen: the selected sound (Off, Vibration, Short adhan or Full adhan) is unchanged. Change the sound: the selected timing is unchanged. |
| Other prayers | Changing one prayer's timing leaves the other four prayers unchanged. |
| Direction | A lead time is subtracted from the prayer instant: 10 minutes before Fajr at 00:30 UTC triggers at 00:20 UTC. |
| Pending and failure | While saving, the mode and timing controls are disabled, a second edit cannot open, and **Saving reminder…** is shown. A failed timing save keeps showing the stored timing, shows **Could not save the reminder.** and offers **Retry**, which saves the chosen timing again. |
| Audio | Approved adhan audio is not part of this change. Adhan modes keep the system sound defined by #52 until #53 delivers approved audio, as the design records. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/prayer/widgets/prayer_reminder_timing_test.dart
flutter test test/ui/prayer/widgets/prayer_timetable_test.dart test/ui/prayer/widgets/prayer_reminder_reopen_test.dart
flutter test
```

The widget tests cover all four locales, both themes and 320 × 568 dp at text scale 2.0.

## Test-first record

Before implementation, five of the six timing tests failed because the reminders screen had no timing control; the trigger-direction test for the existing contract model passed. After implementation all six pass.

## Verification record

```text
Formatter: Formatted 259 files (0 changed)
Analyzer: No issues found!
Focused Flutter suite: +6: All tests passed!
Full Flutter suite: +596: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
