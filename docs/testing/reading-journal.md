# Verify the reading journal start flow (#67)

Open the reading journal from the book icon in the Home app bar. With no saved books, the screen shows **Start a reading journal**, the explanation and **Add book**.

## Flows

| Flow | What to check |
|---|---|
| First use | An empty journal shows **Start a reading journal**, **Add a book to keep track of your reading.** and **Add book**. |
| Create | Add book opens title, total pages and category fields. Enter `Example`, `100`, select **General** (or **Islamic** / **Fiction**) and Save. The journal lists Example with its category and **Pages: 100**; the book starts at page 0. |
| Validation | Saving with a blank title shows **Enter a book title**. Total pages `0`, `-1` or non-numeric text shows **Enter a positive number of pages**. Nothing is stored. |
| Cancel | Cancel returns to the journal without saving the entered book. |
| Save failure | If the repository fails, the form stays open and shows **Could not save the book.** |
| Load failure | A failed load shows **Could not load the reading journal.** with **Retry**; retry reloads the list. |
| Accessibility and localization | Category choices expose button and selected semantics and a check mark. Labels, categories and messages are localized in `en`, `ru`, `uz` and `uz_Cyrl`, and both themes fit 320 x 568 dp at text scale 2.0. |

## Automated verification

From `app/`:

```sh
flutter test test/ui/reading/widgets/reading_journal_test.dart
flutter test
```

The focused widget suite has 16 cases covering the flows above, including every locale and theme at 320 x 568 dp with text scale 2.0, using `FakeReadingRepository` provider overrides.

## Screenshots

Android screenshots captured on the API 36 `flutter_api_36` emulator are stored on the `evidence/67-start-reading-journal` branch: empty first-use state, add-book form, validation message, filled form and populated journal list.

## Test-first record

Before implementation, all 16 new widget tests failed because Home had no Reading journal action (`+0 -16: Some tests failed.`). After implementation all 16 pass.

## Verification record

```text
Formatter: Formatted 285 files (0 changed) in 3.10 seconds.
Analyzer: No issues found! (ran in 10.8s)
Focused reading journal suite: +16: All tests passed!
Full Flutter suite: +695: All tests passed!
Strict OpenSpec: Totals: 22 passed, 0 failed (22 items)
```
