# Show habit consistency

## Why

Issue #36 adds a summary to Habits so people can see how often they completed scheduled habits and how long their best streak was.

## What changes

- Show the overall longest streak, completion percentage and active habit count above the habit calendar.
- Explain when completion is unavailable because no days were scheduled.
- Localize the metrics and their accessibility labels.

## Impact

Frontend #36 uses the existing Habits route from #35 and the analytics contract from #91. The approved closed-day range and weighted denominator come from `add-habit-analytics`. See product SPEC §7 and app design §2 and §6.
