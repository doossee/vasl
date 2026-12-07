## ADDED Requirements

### Requirement: Persist and correct prayer status

The journal SHALL persist one status per civil date and obligatory prayer. Correcting a status SHALL replace the prior mark for that date and prayer.

#### Scenario: Correct yesterday and reopen

- **GIVEN** it is 2026-12-07 and Fajr on 2026-12-06 is recorded as missed
- **WHEN** the person changes that mark to late and the app reopens the journal
- **THEN** Fajr on 2026-12-06 is recorded as late
- **AND** the correction did not create a mark for 2026-12-07

### Requirement: Exemption boundaries

The journal SHALL apply an exemption from its start date through its last exempt date, both inclusive. Resuming tracking SHALL make the resume date the first tracked date.

#### Scenario: Resume after a two-day pause

- **GIVEN** a tracking pause starts on 2026-12-04
- **WHEN** tracking resumes on 2026-12-06
- **THEN** 2026-12-04 and 2026-12-05 are exempt
- **AND** 2026-12-03 and 2026-12-06 are tracked

### Requirement: Day streak and weekly history

The journal SHALL distinguish future, unrecorded and recorded prayers. A tracked day with all five prayers marked on time or late SHALL count toward the streak. Exempt days SHALL leave the streak unchanged. A past tracked day without five completed prayers SHALL break the streak.

#### Scenario: A corrected prayer restores the streak across a pause

- **GIVEN** all five prayers on 2026-12-03 are marked on time and 2026-12-04 through 2026-12-05 are exempt
- **AND** on 2026-12-06 four prayers are on time and Isha is marked missed
- **WHEN** Isha on 2026-12-06 is corrected to late on 2026-12-07 before Fajr
- **THEN** the streak changes from 0 to 2 and Fajr on 2026-12-07 remains future
- **AND** the two exempt days are excluded from each prayer's weekly trend denominator

### Requirement: Keep one outstanding entry per missed fast

The journal SHALL track a missed fast by its civil date and store its make-up date when entered. Undoing the make-up SHALL restore that entry to the outstanding balance exactly once.

#### Scenario: Repeat a make-up undo

- **GIVEN** the missed fast for 2026-03-05 was made up on 2026-03-22 and the outstanding balance is 0
- **WHEN** the person undoes that make-up twice and reopens the journal
- **THEN** the missed fast for 2026-03-05 has no make-up date and the outstanding balance is 1

### Requirement: Keep journal records on the device

The journal SHALL keep prayer marks, exemption dates and fasting entries on the device, including when OS backup and device transfer are enabled. An exemption SHALL contain only dates. A missed-fast reason SHALL be optional.

#### Scenario: Reopen locally and restore elsewhere

- **GIVEN** the journal contains a prayer mark for 2026-12-06, a two-day exemption and a missed-fast entry without a reason
- **WHEN** the app reopens on the same phone and an OS backup or transfer restores the app on another phone
- **THEN** all three records are available on the original phone
- **AND** none of the three records appears on the other phone
