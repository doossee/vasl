# Publish prayer widget snapshots

## Why

System prayer surfaces need the same confirmed city and adjusted timetable as the app, including a way to detect stale data while the app is inactive.

## What Changes

- Publish an offline snapshot for Android home widget consumers and define the contract for other verified surfaces.
- Refresh on app entry, calculation or city changes, and the selected city's prayer and day boundaries while the app is active.
- Expose the timetable destination and explicit unavailable, current and stale states.

## Capabilities

### New Capabilities

- `prayer-widget-snapshot`: Local prayer data and freshness for system surfaces.

## Impact

Backend issue #79. Consumers #64 and #65 own presentation, destination handling and platform surface verification.