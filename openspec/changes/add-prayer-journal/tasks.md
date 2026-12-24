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

## 5. Missed fasts and make-up — #49

- [x] 5.1 From the Prayer journal, open the Fasting ledger. Show the outstanding balance ("No fasts to make up", "1 fast to make up", "N fasts to make up"), the empty message, and each entry with its missed date, optional reason, and either "Not made up yet" or "Made up on {date}". Test the empty ledger, then add a missed fast for 2026-12-06 (yesterday on 2026-12-07) with reason "Travel": `saveMissedFast(2026-12-06, reason: "Travel")` is called, balance is "1 fast to make up", the entry shows the date, reason and outstanding state, and reopening keeps it.
- [x] 5.2 Add a missed fast with the date picker, choosing 2026-12-01 with no reason: the reason is stored as null. Record a make-up for a missed fast on 2026-03-05: the make-up date defaults to today 2026-12-07 and `setMakeUpDay(2026-03-05, 2026-12-07)` is called; the balance becomes "No fasts to make up" and the entry shows "Made up on Monday, December 7, 2026" with Undo make-up, surviving reopen.
- [x] 5.3 Undo a make-up of 2026-03-05 recorded on 2026-03-22: `setMakeUpDay(2026-03-05, null)` restores outstanding to 1 exactly once, the entry returns to "Not made up yet" with Record make-up, and reopening keeps it. Test loading, load error with Retry, saving disables controls and duplicate taps save once, a failed save shows "Could not save the fasting record." with Retry that saves once, uz, uz_Cyrl, ru and en, both themes, and 320 × 568 dp at text scale 2.0.

## 6. Per-prayer trends and review badges — #50

- [x] 6.1 Below the seven-day overview, show "Prayer trends" with "Exempt days are not counted." and one row per obligatory prayer: completed days out of tracked days from `loadWeek`, or "No tracked days" when the denominator is zero. Test the 2026-12-03 to 2026-12-07 fixture: Fajr "1 of 5", Dhuhr, Asr and Maghrib "3 of 5", Isha "2 of 5" (exempt 2026-12-04 and 2026-12-05 excluded; unrecorded past days count as tracked). Check screen-reader label and value per row, and an all-exempt week showing "No tracked days" for each prayer.
- [x] 6.2 A corrected mark replaces the prior mark so the trend recomputes: change today's Fajr from Missed to Late and expect Fajr "2 of 5" with the updated screen-reader value. Show "Fasting balance" with the outstanding count ("No fasts to make up", "1 fast to make up", …) and refresh it after a make-up is saved in the fasting ledger and the person returns. Test uz, uz_Cyrl, ru and en, both themes, and 320 × 568 dp at text scale 2.0.
- [x] 6.3 Document streak badge options for the founder without implementing rewards: the options and trade-offs are recorded under prayer-streak badges in `docs/design-profile.md` open issues; the trends remain plain counts.


