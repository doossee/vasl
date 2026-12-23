# Verify the prayer journal (#46)

With a confirmed prayer city, open **Prayer → Prayer journal** from the Prayer timetable.

| Flow | What to check |
|---|---|
| Record | On 2026-12-07 after Isha, all five obligatory prayers (Fajr, Dhuhr, Asr, Maghrib, Isha) show **Not recorded**. Sunrise is not listed. Tap a prayer and choose **On time**, **Late** or **Missed**; the row shows the chosen status as text. |
| Correct a past day | Use **Previous day** to open 2026-12-06. Mark Fajr **Missed**, then change it to **Late**. Reopen the app or return to the journal: 2026-12-06 Fajr is **Late** and 2026-12-07 remains **Not recorded**. |
| Navigation | **Next day** returns toward today and is disabled on today; no future day can be opened. Use **Today** from a past date to return to 2026-12-07. |
| State text | Before a prayer's time on today, its row shows **Not yet due** and cannot be edited. An exempt day shows **Prayer tracking is paused for this day.** and **Exempt** rows. A prayer missing from the timetable shows **Unavailable** and cannot be edited. |
| Recovery | A failed load shows **Could not load the prayer journal.** with **Retry**. While saving, rows are disabled and **Saving prayer status…** is announced. A failed save keeps the prior status and offers a retry action. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/prayer/widgets/prayer_journal_test.dart
flutter test integration_test/prayer_journal_device_test.dart -d <android-device-id>
flutter drive --driver=test_driver/prayer_journal_screenshot_driver.dart --target=integration_test/prayer_journal_device_test.dart -d <android-device-id> --dart-define=VASL_PRAYER_JOURNAL_SCREENSHOTS=true
```

The driver saves `46-prayer-journal.png`, `46-prayer-journal-status-dialog.png` and `46-prayer-journal-corrected.png` under `app/build/prayer-journal-screenshots/` by default. The widget tests also check all four locales, both themes and 320 × 568 dp at text scale 2.0.

## Test-first record

Before implementation, six widget tests failed because the Prayer timetable had no prayer-journal entry (`+0 -6: Some tests failed.`).

## Verification record

```text
Formatter: Formatted 249 files (4 changed) in 1.74 seconds.
Analyzer: No issues found!
Focused Flutter suite: +6: All tests passed!
Full Flutter suite: +566: All tests passed!
Android emulator integration: 00:08 +1: All tests passed!
Android emulator screenshot drive: All tests passed.
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```

The Android 16 emulator run captured the journal, status dialog and corrected past day screenshots. Physical phone install was blocked by its install restriction; iOS build and device checks were not run on the Windows host.
