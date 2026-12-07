# Add the Fajr wake-up alarm

## Why

The existing Fajr prayer reminder and a wake-up alarm serve different purposes. The person needs to preview and control a wake-up alarm that follows the confirmed city's timetable.

## What Changes

- Provide the next wake-up alarm and its platform permission state to #54 through a service contract and fake.
- Reconcile a single pending wake-up alarm when the confirmed city or city date changes.
- Cancel the pending wake-up alarm when disabled without affecting prayer reminders.

## Capabilities

### New Capabilities

- `fajr-alarm`: Offline preview, scheduling and cancellation of a Fajr wake-up alarm.

## Impact

Backend issue #80 builds on #31 and #52. Frontend issue #54 owns presentation. The timing policy is pending a product decision, as described in the design.
