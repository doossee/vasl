# Add reading progress, correction and completion screens

## Why

The reading repository from #77 and the journal start flow from #67 are in place. Issue #68 needs the book progress screen so people can record reading progress and correct it.

## What Changes

- Open a book from the reading journal list.
- Show current page, total pages, percentage and completed state.
- Add +1, +5 and +10 shortcuts and manual correction with validation and boundary checks.
- Keep the journal list in sync and show retryable load and save errors.

## Capabilities

### New Capabilities

- `reading-journal-progress`: Reading progress, correction and completion screen.

## Impact

Frontend issue #68 consumes `ReadingRepository.advance`, `correctPage` and `listBooks` with `FakeReadingRepository` overrides. No new dependency or asset is needed.
