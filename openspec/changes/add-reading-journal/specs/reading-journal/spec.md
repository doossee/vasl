## ADDED Requirements

### Requirement: Create a local book

The reading journal SHALL store a title, category and positive total page count for each new book and initialize progress to zero. It MUST reject blank titles and non-positive totals without storing a record.

#### Scenario: Create a book with 100 pages

- **WHEN** a person adds a book titled `Example` with 100 pages in the general category
- **THEN** the journal contains the book at page 0 of 100 and 0% complete

#### Scenario: Reject invalid book details

- **WHEN** a person tries to add a book with a whitespace-only title or with a total of 0 or -1
- **THEN** the journal rejects the input and stores no new book

### Requirement: Update a book category

The reading journal SHALL allow a person to change a book category without altering progress.

#### Scenario: Change category at page 12

- **WHEN** a person changes a 100-page book from general to fiction at page 12
- **THEN** the category is fiction and the current page is still 12

### Requirement: Record and correct progress

The reading journal SHALL support advances of 1, 5 and 10 pages and cap them at the total. A book SHALL be complete at its total page count. Manual corrections SHALL accept pages from zero through the total and reject values outside that range.

#### Scenario: Use the reading shortcuts

- **WHEN** a person advances a 100-page book from page 0 by 1, then 5, then 10
- **THEN** the journal records pages 1, 6 and 16 in that order

#### Scenario: Advance past the final page

- **WHEN** a person advances a 100-page book from page 97 by 10
- **THEN** the book is at page 100, shows 100% progress and is complete
- **AND** advancing by 1 again leaves the book at page 100

#### Scenario: Correct a completed book

- **WHEN** a person corrects the current page of a completed 100-page book to 96
- **THEN** the book is at page 96, shows 96% progress and is in progress
- **AND** a later correction to 0 sets progress to 0%

#### Scenario: Reject an invalid correction

- **WHEN** a person tries to correct a 100-page book at page 96 to -1 or 101
- **THEN** the journal rejects the correction and the book remains at page 96

### Requirement: Restore the reading journal

The reading journal SHALL retain book details and progress when the app restarts.

#### Scenario: Reopen a book after correction

- **WHEN** a person restarts after changing `Example` to fiction and correcting its progress from page 100 to page 96
- **THEN** the same book is in the journal with 100 total pages, fiction category and page 96
