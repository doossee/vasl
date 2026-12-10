## ADDED Requirements

### Requirement: Calculate the bearing offline

The backend SHALL expose the initial great-circle bearing to the Kaaba relative to true north from the confirmed city, independently of the phone compass.

#### Scenario: Calculate without a compass

- **WHEN** the confirmed city is at 21.42250° N, 38.82618° E and the phone has no compass
- **THEN** the bearing rounded to two decimal places is 89.82°
- **AND** compass guidance is unavailable

#### Scenario: No confirmed city

- **WHEN** there is no confirmed city
- **THEN** the bearing is unavailable
- **AND** compass guidance reports location unavailable

### Requirement: Provide phone compass guidance

The backend SHALL give the shortest signed turn from reliable true heading to the qibla bearing. It SHALL report alignment within 5° inclusive and report calibration when the OS marks the reading unreliable.

#### Scenario: Turn across north

- **WHEN** the bearing is 0° and the reliable true heading is 353°
- **THEN** guidance reports turning clockwise by 7°

#### Scenario: Align at the boundary

- **WHEN** the bearing is 0° and the reliable true heading is 5°
- **THEN** guidance reports aligned with a signed turn of -5°

#### Scenario: Readings need calibration

- **WHEN** the bearing is 0° and the OS marks the compass reading unreliable
- **THEN** guidance reports calibration needed with the bearing still 0° and no turn
