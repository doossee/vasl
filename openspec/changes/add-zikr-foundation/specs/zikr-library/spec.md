# zikr-library

## Purpose

The zikrs a person can pick: ready-made sequences and their own custom zikr, with religious texts that nobody has reviewed yet kept out of builds for acquaintances.

## ADDED Requirements

### Requirement: Ready-made zikrs
The app SHALL offer the sequence "After prayer" (سُبْحَانَ اللّٰهِ 33, الْحَمْدُ لِلّٰهِ 33, اللّٰهُ أَكْبَرُ 34), and the single zikrs لَا إِلٰهَ إِلَّا اللّٰهُ 100 and أَسْتَغْفِرُ اللّٰهَ 100. Every phrase MUST have Arabic text and a transliteration and meaning in uz, uz_Cyrl, ru and en.

#### Scenario: After prayer targets
- **WHEN** the person opens "After prayer"
- **THEN** its stages have targets 33, 33 and 34

### Requirement: Unreviewed texts stay hidden
A sequence containing a phrase that has not been reviewed MUST NOT be shown in a build for acquaintances. A test build made with `VASL_SHOW_DRAFTS=true` SHALL show all sequences.

#### Scenario: Build for acquaintances
- **WHEN** no phrase has been reviewed and the build is a normal one
- **THEN** the list contains no ready-made sequence

#### Scenario: Test build
- **WHEN** the build sets `VASL_SHOW_DRAFTS=true`
- **THEN** all 3 ready-made entries are listed

### Requirement: Custom zikr
The person SHALL be able to create a zikr with their own phrase and a target from 1 to 99999. An empty or whitespace-only phrase, or a target outside that range or not a number, MUST show an error next to the field and save nothing.

#### Scenario: Valid custom zikr
- **WHEN** the person saves the phrase "Субханаллахи ва бихамдихи" with target 100
- **THEN** it appears in the list and opens a count "of 100"

#### Scenario: Empty phrase
- **WHEN** the person saves an empty phrase or one made of spaces
- **THEN** "Enter a phrase" is shown next to the phrase and nothing is saved

#### Scenario: Target out of range
- **WHEN** the target is 0, 100000, "abc" or empty
- **THEN** "A number from 1 to 99999" is shown next to the target and nothing is saved

#### Scenario: Long and Arabic phrases
- **WHEN** the phrase is Arabic text or 200 characters long and the target is " 99999 "
- **THEN** the zikr is saved

### Requirement: Deleting a custom zikr
Deleting a custom zikr SHALL ask for confirmation first and MUST NOT change a round in progress or the history.

#### Scenario: Delete while counting
- **WHEN** the person confirms deleting a custom zikr that has a round in progress at 40
- **THEN** the zikr leaves the list, the round still shows 40 and the history keeps its touches

### Requirement: Open round first
The zikr list SHALL show the round in progress as its first row with its current number.

#### Scenario: Returning to the list
- **WHEN** a round of "After prayer" is open at 50 and the person opens the zikr list
- **THEN** the first row is "After prayer" with 50
