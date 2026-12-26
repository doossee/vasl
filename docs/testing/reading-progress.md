# Verify reading progress (#68)

Open the reading journal from Home, then tap a book row to open its progress screen.

## Flows

| Flow | What to check |
|---|---|
| Progress summary | A new 100-page book shows its title, category, `0%`, `Page 0 of 100`, a progress bar and `+1`, `+5`, `+10` shortcuts. Screen readers announce `Page 0 of 100, 0% complete.` |
| Shortcuts | Tapping +1, +5 and +10 advances from page 0 to 1, 6 and 16 (1%, 6%, 16%). The journal list shows the latest page when you go back. |
| Completion | Correct to page 97, then tap +10: the screen shows `100%`, `Page 100 of 100` and `Completed`; shortcuts are disabled. |
| Correction | Correct a completed book to 96 (96%, in progress) then 0 (0%). Entering `-1`, `101`, blank or non-numeric text shows `Enter a page from 0 to 100` without changing the page. |
| Reopening | Advance to page 10, go back and reopen the book: it still shows 10% and `Page 10 of 100`. |
| Errors | A failed save shows `Could not save your progress.` and keeps the previous page. A failed load shows `Could not load the book.` with Retry, which reloads the book. |
| Accessibility and localization | Buttons and the progress summary expose semantics labels; labels are localized in `en`, `ru`, `uz` and `uz_Cyrl`, and both themes fit 320 x 568 dp at text scale 2.0. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/reading/widgets/reading_progress_test.dart
flutter test test/ui/reading/widgets/reading_journal_test.dart
flutter test
```

The focused reading suites have 33 cases (16 progress and 17 journal); progress tests use `FakeReadingRepository` overrides for shortcuts, bounds, failures, reopening, semantics and every locale/theme at 320 x 568 dp with text scale 2.0.

## Screenshots

Android screenshots from the API 36 `flutter_api_36` emulator are stored on the `evidence/68-record-reading-progress` branch: progress at page 0, progress after +1/+5/+10 at page 16, the completed book and the correction validation message.

## Test-first record

Before implementation, all 16 new progress widget tests failed because the book rows did not open a progress screen (`+0 -16: Some tests failed.`). After implementation all 16 progress tests and all 17 journal tests pass.

## Verification record

```text
Formatter: Formatted 288 files (0 changed) in 3.21 seconds.
Analyzer: No issues found! (ran in 11.8s)
Focused reading suites: +33: All tests passed!
Full Flutter suite: +712: All tests passed!
Strict OpenSpec: Totals: 23 passed, 0 failed (23 items)
```
