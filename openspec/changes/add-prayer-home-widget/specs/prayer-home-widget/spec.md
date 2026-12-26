## ADDED Requirements

### Requirement: Show the next prayer on the home screen

The next-prayer widget SHALL show the confirmed city, the next obligatory prayer and its local time from a current snapshot. Tapping it SHALL open the prayer timetable.

#### Scenario: Current next prayer

- **WHEN** the Tashkent snapshot for 2026-12-07 has Isha at 13:12 UTC and validity through 13:12 UTC, and the next-prayer widget renders at 12:00 UTC
- **THEN** it shows Tashkent, Isha and 18:12
- **AND** its content description is "Next prayer: Isha at 18:12 in Tashkent. Open prayer timetable."

### Requirement: Show the day's prayer list on the home screen

The list widget SHALL show every prayer entry in the current snapshot in canonical order with its local time. Tapping it SHALL open the prayer timetable.

#### Scenario: Current day list

- **WHEN** the Tashkent snapshot for 2026-12-07 has Fajr 01:06, Sunrise 02:29, Dhuhr 07:19, Asr 10:12, Maghrib 11:57 and Isha 13:12 UTC, and the list widget renders at 12:00 UTC
- **THEN** the rows show Fajr 06:06, Sunrise 07:29, Dhuhr 12:19, Asr 15:12, Maghrib 16:57 and Isha 18:12 in that order
- **AND** its content description is "Prayer times for Tashkent. Next prayer Isha at 18:12. Open prayer timetable."

### Requirement: Present stale and unavailable snapshots

A widget SHALL show stale guidance at or after `validUntil` and unavailable guidance when no readable version 1 snapshot exists. It SHALL keep the timetable destination available in both states.

#### Scenario: Stale at the validity boundary

- **WHEN** the next-prayer widget renders the Tashkent snapshot at 13:12 UTC on 2026-12-07
- **THEN** it shows "Out of date. Open Vasl to refresh." and does not show Isha as the next prayer
- **AND** at 13:11:59 UTC it still shows Isha at 18:12

#### Scenario: No readable snapshot

- **WHEN** the widget renders without a stored snapshot or with an unknown version
- **THEN** it shows "Prayer times unavailable. Open Vasl to choose a city."
- **AND** its content description is "Prayer times unavailable. Open prayer timetable."

### Requirement: Align widgets with app changes

Publishing a snapshot SHALL request widget updates, and a replacement snapshot SHALL replace the displayed city, times and next prayer. After the last prayer a refreshed snapshot SHALL show the following day's Fajr as current.

#### Scenario: Change the timetable method or city

- **WHEN** the app replaces the current Isha 13:12 UTC snapshot with a snapshot whose Isha is 13:17 UTC
- **THEN** widget updates are requested and the widget shows Isha at 18:17

#### Scenario: Pass the last prayer of the day

- **WHEN** the app replaces the Tashkent snapshot at 13:12 UTC on 2026-12-07 with Fajr at 01:06 UTC on 2026-12-08 and validity through 19:00 UTC on 2026-12-07
- **THEN** the current next-prayer widget shows Fajr at 06:06

### Requirement: Localize and expose accessible widgets

Widget labels, prayer names, guidance and content descriptions SHALL be localized in `en`, `ru`, `uz` and `uz_Cyrl`. Widgets SHALL announce their state and timetable action to screen readers.

#### Scenario: Render in each language

- **WHEN** the next-prayer widget renders the current Tashkent snapshot in `ru`
- **THEN** it shows "Следующий намаз", "Иша" and 18:12
- **AND** `en`, `uz` and `uz_Cyrl` render their own labels and prayer names for the same snapshot

#### Scenario: Open the prayer timetable from a widget tap

- **WHEN** a widget sends its timetable destination to the running app shell
- **THEN** the app selects the Prayer tab
- **AND** a launch from the widget opens the Prayer tab on start
