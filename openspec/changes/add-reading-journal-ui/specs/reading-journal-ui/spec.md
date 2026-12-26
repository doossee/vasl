## ADDED Requirements

### Requirement: Open the reading journal and show its first-use state

The app SHALL provide a Reading journal entry from Home. With no saved books, opening it SHALL show a first-use explanation and an Add book action.

#### Scenario: Empty reading journal

- **WHEN** a person opens the Reading journal from Home with no saved books
- **THEN** the screen shows "Start a reading journal" and "Add a book to keep track of your reading."
- **AND** it offers an Add book action

### Requirement: Create a book with validation

The book form SHALL accept a title, a positive whole number of total pages and one of the Islamic, general or fiction categories. It SHALL reject a blank title and non-positive or non-numeric page counts with localized messages and store nothing.

#### Scenario: Add a valid book

- **WHEN** a person enters the title `Example`, total pages `100`, selects `General` and saves
- **THEN** the journal lists Example with General and Pages: 100
- **AND** the saved book starts at page 0 of 100

#### Scenario: Reject a blank title and invalid page counts

- **WHEN** a person saves with a blank title
- **THEN** the form shows "Enter a book title" and stores nothing
- **AND** entering the title `Example` with total pages `0` or `-1` shows "Enter a positive number of pages" and stores nothing

#### Scenario: Cancel book creation

- **WHEN** a person opens Add book and cancels without saving
- **THEN** the journal remains empty and no book is stored

#### Scenario: Keep the form on save failure

- **WHEN** the repository fails while saving a valid book
- **THEN** the form stays open and shows "Could not save the book."

### Requirement: Load, retry, localize and expose the journal accessibly

The journal SHALL show loading and a retryable error if books cannot be loaded, SHALL localize its labels and categories in `en`, `ru`, `uz` and `uz_Cyrl`, and SHALL expose category selection and actions to assistive technology.

#### Scenario: Retry a failed load

- **WHEN** loading books fails
- **THEN** the screen shows "Could not load the reading journal." with Retry
- **AND** Retry loads the journal again

#### Scenario: Render in every language and theme

- **WHEN** the journal and form render in `ru`, `uz`, `uz_Cyrl` and `en`, both themes at 320 x 568 dp with text scale 2.0
- **THEN** labels and categories are localized and no layout overflow occurs
