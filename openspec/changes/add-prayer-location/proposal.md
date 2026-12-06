# Add offline prayer location

## Why

The prayer timetable needs a city with known coordinates and a time zone. People must be able to choose a city offline, including when they decline location access. When they travel, they must be able to keep the current timetable location.

## What Changes

- Bundle a searchable city catalog and persist the confirmed city locally.
- Expose foreground location permission and a nearby catalog city suggestion. Suggest another city after the app is opened; apply it only when explicitly selected.
- Publish the backend interface, provider, fake, and contract tests in a separate PR for #30.

## Capabilities

### New Capabilities

- `prayer-location`: offline city search and selection, foreground location status, travel suggestions, and persistence.

## Impact

- Implements product SPEC §7 and approved app design §9. #73 supplies the backend API; #30 owns the picker and confirmation UI, and #31 uses the completed service for timetable calculation.
- Proposed dependency: [geolocator 14.1.2](https://pub.dev/packages/geolocator/versions/14.1.2). Proposed assets: an offline city catalog derived from [GeoNames](https://download.geonames.org/export/dump/readme.txt) and its CC BY 4.0 attribution file.
- City search, location resolution, and persistence work on the device. Foreground location is optional and the release app retains no Internet permission.
