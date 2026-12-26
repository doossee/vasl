## 1. Fajr wake-up alarm backend — #80

- [x] 1.1 Record the approved timing policy and its exact preview and boundary scenarios.
- [x] 1.2 Publish the service interface, provider, fake and shared contract tests for #54 in the contract pull request.
- [x] 1.3 Implement preview, scheduling and cancellation, then run the shared cases against the production service with a fake platform scheduler.
- [x] 1.4 Document platform permission and scheduling behavior.

## 2. Fajr alarm screen — #54

- [x] 2.1 From the Prayer timetable, open the Fajr alarm screen and preview the upcoming alarm relative to Fajr and sunrise from provider overrides. For 2026-12-07 01:00 UTC with Fajr 01:30 UTC and sunrise 02:00 UTC, show local 06:40 trigger, 06:30 Fajr, 07:00 sunrise, 10 minutes after Fajr and today's 29-minute maximum; the disabled default has no pending alarm. Expose the enable switch and offset control with accessible labels, values and adjustable actions.
- [x] 2.2 Enable schedules and disable cancels while the disabled preview remains; offset 0 previews 01:30 UTC and offset 29 previews 01:59 UTC. A saved 30-minute offset skips a 29-minute window and previews 2026-12-08 02:05 UTC with the local date; changing the confirmed city replaces the preview and the single pending alarm. A held save blocks another edit, a failed save keeps the stored preference and offers Retry, a reconciliation failure after persistence shows the stored state, and an unreadable post-save state blocks edits until reload.
- [x] 2.3 Show unsupported, notification and exact-alarm blocks with settings recovery and pending/failure states; show loading, load-error retry, missing-timetable and no-upcoming-trigger states. Returning from device settings refreshes the state through the app lifecycle, and the preview refreshes when its trigger or the confirmed city midnight elapses while the screen stays open.
- [ ] 2.4 Test strings and screen-reader semantics in uz, uz_Cyrl, ru and en; cover both themes and 320 x 568 dp at text scale 2.0. Verify the reference's offset choices on a physical device and keep iOS compiling.
