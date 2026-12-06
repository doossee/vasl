## ADDED Requirements

### Requirement: Offline city search and selection

The app SHALL offer searchable bundled city data without requiring connectivity or location permission. A confirmed manual selection SHALL be retained locally by city ID and expose the catalog city coordinates and time zone to the timetable.

#### Scenario: Select a city while offline and denied

- **WHEN** the device is offline and location permission is denied and the search query is `tash`
- **THEN** the results include Tashkent and allow selecting it
- **AND** after the app is reopened the selected city is Tashkent with time zone `Asia/Tashkent`

### Requirement: Foreground location access

The app SHALL request location permission only when the person chooses to use location and SHALL only read a current device position in the foreground. The app SHALL distinguish denied, permanently denied, disabled, and available access while keeping manual search available.

#### Scenario: Check while permission is denied

- **WHEN** the app is opened with Tashkent selected and location permission is denied
- **THEN** the permission is reported as denied and the selected city remains Tashkent
- **AND** the app issues no permission prompt and reads no device position

#### Scenario: Open with system location disabled

- **WHEN** foreground access was granted and the device location service is switched off
- **THEN** the app reports disabled location and no city suggestion
- **AND** a manual search for `tash` still returns Tashkent

### Requirement: Travel suggestions require confirmation

When a foreground check produces a fix, the app SHALL offer the nearest bundled city if it differs from the saved city or if no city is saved. With no fix or when the nearest city is already selected, it SHALL offer no suggestion. Checking or cancelling SHALL leave the saved city unchanged.

#### Scenario: Cancel a change after travelling

- **WHEN** Tashkent is saved and a foreground check locates the device at the Samarkand catalog center
- **THEN** the app suggests Samarkand while Tashkent remains selected
- **AND** after cancelling and reopening the app Tashkent remains selected

#### Scenario: Confirm a change after travelling

- **WHEN** Tashkent is saved and the person confirms a Samarkand suggestion
- **THEN** after reopening the app Samarkand is selected

#### Scenario: Reopen in the selected city

- **WHEN** Samarkand is saved and a foreground check locates the device at the Samarkand catalog center
- **THEN** no travel suggestion is offered

#### Scenario: Reopen without a device fix

- **WHEN** Tashkent is saved and the current position cannot be obtained
- **THEN** no travel suggestion is offered and Tashkent remains selected

#### Scenario: Obtain a first suggestion

- **WHEN** there is no saved city and a foreground check locates the device at the Tashkent catalog center
- **THEN** the app offers Tashkent and leaves the selection empty until confirmation

### Requirement: Device location stays local

The app SHALL use raw coordinates only to derive the city suggestion on the device. It SHALL NOT store a raw position, include it in telemetry or logs, or transmit it.

#### Scenario: Store only the agreed city

- **WHEN** a raw fix resolves to Tashkent and the person confirms the suggestion
- **THEN** the persistent selection holds only the Tashkent catalog ID
- **AND** the app sends no location request to a remote service
