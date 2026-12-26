# Reading progress UI design

## View model and list sync

`app/lib/ui/reading/view_models/book_progress_view_model.dart` exposes `bookProgressProvider` as an auto-disposed family `AsyncNotifier<ReadingBook>` keyed by book ID. It loads books through `readingRepositoryProvider` and finds the requested ID. `advance(increment)` and `correct(page)` call the repository and update both the book state and `readingJournalProvider`'s list through `replaceBook`, so returning to the journal shows the current page and completion.

`app/lib/ui/reading/widgets/reading_journal_screen.dart` makes each book row tappable (key `reading-book-<id>`) and opens `BookProgressScreen`; each row shows `Page N of M` until complete, then `Completed`.

## Progress screen

`app/lib/ui/reading/widgets/book_progress_screen.dart` shows loading, a retryable load error (`reading-progress-retry`) and the loaded book. It displays the title, a large percentage, `Page N of M`, a determinate progress line and **Completed** when the current page equals the total. The progress block announces `Page N of M, P% complete.` to screen readers.

Shortcut buttons `reading-advance-1`, `reading-advance-5` and `reading-advance-10` call `advance` with `ReadingIncrement.one/five/ten`; they are disabled while saving or when the book is complete. Manual correction uses field `reading-correct-page` and button `reading-correct-save`, validates an integer from 0 through the total with message `Enter a page from 0 to {total}.`, and accepts both endpoints so a completed book can return to 96% and then 0%. Repository failures keep the prior page and show a live-region `Could not save your progress.`; saving clears the correction field after success.

All strings come from `AppLocalizations` in `en`, `ru`, `uz` and `uz_Cyrl`; the screen uses existing Vasl theme tokens and `VaslBackdropStyle.horizon`. Tests in `app/test/ui/reading/widgets/reading_progress_test.dart` use `FakeReadingRepository` overrides.

## Verification

`docs/testing/reading-progress.md` records flows, checks and screenshots. No database or dependency change is needed.
