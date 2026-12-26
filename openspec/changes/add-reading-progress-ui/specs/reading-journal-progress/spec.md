## ADDED Requirements

### Requirement: Show reading progress for a book

Opening a book SHALL show its title, current page, total pages and percentage. A new book SHALL start at page 0 of its total and 0%.

#### Scenario: Open a 100-page book at page zero

- **WHEN** a person opens the Example book with 100 total pages from the journal
- **THEN** the screen shows Example, 0%, Page 0 of 100 and +1, +5 and +10 shortcuts

### Requirement: Advance progress with shortcuts

The book screen SHALL advance progress by 1, 5 and 10 pages through the shortcuts and cap at the total page count. Reaching the total SHALL show the completed state and disable the shortcuts.

#### Scenario: Use the reading shortcuts

- **WHEN** a person advances a 100-page book from page 0 by 1, then 5, then 10
- **THEN** the screen shows 1%, 6% and 16% with pages 1, 6 and 16

#### Scenario: Advance past the last page

- **GIVEN** the Example book is corrected to page 97
- **WHEN** the person taps +10
- **THEN** the screen shows 100%, Page 100 of 100 and Completed
- **AND** the +1 shortcut is disabled

### Requirement: Correct the current page with validation

Manual correction SHALL accept whole pages from 0 through the total and reject values outside that range or non-numeric input without changing the saved page.

#### Scenario: Correct a completed book

- **WHEN** the Example book is completed at page 100 and corrected to 96, then 0
- **THEN** the screen shows 96% and Page 96 of 100 without Completed, then 0% and Page 0 of 100

#### Scenario: Reject an invalid correction

- **WHEN** the person enters -1, 101, blank or non-numeric text and saves
- **THEN** the screen shows "Enter a page from 0 to 100"
- **AND** the book stays at page 100

### Requirement: Persist progress and show load and save failures

Progress changes SHALL persist through the reading repository and appear when the book is reopened. A failed load SHALL offer Retry; a failed save SHALL keep the prior page and show an error.

#### Scenario: Reopen after advancing

- **WHEN** a person advances to page 10, returns to the journal and reopens the book
- **THEN** the book still shows 10% and Page 10 of 100
- **AND** the journal row shows Page 10 of 100

#### Scenario: Save and load failures

- **WHEN** advancing or correcting fails
- **THEN** the screen shows "Could not save your progress." and keeps the previous page
- **AND** when loading the book fails, the screen shows "Could not load the book." with Retry, and Retry reloads the book

### Requirement: Localize and expose the progress screen accessibly

The progress screen SHALL announce page, total and percentage to screen readers, localize in `en`, `ru`, `uz` and `uz_Cyrl`, and fit both themes at 320 x 568 dp with text scale 2.0.

#### Scenario: Render in every language and theme

- **WHEN** the progress screen renders in each language and theme at 320 x 568 dp with text scale 2.0
- **THEN** labels are localized, the progress semantics announce the page and percentage, and no layout overflow occurs
