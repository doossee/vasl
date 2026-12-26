# Make reference controls accessible

## Why

Issue #72 verifies that fasting, pause, calendar and prayer alert actions in the approved screens have meaningful labels, predictable focus order, date navigation and focus return after dismissing a sheet.

## What Changes

- Verify and strengthen localized labels and button semantics for fasting, pause, calendar and prayer alert actions across all four locales.
- Return keyboard and screen-reader focus to the triggering control after dismissing the planner quick-add sheet and the prayer mark dialog.
- Add explicit keys and localized widget tests for date navigation, focus order, focus return, themes and large text.

## Capabilities

### New Capabilities

- `reference-control-accessibility`: Labels, focus order, date navigation and focus return for reference controls.

## Impact

Frontend issue #72 touches the prayer timetable, prayer journal, planner timeline, provider-override widget tests and verification documentation. No new dependency or asset is needed.
