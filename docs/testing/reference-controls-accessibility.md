# Verify reference control accessibility (#72)

## Flows

| Check | What to verify |
|---|---|
| Labels | Calendar (`open-habits`, planner entry, month arrows), prayer alert (`fajr-alarm`), prayer journal previous/next day, pause tracking and fasting ledger actions expose localized semantics labels in `en`, `ru`, `uz` and `uz_Cyrl`; icon-only actions are announced as buttons. |
| Focus order | In the Prayer tab, Tab from the Fajr alarm action moves to Prayer reminders, then Prayer journal. |
| Date navigation | Prayer journal opens on Monday, 7 December 2026; previous day shows Sunday, 6 December 2026 and next day returns to 7 December. |
| Focus return | Dismissing the planner Maghrib quick-add sheet returns focus to the Maghrib quick-add button. Selecting Missed for Fajr in the journal returns focus to the Fajr row. |
| Layout | Home and Prayer render without overflow in both themes at 320 x 568 dp with text scale 2.0 in all four locales. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/accessibility/reference_controls_test.dart
flutter test test/ui/shell/navigation_journeys_test.dart
flutter test
```

The reference controls suite has 15 cases covering localized labels, explicit button focus nodes, tab order, date navigation, focus return after the quick-add sheet and mark dialog, and all locales/themes at large text.

## Test-first record

The reference controls tests failed before the fixes because icon-only actions did not expose localized semantic labels, the Prayer actions lacked explicit focus nodes for tab order, and the journal row/quick-add sheet did not restore focus after dismissing their dialog/sheet. After the changes all 15 pass.

## Verification record

```text
Formatter: Formatted 291 files (0 changed) in 2.71 seconds.
Analyzer: No issues found! (ran in 5.0s)
Focused reference controls suite: +15: All tests passed!
Full Flutter suite: +744: All tests passed!
Strict OpenSpec: Totals: 25 passed, 0 failed (25 items)
```
