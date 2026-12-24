# Verify weekly consistency (#47)

With a confirmed prayer city, open **Prayer → Prayer journal** from the Prayer timetable and scroll below the five prayer rows.

| Flow | What to check |
|---|---|
| Seven days | **Seven-day overview** lists seven days ending on the selected day, oldest first. Each row shows the civil date, five prayer indicators and a count such as **3 of 5**. |
| Exempt days | A paused day shows **Exempt** and no indicators. |
| Future prayers | Today's prayers whose time has not come show a clock indicator. When all five are still to come, the row shows **Not yet due** instead of a count. |
| Screen reader | Each row is read as its date followed by the detail, for example "3 of 5 completed, 1 missed, 1 not recorded, 0 not yet due". The indicators are not read separately. |
| Refresh | Record Fajr today as **On time**; today's row changes to **1 of 5** without leaving the screen. |
| Recovery | If the overview fails to load, **Could not load the seven-day overview.** appears with **Retry**; the prayer rows stay usable. |

| Day streak | Above the days, **Day streak: N days** shows the journal contract's streak. A past day counts only when all five prayers are on time or late; a missed or unrecorded prayer on a past day resets it to zero; exempt days are skipped; today does not break it until the day ends. Change today's Fajr to **Missed** and the streak becomes **0 days**. |

The streak display was decided in [#47](https://github.com/doossee/vasl/issues/47); see [design profile](../design-profile.md).

## Automated verification

From `app/`:

```sh
flutter test test/ui/prayer/widgets/prayer_week_overview_test.dart
flutter test test/ui/prayer/widgets/prayer_journal_test.dart
flutter test
flutter drive --driver=test_driver/prayer_journal_screenshot_driver.dart --target=integration_test/prayer_week_device_test.dart -d <android-device-id> --dart-define=VASL_PRAYER_JOURNAL_SCREENSHOTS=true
```

The driver saves `47-prayer-week.png` under `app/build/prayer-journal-screenshots/` by default. The widget tests cover all four locales, both themes and 320 × 568 dp at text scale 2.0.

## Test-first record

Before implementation, all five overview tests failed (`+0 -5: Some tests failed.`), because the journal had no overview. The streak test failed before the streak line was added (`+2 -4`).

## Verification record

```text
Formatter: Formatted 253 files (0 changed)
Analyzer: No issues found!
Focused Flutter suite: +6: All tests passed!
Full Flutter suite: +572: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```

Physical Android device: not run. The phone (`82a5a18f15b1`) was attached when the tests started, then disappeared from `adb devices`, and the Flutter desktop targets have no Windows project. The device check and its `47-prayer-week.png` screenshot remain open. A widget-test render of the same screen (Ahem placeholder text, real icons) was checked for layout only and is not a device screenshot.
