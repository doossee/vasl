## ADDED Requirements

### Requirement: Active calculation settings

The Prayer tab SHALL offer an editor that shows the saved method, Asr rule, high-latitude rule, Fajr and Isha twilight angles, and signed minute offsets for all six timetable entries. Optional overrides SHALL identify when the method default applies.

#### Scenario: Reopen the active settings

- **WHEN** the saved settings use Karachi, Hanafi Asr, the one-seventh high-latitude rule, Fajr at 18°, Isha at 17° and an Asr offset of +2 minutes
- **THEN** opening the editor shows those values and a zero-minute offset for each unmodified entry

#### Scenario: Restore method defaults

- **WHEN** the editor shows the one-seventh high-latitude rule, Fajr at 18° and Isha at 17°, and the person selects the method's rule, clears both angles and saves
- **THEN** reopening the editor shows that the high-latitude rule and both angles use the method defaults

### Requirement: Confirm calculation changes

The editor SHALL apply changes only on explicit save, preserve the Hijri correction and refresh the displayed timetable and next prayer after a successful write. Minute offsets SHALL apply to the active source day as specified by the timetable contract.

#### Scenario: Apply an offset to the approved Tashkent timetable

- **WHEN** Tashkent uses the default Hanafi schedule on 2026-12-07 at 15:13 local time, the Muslim Board row has Asr at 15:12 and Maghrib at 16:56, and the person saves an Asr offset of +2 minutes
- **THEN** the Asr row and next prayer both refer to Asr at 15:14 and Maghrib remains at 16:56

#### Scenario: Explicit method replaces the local source

- **WHEN** a Tashkent timetable fixture at 2026-12-06 10:13 UTC supplies Asr at 10:15 UTC for Muslim World League, Asr at 10:12 UTC and Maghrib at 11:57 UTC for Karachi, and the person saves Karachi
- **THEN** the editor reports Karachi, the Asr row shows 15:12 local time and the next prayer is Maghrib at 16:57 local time

### Requirement: Cancel calculation edits

Cancelling the editor SHALL discard edits and leave the active settings and timetable unchanged.

#### Scenario: Discard an offset edit

- **WHEN** Tashkent uses its 2026-12-07 Muslim Board row and the person enters an Asr offset of +2 minutes, then cancels
- **THEN** Asr remains at 15:12 local time and reopening the editor shows a zero-minute Asr offset

### Requirement: Calculation settings follow confirmed travel

The timetable SHALL use the saved calculation settings with the confirmed city. A foreground suggestion SHALL keep the current timetable until the person confirms the suggested city.

#### Scenario: Cancel or confirm travel from Tashkent to Samarkand

- **WHEN** Tashkent is selected on 2026-12-07 with the default Hanafi schedule and a saved Asr offset of +2 minutes, and the foreground check suggests Samarkand
- **THEN** cancelling the suggestion retains the Tashkent Asr time of 15:14
- **AND** confirming Samarkand uses its local timetable with Asr at 15:29 and retains the +2 minute offset

### Requirement: Calculation override validation

The editor SHALL accept finite Fajr and Isha angles from 12° to 20° inclusive and signed offsets from −60 to +60 whole minutes inclusive. It SHALL identify invalid fields and leave the saved settings intact until the values are valid.

#### Scenario: Accept exact bounds

- **WHEN** the person saves a Fajr angle of 12°, an Isha angle of 20°, a sunrise offset of −60 minutes and an Isha offset of +60 minutes
- **THEN** reopening the editor shows the four saved values

#### Scenario: Reject input outside the bounds

- **WHEN** a person enters 11.9° for Fajr, 20.1° for Isha, −61 minutes for sunrise and +61 minutes for Isha, then selects Save
- **THEN** each invalid input has a field-level error and the saved settings have not changed

#### Scenario: Accept a localized decimal angle

- **WHEN** the app language is Russian and the person saves a Fajr angle entered as `18,5`
- **THEN** reopening the editor shows `18,5` degrees

### Requirement: Calculation settings recovery

The editor SHALL explain invalid values and failed saves and retain the draft so the person can correct the input or retry. The Prayer tab SHALL retain its city selection and timetable retry actions when the timetable is unavailable.

#### Scenario: A failed write can be retried

- **WHEN** Tashkent uses its 2026-12-07 Muslim Board row and the write of an Asr offset of +2 minutes fails before persisting
- **THEN** the editor shows an error and retains +2 minutes in the draft
- **AND** a successful retry changes the displayed Asr time from 15:12 to 15:14 local time

#### Scenario: No city is confirmed

- **WHEN** the person opens the Prayer tab offline on 2026-12-07 with no confirmed city
- **THEN** the tab indicates that the timetable is unavailable and offers offline city selection
