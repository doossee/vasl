# zikr-history

## Purpose

Totals of zikr by day, week and month, so a person can see how regular their zikr is over time.

## ADDED Requirements

### Requirement: History ranges
The history SHALL show totals for the current day, week or month. A week MUST start on Monday.

#### Scenario: Week
- **WHEN** today is Tuesday 2026-11-24 and the person picks Week
- **THEN** the range is 2026-11-23 to 2026-11-29

#### Scenario: Month
- **WHEN** today is 2026-11-24 and the person picks Month
- **THEN** the range is 2026-11-01 to 2026-11-30

#### Scenario: Leap February
- **WHEN** today is in February 2028 and the person picks Month
- **THEN** the range ends on 2028-02-29

### Requirement: Every day is listed
The history SHALL list every day of the range, showing 0 for days without zikr, and the total SHALL equal the sum of the days.

#### Scenario: A gap in the week
- **WHEN** the person made 33 on Monday, nothing on Tuesday and 100 on Wednesday
- **THEN** the week shows Monday 33, Tuesday 0, Wednesday 100, the rest 0, and a total of 133
