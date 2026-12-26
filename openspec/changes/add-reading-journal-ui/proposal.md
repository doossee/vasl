# Add the reading journal first-use and book creation screens

## Why

The reading journal contract from #77 is merged on `master`, and issue #67 needs the first-use and book creation flows for people to start a local reading list.

## What Changes

- Add a Reading journal entry from Home and a first-use empty state with an Add book action.
- Add a book form with title, total pages and Islamic, general or fiction category, with localized validation messages.
- Save a valid book at page 0 and list it in the journal; cancel or a failed save stores nothing.

## Capabilities

### New Capabilities

- `reading-journal-ui`: First-use and book creation screens for the reading journal.

## Impact

Frontend issue #67 consumes the repository, provider and fake from #77. Progress controls and correction remain in #68. No new dependency or asset is needed.
