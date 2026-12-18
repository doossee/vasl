## ADDED Requirements

### Requirement: View a habit calendar

The app SHALL open Habits from Home and show one row per habit with the latest 60 closed days. The app SHALL label the separate 90-day streak period and provide a legend with distinct marks for completed, missed and unscheduled days. Each cell SHALL expose the habit title, localized date and state to screen readers.

#### Scenario: Read nonadjacent scheduled days

- **WHEN** the person opens Habits from Home with December 4, 2026 as the last closed day
- **AND** the Reflection habit was scheduled and completed on December 1 and 3, 2026
- **THEN** its row contains 60 cells from October 6 through December 4, 2026
- **AND** December 1 and 3 are marked completed and December 2 and 4 are marked unscheduled
- **AND** the screen labels the 90-day streak period, which spans September 6 through December 4, 2026
- **AND** a screen reader can announce Reflection, the date and the state of each of those four cells
- **AND** Back returns to Home

#### Scenario: Read a missed scheduled day

- **WHEN** the December 3, 2026 completion for Reflection is cleared and the person reopens Habits
- **THEN** December 1 remains completed and December 3 is marked and announced as missed

#### Scenario: Leave the current day open

- **WHEN** it is December 5, 2026 in the confirmed city and December 4 on the device
- **THEN** the latest cell is December 4, 2026

### Requirement: Explain calendar availability

The app SHALL distinguish an empty habit history from a load failure and allow retry after failure. It SHALL localize the screen and its accessibility labels in Uzbek Latin, Uzbek Cyrillic, Russian and English.

#### Scenario: Retry a failed load

- **WHEN** the first request for history ending December 4, 2026 fails
- **THEN** the screen shows an error and a retry action
- **WHEN** retry loads the Reflection habit
- **THEN** the screen shows its row and removes the error

#### Scenario: Show an empty calendar

- **WHEN** no occurrences were scheduled during the 90 days ending December 4, 2026
- **THEN** the screen displays an empty message and no habit rows
