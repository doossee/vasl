# Design

## Repository contract

`app/lib/domain/models/reading_book.dart` defines `ReadingBookDraft`, `ReadingBook`, `ReadingCategory` (Islamic, general and fiction), and `ReadingIncrement` (1, 5 and 10). The book contains a stable integer ID, its draft and the current page. It derives the completion flag and the percentage from current and total pages.

`app/lib/data/repositories/reading_repository.dart` defines `ReadingRepository` with `listBooks()`, `create(draft)`, `setCategory(id, category)`, `advance(id, increment)` and `correctPage(id, page)`. Writes return the resulting book. The list returns books by ascending ID. A blank title or total less than one throws `ArgumentError`. An update to an unknown ID throws `StateError`. Books start at page zero. Manual corrections accept both endpoints, zero and the total. Shortcuts cap progress at the total, and another shortcut on a completed book leaves it complete.

`readingRepositoryProvider` in `app/lib/config/dependencies.dart` is overridden with `app/testing/fakes/fake_reading_repository.dart` in frontend tests. The shared suite in `app/test/data/repositories/reading_repository_contract.dart` runs against the fake and the Drift implementation.

## Persistence

`app/lib/data/repositories/reading_repository_drift.dart` stores one row per book in the existing AppDatabase. Store category names as stable keys. Category updates write only the category. Page updates validate or compute progress in a transaction so concurrent shortcuts cannot lose updates. Creation and progress need no network, clocks or platform service. The migration adds a table and preserves existing rows.
