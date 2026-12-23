## 1. Prayer and fasting journal backend — #74

- [x] 1.1 Record the founder-approved exemption, streak and privacy policies and exact scenarios.
- [x] 1.2 Publish the repository interface, provider, in-memory fake and shared contract tests for #46–#50.
- [x] 1.3 Persist daily marks and exemption periods, implement weekly history and streak, and run the shared tests against Drift.
- [x] 1.4 Persist missed-fast and make-up dates, derive the outstanding balance, and test repeated undo and database reopen.
- [ ] 1.5 Verify the migration preserves existing records and document and verify the approved storage privacy policy.

## 2. Prayer status and correction — #46

- [x] 2.1 From the Prayer timetable, let the person open a prayer journal for a civil date and record On time, Late or Missed for Fajr, Dhuhr, Asr, Maghrib and Isha through the existing `prayerJournalRepositoryProvider`; do not offer Sunrise. Offer previous/next day navigation, with no future days and a Today action on past dates. Test with provider overrides on 2026-12-07 after Isha: Fajr on 2026-12-06 starts Missed; change it to Late, reopen the journal/app and verify 2026-12-06 Fajr is Late while 2026-12-07 stays Not recorded. Disable future, exempt and unavailable rows; show the status as text as well as in semantics, not color alone.
- [x] 2.2 Test loading, empty/unrecorded, future, exempt, unavailable, pending and recoverable save errors with overridden repository and clock. Prevent duplicate submission while saving and let a failed save be retried. Verify all strings and screen-reader semantics for prayer name, selected status, date, navigation and retry action in `uz`, `uz_Cyrl`, `ru` and `en`; cover both themes and 320 × 568 dp at text scale 2.0.
