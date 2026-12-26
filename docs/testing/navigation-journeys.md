# Verify navigation journeys (#69)

The five-tab shell keeps Home, Zikr, Prayer, Qibla and Settings available while the new journeys cross between them.

## Flows

| Journey | What to check |
|---|---|
| Home → next prayer | With Tashkent confirmed and Isha at 13:12 UTC on 2026-12-07, Home at 12:00 UTC shows **Next prayer**, **Isha** and **18:12**. Tapping the card selects the Prayer tab; Zikr stays one tap away. |
| Home states | While loading, the card shows **Loading prayer times…**. Without a city it shows **Choose a city to see prayer times.** and opens Prayer. A failed load shows **Could not load the prayer timetable.** with Retry, which reloads and shows the next prayer. |
| Tracker → correction | Prayer tab → Prayer journal → previous day → Fajr → Missed saves yesterday's Fajr as missed and updates the row. |
| Planner → activity | Home → habits calendar → planner timeline → activity row opens **Activity details**. |
| Accessibility and localization | The next-prayer card is announced as a button with the next prayer label; all four locales and both themes fit 320 x 568 dp at text scale 2.0. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/shell/navigation_journeys_test.dart
flutter test test/ui/home/widgets/home_screen_test.dart
flutter test test/ui/shell/vasl_shell_test.dart
flutter test
```

The navigation journey suite has 17 cases covering Home current/loading/empty/error-retry states (including a cached city lookup failure), Prayer-tab navigation, resuming today after browsing another date, Zikr access, tracker correction, planner activity details, semantics and all locales/themes at large text.

## Screenshots

Android screenshots from the API 36 emulator are stored on the `evidence/69-navigation-journeys` branch.

## Test-first record

The navigation journey suite was added with the shell tab controller and Home card; before the implementation the Home card key was absent and the journey tests failed.

## Verification record

```text
Formatter: Formatted 290 files (0 changed) in 3.23 seconds.
Analyzer: No issues found! (ran in 8.7s)
Focused navigation, home and shell suites: +37: All tests passed!
Full Flutter suite: +729: All tests passed!
Strict OpenSpec: Totals: 24 passed, 0 failed (24 items)
```
