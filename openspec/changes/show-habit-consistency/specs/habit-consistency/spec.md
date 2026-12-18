## ADDED Requirements

### Requirement: Read the habit consistency summary

Habits SHALL show the longest streak across active habits, overall completion percentage and active habit count for the latest 90 closed days. Completion SHALL divide completed scheduled days by all scheduled days across active habits. The screen SHALL expose each localized metric with its value to accessibility services.

#### Scenario: Read the summary for nonadjacent completions

- **WHEN** December 4, 2026 is the last closed day and Reflection was scheduled and completed on December 1 and 3, 2026
- **THEN** Habits shows a longest streak of 2 completed scheduled days, 100% completion and 1 active habit
- **AND** the summary covers September 6 through December 4, 2026

#### Scenario: Read the summary after a correction

- **WHEN** the December 3, 2026 completion is cleared and the person reopens Habits
- **THEN** Habits shows a longest streak of 1 completed scheduled day, 50% completion and 1 active habit

#### Scenario: Use the overall completion percentage

- **WHEN** December 4, 2026 is the last closed day
- **AND** Reflection was scheduled on December 1, 2 and 3 and completed on December 1 and 2
- **AND** Reading was scheduled and completed on December 3
- **THEN** Habits shows a longest streak of 2 completed scheduled days, 75% completion and 2 active habits

### Requirement: Explain summary availability

Habits SHALL show zero active habits, zero streak and a localized message in place of the percentage when no days were scheduled. A failed load SHALL show an error and a retry action in place of the summary. The summary SHALL be available in Uzbek Latin, Uzbek Cyrillic, Russian and English.

#### Scenario: A stored habit has no scheduled days in range

- **WHEN** December 4, 2026 is the last closed day and a stored habit has no occurrences from September 6 through December 4, 2026
- **AND** no other habit has occurrences in that range
- **THEN** Habits shows zero active habits, a longest streak of zero and a message that no days were scheduled
- **AND** it shows no completion percentage

#### Scenario: Scheduled days have zero completions

- **WHEN** the only occurrence in the range is scheduled for December 1, 2026 and is missed
- **THEN** Habits shows 0% completion, zero streak and 1 active habit

#### Scenario: Recover the summary after a failed load

- **WHEN** the first request for Habits ending December 4, 2026 fails
- **THEN** the screen shows an error and a retry action
- **WHEN** retry loads the Reflection habit with December 1 and 3 completed
- **THEN** the error is replaced by the summary for 2 completed scheduled days, 100% completion and 1 active habit
