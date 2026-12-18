# Show the habit calendar

## Why

Issue #35 makes recurring habit history available in the app. People can see which days they scheduled and which scheduled days they completed.

## What changes

- Add a Habits screen with one row per habit and a legend for completed, missed and unscheduled days.
- Show the latest 60 closed days in the grid and label the separate 90-day streak period.
- Localize the screen, including the day states read by screen readers and the loading, empty and retry states.

## Impact

Frontend #35 builds on the provider, fake and closed-day rules in `add-habit-analytics` (#91, PRs #115 and #116). See product SPEC §7 and app design §2 and §6. The consistency summary, life-area analysis and empty-state examples belong to #36–#39. No new dependencies or assets are required.
