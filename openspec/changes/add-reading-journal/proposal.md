# Add an offline reading journal

## Why

Issue #77 supplies local book records and page progress to book creation (#67) and the reading progress screen (#68).

## What Changes

- Create books with a title, total pages and category.
- Record progress through page shortcuts and manual correction.
- Persist books and progress locally across restarts.

## Capabilities

### New Capabilities

- `reading-journal`: Local book records and page progress.

## Impact

The backend publishes a repository interface, provider, fake and shared tests before implementing storage in the existing app database. No new dependency or asset is needed.

The final-page and correction rules were approved in chat on 2026-12-09 and recorded on [#77](https://github.com/doossee/vasl/issues/77#issuecomment-7528642568).
