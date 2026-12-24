## 1. Prayer and fasting journal backend — #74

- [x] 1.1 Record the founder-approved exemption, streak and privacy policies and exact scenarios.
- [x] 1.2 Publish the repository interface, provider, in-memory fake and shared contract tests for #46–#50.
- [x] 1.3 Persist daily marks and exemption periods, implement weekly history and streak, and run the shared tests against Drift.
- [x] 1.4 Persist missed-fast and make-up dates, derive the outstanding balance, and test repeated undo and database reopen.
- [ ] 1.5 Verify the migration preserves existing records and document and verify the approved storage privacy policy.

## 2. Prayer status and correction — #46

- [x] 2.1 From the Prayer timetable, let the person open a prayer journal for a civil date and record On time, Late or Missed for Fajr, Dhuhr, Asr, Maghrib and Isha through the existing `prayerJournalRepositoryProvider`; do not offer Sunrise. Offer previous/next day navigation, with no future days and a Today action on past dates. Test with provider overrides on 2026-12-07 after Isha: Fajr on 2026-12-06 starts Missed; change it to Late, reopen the journal/app and verify 2026-12-06 Fajr is Late while 2026-12-07 stays Not recorded. Disable future, exempt and unavailable rows; show the status as text as well as in semantics, not color alone.
- [x] 2.2 Test loading, empty/unrecorded, future, exempt, unavailable, pending and recoverable save errors with overridden repository and clock. Prevent duplicate submission while saving and let a failed save be retried. Verify all strings and screen-reader semantics for prayer name, selected status, date, navigation and retry action in `uz`, `uz_Cyrl`, `ru` and `en`; cover both themes and 320 × 568 dp at text scale 2.0.

## 3. Weekly consistency — #47

- [x] 3.1 Below the day's prayer rows, show seven daily rows ending on the selected civil date, each with five prayer indicators, a count such as "3 of 5" and "Exempt" for paused days. Mark today's prayers after their time as "Not yet due". Test with the 2026-12-03 to 2026-12-07 fixture: a complete day, an exempt pair, a day with Fajr missed and Dhuhr late, and today after Isha with Fajr on time. Expect "3 of 5" for 2026-12-06 and "1 of 5" for 2026-12-07, and the screen-reader value "3 of 5 completed, 1 missed, 1 not recorded, 0 not yet due".
- [x] 3.2 Refresh the overview after a prayer status is saved, keep the journal usable when only the overview fails, and offer Retry for that failure. Test loading, the error and retry, uz, uz_Cyrl, ru and en, both themes, and 320 × 568 dp at text scale 2.0.
- [x] 3.3 Resolve the streak display in `docs/design-profile.md`: the overview shows the day streak from the journal contract as "Day streak: N days" beside the daily dots, using the approved rule (a past day with a missed or unrecorded prayer breaks it, exempt days leave it unchanged, the current incomplete day does not break it). Test a fully completed today after a past day with a missing prayer and an exempt pair ("1 day"), changing today's Fajr to Missed ("0 days"), and the label in all four locales (including plural forms).

## 4. Pause prayer tracking — #48

- [x] 4.1 In the Prayer journal, let the person pause tracking from today with `saveExemption(today)` (open-ended), show "Paused since {date}" with a Resume tracking action whenever an active pause or a day-covering exemption applies, and show the day as Exempt with the streak unchanged for exempt days. Test pausing today on 2026-12-07 after Isha: `loadExemptions` has `(firstDay: 2026-12-07, lastExemptDay: null)`, the message "Prayer tracking is paused for this day." appears, all five rows read Exempt, the week row reads Exempt, and the pause button is replaced by Resume tracking.
- [x] 4.2 Let Resume tracking choose "Resume from today" (`resumeTracking(today)`, clearing the pause, restoring editing and the pause button) or "Resume from tomorrow" (`resumeTracking(2026-12-08)`, leaving 2026-12-07 exempt with the resume action until the day ends and surviving a restart, with 2026-12-08 tracked). Cancelling keeps the pause. Test that the button is disabled while saving, duplicate taps do not save twice, and a failed pause shows "Could not save the pause." with Retry that saves again. Test uz, uz_Cyrl, ru and en, both themes, and 320 × 568 dp at text scale 2.0.
- [x] 4.3 Bound the exemption as the approved spec states (start and last exempt day inclusive; the resume date is the first tracked day; no reason is stored). No new privacy data is collected and the streak/trend rules are unchanged by this task.
