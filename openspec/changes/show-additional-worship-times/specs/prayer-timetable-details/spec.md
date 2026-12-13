## ADDED Requirements

### Requirement: Additional times for the selected timetable day

The timetable details SHALL show sunrise in the schedule and approximate Duha start, the middle of the night and the start of the last third in their own section. Use the confirmed city's time zone and mark times that fall on the following civil day.

#### Scenario: Display the reviewed Tashkent times

- **WHEN** the selected Tashkent timetable for 2026-12-06 supplies sunrise at 02:34 UTC, approximate Duha at 02:49 UTC, the middle of the night at 18:33:30 UTC and the start of the last third at 20:45:40 UTC
- **THEN** the details show sunrise once at 07:34, approximate Duha at 07:49, the middle of the night at 23:33 and the start of the last third at 01:45 on December 7

### Requirement: Unavailable values in timetable details

The timetable details SHALL label unavailable values and retain available rows. Each row SHALL expose its localized label and value to assistive technology.

#### Scenario: The next selected day has sunrise only

- **WHEN** the person changes the Tashkent timetable from 2026-12-06 to 2026-12-07 and the next day's fixture has sunrise at 02:30 UTC and no additional times
- **THEN** the details show sunrise at 07:30 and mark approximate Duha start, the middle of the night and the start of the last third as unavailable
- **AND** assistive technology can distinguish each unavailable row by name

#### Scenario: Retry restores the additional times

- **WHEN** loading the 2026-12-06 timetable fails and the person retries successfully
- **THEN** the timetable and its additional times appear
