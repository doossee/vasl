## ADDED Requirements

### Requirement: Home opens the next prayer

Home SHALL show the next prayer from the timetable provider with its localized name and local 24-hour time. Tapping it SHALL select the Prayer tab while the Zikr tab stays available in the shell.

#### Scenario: Open the next prayer from Home

- **WHEN** Home has Tashkent with Isha at 13:12 UTC on 2026-12-07 and the person taps the next-prayer card at 12:00 UTC
- **THEN** the card shows "Next prayer", Isha and 18:12
- **AND** tapping it opens the Prayer tab, and the Zikr tab remains reachable

### Requirement: Home next-prayer states

The Home next-prayer card SHALL show loading text, a no-city message, or a retryable error message when the timetable cannot be loaded.

#### Scenario: Retry a failed timetable load

- **WHEN** loading the timetable fails on Home
- **THEN** the card shows "Could not load the prayer timetable." with Retry
- **AND** Retry reloads and shows the next prayer when loading succeeds

#### Scenario: No confirmed city

- **WHEN** no city is confirmed
- **THEN** the card shows "Choose a city to see prayer times."
- **AND** tapping it opens the Prayer tab

### Requirement: Tracker opens correction and planner opens activity

The Prayer tracker SHALL open correction for a previous day, and the planner timeline SHALL open an activity's details.

#### Scenario: Correct yesterday from the tracker

- **WHEN** a person opens the Prayer tab, opens Prayer journal, moves to the previous day and selects Missed for Fajr
- **THEN** the journal saves yesterday's Fajr as missed

#### Scenario: Open a planner activity from the timeline

- **WHEN** a person opens the habits calendar, opens the planner timeline and taps a planned activity
- **THEN** the activity detail screen opens

### Requirement: Journeys stay localized and accessible

The journeys SHALL keep all four locales, both themes, large text and screen-reader labels working.

#### Scenario: Render journeys at small size and large text

- **WHEN** the Home next-prayer card and journey flows render in `en`, `ru`, `uz` and `uz_Cyrl`, both themes at 320 x 568 dp with text scale 2.0
- **THEN** no layout overflows and the next-prayer card is a button to assistive technology
