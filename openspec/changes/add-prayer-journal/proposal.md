# Add the prayer and fasting journal

## Why

People need to record prayers and missed fasts, correct earlier entries and pause prayer tracking on exempt dates. The journal provides a shared source of history for issues #46–#50.

## What Changes

- Publish a journal repository contract, Riverpod provider and in-memory fake.
- Persist prayer statuses, exemption periods and missed fasts with their make-up dates.
- Expose weekly prayer history, per-prayer trends, day streak and outstanding fasting balance.

## Capabilities

### New Capabilities

- `prayer-journal`: Local prayer records, tracking exemptions and a missed-fast ledger.

## Impact

Backend issue #74 owns storage and rules. Issues #46–#50 own presentation. Sources are the Vasl app design §§5 and 7, its decision on prayer streaks, SPEC §9 and the reference backlog §3. The detailed exemption and privacy policies in this draft require founder approval.
