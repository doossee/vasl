## Why

People opening Habits or Analysis with no data need to understand what the screen will show and how to add an activity.

## What Changes

- Show a localized example beside the empty message on each screen. Identify it as an example in visible text and screen-reader output.
- Open a shared form for adding a fixed-time activity. Save it through the planner repository and return to the originating screen.

## Impact

Issue #39 builds on the analytics contract from #91 and the one-off activity repository from #75. See SPEC §7 and app design §2 and §6. The entry form creates an incomplete one-off activity. Activity details, edits, completion and removal belong to #57. No new dependencies or assets are required.
