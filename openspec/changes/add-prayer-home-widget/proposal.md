# Add prayer home-screen widgets

## Why

The app publishes offline prayer snapshots and a timetable destination for system surfaces (#79). Issue #64 makes that snapshot useful on the Android home screen without opening the app.

## What Changes

- Add "Next prayer" and "Today's prayers" Android home-screen widgets backed by the published snapshot.
- Show current, stale and unavailable states with localized prayer names, city and local times.
- Open the Prayer timetable from a widget tap and refresh widgets when the app publishes a new snapshot.

## Capabilities

### New Capabilities

- `prayer-home-widget`: Home-screen prayer presentation and timetable navigation.

## Impact

Frontend issue #64 consumes the snapshot contract from #79. The widget reads only the app-private payload and adds no package, asset, network permission or coordinates. Additional OS surfaces keep their own platform verification.
