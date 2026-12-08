# Add recurring planner activities

## Why

Issue #76 supplies recurring activities to the habit editor (#58) and the monthly and custom preview (#61). A person can change a schedule without rewriting earlier activity occurrences.

## What Changes

- Support daily, weekdays, weekly, monthly and custom weekday recurrence.
- Expose the next occurrence, the count in the selected month and the activity duration.
- Preserve previous occurrences when editing a saved schedule or one of its occurrences.

## Capabilities

### New Capabilities

- `planner-recurrence`: Local recurring activity rules, previews and edit history.

## Impact

The backend extends the one-off planner from #75 and publishes a contract and fake before local persistence. Existing one-off records and planner day boundaries follow `add-prayer-planner`. No new dependency or asset is needed.
