# Fit new journeys into Vasl navigation

## Why

The new prayer, tracker and planner features are built, and issue #69 needs them reachable from the existing five-tab shell without losing access to Zikr.

## What Changes

- Add a Home next-prayer card backed by the timetable provider that opens the Prayer tab, with loading, empty and retryable error states.
- Keep the selected shell tab in a shared controller so Home, widget launches and tab taps navigate consistently.
- Verify the tracker-to-correction and planner-to-activity journeys and access to Zikr with provider-override widget tests across locales, themes, large text and screen readers.

## Capabilities

### New Capabilities

- `navigation-journeys`: Home, tracker and planner journeys within the Vasl shell.

## Impact

Frontend issue #69 builds on the existing shell, prayer timetable, prayer journal and planner screens. No new dependency or asset is needed.
