## ADDED Requirements

### Requirement: Report habit days and consistency
Habit history SHALL expose the latest 60 closed days as completed, missed or unscheduled. Consistency SHALL cover the latest 90 closed days, count completions over scheduled days and leave the percentage absent when none are scheduled. Unscheduled days SHALL leave streaks intact and a missed scheduled day SHALL reset the current streak.

#### Scenario: Nonadjacent scheduled days
- **WHEN** a habit is scheduled on 2026-12-01 and 2026-12-03 and both occurrences are completed
- **AND** 2026-12-04 is the last closed day
- **THEN** December 2 and 4 are unscheduled
- **AND** the habit has 60 history days, 100 percent completion and current and best streaks of 2
- **AND** the summary has 1 active habit

#### Scenario: Empty consistency denominator
- **WHEN** no occurrences are scheduled in the 90 days ending 2026-12-04
- **THEN** there are 0 active habits and no completion percentage

### Requirement: Correct a recurring completion
The planner SHALL store completion by occurrence, allow clearing it, and reflect the correction in history after reopening storage.

#### Scenario: Clear one completion
- **WHEN** the completed 2026-12-03 occurrence is cleared twice and storage is reopened
- **THEN** December 1 remains completed and December 3 is missed
- **AND** completion is 50 percent, the current streak is 0 and the best streak is 1

### Requirement: Compare equal periods by completed duration
Analytics SHALL summarize completed counts, total and daily-average duration, and duration by life area for a 7-, 30- or 90-day period and its immediately preceding equal period. If there are no prior planner records, the previous totals and per-area changes SHALL be absent.

#### Scenario: A first week and a later comparison
- **WHEN** a completed spiritual activity of 14 minutes is the only record in the 7 days ending 2026-12-04
- **THEN** that period starts on 2026-11-28 and ends before 2026-12-05
- **AND** the count is 1, the duration is 14 minutes, the daily average is 2 minutes and comparison is absent
- **WHEN** the next 7 days contain a completed spiritual activity of 21 minutes
- **THEN** the current count is 1, the daily average is 3 minutes and spiritual duration has increased by 7 minutes