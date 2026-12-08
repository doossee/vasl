# Add the one-off prayer planner backend

## Why

People need to store and amend local activities and see them in the day bounded by local Maghrib. Issues #56, #57, #60 and #62 need a common contract for those activities and the prayer intervals.

## What Changes

- Publish a repository, planner timeline service, providers and test fakes.
- Store one-off activities with fixed-clock or prayer-relative starts, duration, category and completion.
- Resolve a selected planner date and its prayer intervals using the confirmed city's offline timetable.

## Capabilities

### New Capabilities

- `prayer-planner`: Sunset-to-sunset date queries and local one-off activity storage.

## Impact

Issue #75 owns this backend change. App design §2, SPEC §7 and the reference backlog §6 describe the planner. The date naming, travel and completion behavior in this proposal requires product approval. Recurrence and analytics are handled by #76 and #91. No new dependencies or assets.
