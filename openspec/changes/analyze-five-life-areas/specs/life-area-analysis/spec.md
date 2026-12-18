## ADDED Requirements

### Requirement: Read activity duration by life area

Analysis SHALL open from Habits and show completed activity duration in minutes for the latest seven closed civil days. It SHALL label the dates and present the physical, social, financial, educational and spiritual totals in a shared-scale five-axis chart and localized numeric rows. Each row SHALL expose its label and value together to accessibility services.

#### Scenario: Read the first week of completed activity

- **WHEN** December 4, 2026 is the last closed day and a completed spiritual activity of 14 minutes is the only record in the period
- **THEN** Analysis covers November 28 through December 4, 2026
- **AND** the chart and numeric rows show 14 minutes for spiritual and 0 minutes each for physical, social, financial and educational
- **AND** accessibility services can read each area and value once

#### Scenario: Read existing planner category keys

- **WHEN** the same week has a completed activity of 20 minutes recorded as learning, a completed activity of 10 minutes recorded as health, and a completed activity of 7 minutes under an uncategorized key
- **THEN** educational shows 20 minutes and physical shows 10 minutes
- **AND** Other time shows 7 minutes outside the five chart axes

### Requirement: Explain availability of analysis

Analysis SHALL show a localized empty message when there is no completed duration in the five life areas. A failed load SHALL show a localized error with a retry action. The screen SHALL support Uzbek Latin, Uzbek Cyrillic, Russian and English at large text sizes.

#### Scenario: No completed activity in the period

- **WHEN** December 4, 2026 is the last closed day and the period has no completed activity
- **THEN** Analysis shows the empty message and 0 minutes for each area

#### Scenario: Retry the first week after a failed load

- **WHEN** the first request for the seven days ending December 4, 2026 fails
- **THEN** Analysis shows an error and retry action
- **WHEN** retry succeeds with a single completed spiritual activity of 14 minutes
- **THEN** the error is replaced by the spiritual value of 14 minutes and the other four values of 0 minutes
