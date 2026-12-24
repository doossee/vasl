# Verify per-prayer trends and review badges (#50)

With a confirmed prayer city, open **Prayer → Prayer journal** and scroll below the seven-day overview.

| Flow | What to check |
|---|---|
| Trends | **Prayer trends** lists Fajr, Dhuhr, Asr, Maghrib and Isha, each with completed days out of tracked days (for example **3 of 5**). Screen readers read the prayer name and the count. |
| Exempt days | **Exempt days are not counted.** A paused day is left out of both the completed and the tracked counts. With a 2026-12-03 to 2026-12-07 week where 2026-12-04 and 2026-12-05 are exempt, each prayer has 5 tracked days. |
| Unrecorded days | A past day without a mark is tracked but not completed, so it lowers the ratio. Today's future prayers are not counted. |
| Correction | Change a mark (for example today's Fajr from **Missed** to **Late**); the corrected prayer's trend recomputes immediately. |
| Empty | When every day in the week is exempt, each prayer reads **No tracked days**. |
| Fasting balance | **Fasting balance** shows the outstanding missed fasts ("No fasts to make up", "1 fast to make up", …). After recording a make-up in the fasting ledger and returning, the balance updates. |

## Badge options for the founder

Streak badges are not implemented. The options and trade-offs are recorded under prayer-streak badges in the [design profile](../design-profile.md) open issues for the founder to choose wording and thresholds before any reward UI is built.

## Automated verification

From `app/`:

```sh
flutter test test/ui/prayer/widgets/prayer_trends_test.dart
flutter test
```

The widget tests cover all four locales, both themes and 320 × 568 dp at text scale 2.0.

## Test-first record

Before implementation, all five trends tests failed because the overview had no trends or fasting balance sections.

## Verification record

```text
Formatter: Formatted 258 files (0 changed)
Analyzer: No issues found!
Focused Flutter suite: +5: All tests passed!
Full Flutter suite: +590: All tests passed!
Strict OpenSpec: Totals: 20 passed, 0 failed (20 items)
```
