## ADDED Requirements

### Requirement: Compare activity across closed periods

Analysis SHALL select 7, 30 or 90 closed days and show completed activity count, total duration and daily average under each displayed period's own dates. When prior records exist it SHALL display both periods on a shared-scale five-axis chart with readable area values and signed changes. When prior records are absent it SHALL display only the current metrics and explain the missing comparison.

#### Scenario: Read a first week and compare the following week

- **WHEN** December 4, 2026 is the last closed day and a completed spiritual activity of 14 minutes is the only record
- **THEN** November 28 through December 4 shows 1 completed activity, 14 minutes and a daily average of 2 minutes
- **AND** the chart has only current values and previous totals and changes are absent
- **WHEN** December 11 becomes the last closed day and the new week has one completed spiritual activity of 21 minutes
- **THEN** December 5 through December 11 shows 1 completed activity, 21 minutes and a daily average of 3 minutes
- **AND** November 28 through December 4 shows the previous week metrics and spiritual time increased by 7 minutes

#### Scenario: Change the number of closed days

- **WHEN** December 4, 2026 is the last closed day
- **AND** the person chooses 30 days, then 90 days
- **THEN** the current ranges start on November 5 and September 6 respectively, both ending on December 4
- **AND** retry after a failed request uses the selected range

#### Scenario: Compare a previous period with zero completions

- **WHEN** December 11, 2026 is the last closed day, the new week has 21 completed spiritual minutes and the previous week had one scheduled spiritual activity with no completion
- **THEN** the previous week shows 0 completions and 0 minutes
- **AND** spiritual time increased by 21 minutes
