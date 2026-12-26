# Reading journal UI design

## Entry and screens

`app/lib/ui/home/widgets/home_screen.dart` adds an app-bar action with key `open-reading` that pushes the reading journal.

`app/lib/ui/reading/view_models/reading_journal_view_model.dart` exposes `readingJournalProvider` as an `AsyncNotifier<List<ReadingBook>>` backed by `readingRepositoryProvider`. It loads `listBooks()` and reloads after `addBook(draft)` creates a book through the repository. Load failures surface as an error state; save failures propagate to the form.

`app/lib/ui/reading/widgets/reading_journal_screen.dart` shows loading, a retryable load error, the first-use empty state with **Start a reading journal**, explanatory text and **Add book**, or the list of saved books with title, localized category and total pages. The Add book button opens the form and has key `reading-add-book`.

`app/lib/ui/reading/widgets/add_book_screen.dart` contains the book form: title field `book-title`, total pages field `book-pages`, category choices `book-category-islamic`, `book-category-general` and `book-category-fiction`, Save `book-save` and Cancel `book-cancel`. General is selected by default; selecting a category also updates selected semantics and a check mark. The form validates a non-blank title and a positive whole number of pages before calling the view model. Cancel pops without saving. A repository failure keeps the form and shows a live-region error; a successful save pops to the journal list.

All visible strings come from `AppLocalizations` with entries in `en`, `ru`, `uz` and `uz_Cyrl`. Widgets use `VaslColors`, `vasl_tokens.dart` and theme text styles. Tests in `app/test/ui/reading/widgets/reading_journal_test.dart` use `FakeReadingRepository` overrides and the shell.

## Verification

`docs/testing/reading-journal.md` records the flows, test-first notes, checks and screenshots. No database, platform plugin or new package is added.
