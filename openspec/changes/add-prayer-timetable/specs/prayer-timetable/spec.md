## ADDED Requirements

### Requirement: Offline timetable for the confirmed city

The app SHALL use the confirmed city's civil date and offer Fajr, sunrise, Dhuhr, Asr, Maghrib and Isha times offline. With no confirmed city it SHALL report that the timetable is unavailable.

#### Scenario: No city is selected

- **WHEN** no city is confirmed and the person opens the timetable offline on 2026-12-06
- **THEN** the timetable is unavailable

#### Scenario: A confirmed city determines the civil day

- **WHEN** Tashkent is confirmed and the instant is 2026-12-06 19:00 UTC
- **THEN** the timetable's civil date is 2026-12-07

#### Scenario: A selected city observes daylight saving

- **WHEN** Berlin is confirmed and the instant is 2026-03-29 22:30 UTC
- **THEN** the timetable's civil date is 2026-03-30

#### Scenario: A polar day cannot yield the astronomical timetable

- **WHEN** Tromso is selected for 2026-06-21 with the middle-of-night high-latitude rule and sunrise is unavailable
- **THEN** the timetable marks events unavailable for that date

### Requirement: Next obligatory prayer

The app SHALL supply the next future obligatory prayer, including the next day's Fajr after Isha, without counting sunrise as an obligatory prayer.

#### Scenario: After the last prayer

- **WHEN** the supplied timetable has Isha at 2026-12-06 13:15 UTC and the next day's Fajr at 2026-12-07 01:10 UTC, and the instant is 2026-12-06 13:16 UTC
- **THEN** the next prayer is Fajr at 2026-12-07 01:10 UTC

### Requirement: Calculation preferences

The app SHALL default to Hanafi Asr and SHALL recalculate the daily entries and the next prayer after a confirmed calculation method or minute offset change.

#### Scenario: A confirmed offset changes the next prayer

- **WHEN** a timetable fixture has Asr at 2026-12-06 10:12 UTC and Maghrib at 11:57 UTC, and at 10:13 UTC the person confirms an Asr offset of +2 minutes
- **THEN** the daily entry and next prayer both show Asr at 10:14 UTC

#### Scenario: A confirmed method replaces the previous selection

- **WHEN** the Muslim World League fixture has Asr at 10:15 UTC, the Karachi fixture has Asr at 10:12 UTC and Maghrib at 11:57 UTC, and the person saves Karachi at 2026-12-06 10:13 UTC
- **THEN** the active settings report Karachi, the daily Asr row is 10:12 UTC and the next prayer is Maghrib at 11:57 UTC

### Requirement: Manual Hijri correction

The app SHALL provide an offline Hijri date with a manual correction of minus one, zero or plus one day.

#### Scenario: Save a one-day correction

- **WHEN** the active Hijri correction is zero and the person saves plus one day
- **THEN** the effective correction is one day

#### Scenario: Hijri day changes at the selected city's sunset

- **WHEN** Tashkent is selected, its 2026-12-06 sunset fixture is 11:57 UTC and the manual Hijri correction is zero
- **THEN** at 11:56:59 UTC the result is 1448-06-25 and at 11:57 UTC it is 1448-06-26
- **AND** at 19:00 UTC the civil date is 2026-12-07 and the Hijri date is still 1448-06-26

#### Scenario: Hijri correction does not use the manual prayer offset

- **WHEN** the same selected city's local sunset is 2026-12-06 11:57 UTC, Maghrib has an offset of +2 minutes, the manual Hijri correction is +1 day and the instant is 11:57 UTC
- **THEN** the Hijri date is 1448-06-27 and the adjusted Maghrib row is 11:59 UTC

#### Scenario: The civil Islamic calendar rolls over a leap year

- **WHEN** the person requests the daytime dates for 2026-06-16 and 2026-06-17
- **THEN** the respective Hijri dates are 1447-12-30 and 1448-01-01

### Requirement: Sunset-to-dawn night times

The app SHALL calculate the middle of the night and the start of its last third from unadjusted sunset on the selected civil date to true dawn on the following date. If either boundary is unavailable or the interval is empty or reversed, the derived times SHALL be unavailable.

#### Scenario: Night times span midnight

- **WHEN** the supplied sunset is 2026-12-06 11:57 UTC and the following Fajr is 2026-12-07 01:10 UTC, with a manual Maghrib offset of +2 minutes
- **THEN** the middle of the night is 2026-12-06 18:33:30 UTC and its last third begins at 20:45:40 UTC

#### Scenario: Dawn is unavailable

- **WHEN** the selected 2026-12-07 fixture has no Fajr for the following date
- **THEN** the middle of the night and last third are unavailable

### Requirement: Approximate Duha start in Uzbekistan

The app SHALL provide an approximate Duha start 20 minutes after the selected Uzbekistan city's unadjusted sunrise, when that time is before Dhuhr. Duha SHALL remain separate from the next obligatory prayer. The estimate SHALL be unavailable outside Uzbekistan or without the required sunrise and Dhuhr times.

#### Scenario: A manual sunrise offset does not move the Duha estimate

- **WHEN** the Tashkent fixture has sunrise at 02:29 UTC and Dhuhr at 07:19 UTC on 2026-12-06 and the user adds five minutes to the sunrise row
- **THEN** the sunrise row shows 02:34 UTC and the Duha estimate is 02:49 UTC

#### Scenario: Sunrise is unavailable

- **WHEN** the Tashkent fixture for 2026-12-07 has no sunrise entry
- **THEN** the Duha estimate is unavailable

### Requirement: Regional timetable source priority

For a covered Uzbekistan city and a date with a bundled local timetable, the default Hanafi schedule SHALL select a complete Muslim Board row when available, otherwise the complete regional snapshot row. An explicit calculation override or missing row SHALL use the astronomical calculation. Manual minute offsets SHALL be applied after source selection.

#### Scenario: The Muslim Board row takes priority on a covered date

- **WHEN** for Tashkent on 2026-12-07 the Board row has sunrise at 07:30 and the regional row has 07:35, and the person uses the default Hanafi schedule
- **THEN** the displayed sunrise is 07:30 and the source is the Muslim Board

#### Scenario: The regional row covers a date without a Board row

- **WHEN** the regional fixture for Tashkent on 2026-12-08 has Fajr at 06:11 and no Board row exists
- **THEN** the default timetable uses Fajr at 06:11 and identifies the regional snapshot

#### Scenario: An explicit method uses calculation instead of the local table

- **WHEN** Karachi is selected for Tashkent on 2026-12-07 even though a local row exists
- **THEN** the displayed source is the astronomical calculation
