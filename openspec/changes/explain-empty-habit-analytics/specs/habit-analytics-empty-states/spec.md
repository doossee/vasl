## ADDED Requirements

### Requirement: Explain empty habit and analysis screens
Habits SHALL show an example when no habits are listed. Analysis SHALL show an example when neither displayed period has completed activities. Each example SHALL be identified as illustrative in visible text and screen-reader output and SHALL leave personal totals unchanged. Both examples SHALL offer an accessible Add activity action.

#### Scenario: Distinguish examples from empty personal data
- **WHEN** no habits are scheduled and there are no completed activities in the week ending 2026-12-04
- **THEN** Habits explains how a scheduled reading habit would appear
- **AND** Analysis gives a 14-minute spiritual activity example while the personal total remains 0 minutes
- **AND** both examples are announced as examples and provide an Add activity action

#### Scenario: Keep a loaded comparison and retry a failed request
- **WHEN** the current week has no completions and the previous week has 14 minutes of completed spiritual activity
- **THEN** Analysis shows the real comparison without the example
- **WHEN** Analysis fails to load a period
- **THEN** it displays Retry without the example or activity action

### Requirement: Add a fixed-time activity from the empty state
The Add activity action SHALL open a form for a named activity with time, positive whole-minute duration and life area for the current civil date. Saving SHALL create a single incomplete activity and return to the originating screen. Cancellation SHALL write nothing. On failure the form SHALL retain the draft and allow another attempt.

#### Scenario: Cancel a draft and retry adding an activity
- **WHEN** the user opens the form from Habits and cancels
- **THEN** Habits is shown and no activity was created
- **WHEN** the confirmed city's date is 2026-12-05 and the user opens the form from Analysis
- **AND** they enter Reflection at 09:00 for 14 minutes in Spiritual and saving fails
- **THEN** the same draft remains available with a localized error
- **WHEN** they retry successfully
- **THEN** Analysis is shown and exactly one incomplete activity exists with the entered values
