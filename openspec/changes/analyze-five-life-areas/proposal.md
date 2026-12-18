## Why

People who complete planner activities need to see how their time was distributed across five life areas. The values need to be readable with large text and a screen reader.

## What Changes

- Open Analysis from Habits and show a five-axis chart with a readable duration for each area.
- Show the completed duration for the latest seven closed civil days, using the analytics contract from #91.
- Show a localized empty state and let people retry a failed load.

This change covers issue #37 and backlog item 7.3. The period selector and comparison are covered by #38. Empty-state examples and the route to add an activity are covered by #39.

## Impact

- Continues the reference backlog described in [SPEC §7](../../../docs/SPEC.md#7-app-v1) and [app design §2](../../../docs/superpowers/specs/2026-11-23-vasl-app-design.md).
- Uses the [habit analytics contract](../add-habit-analytics/design.md) published in PR #115 and implemented in PR #116.
- Adds Flutter UI, localization, tests and Android verification instructions.
- Adds no dependencies or assets.
