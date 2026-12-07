# Prayer and fasting journal design

Status: draft for founder approval.

## Decisions for review

The app design already says that a missed prayer breaks the streak and that a pause preserves it. This draft proposes that a completed non-exempt day counts when all five prayers are logged on time or late. Past non-exempt days with missing marks break the sequence, while the current incomplete day preserves the previous streak until the civil day ends. Exempt days are skipped by the streak and excluded from trend denominators. Each exemption includes its start and last exempt dates. An active pause has no last date until resumed, and the resume date is the first tracked date. Prior marks stay stored and can be recovered if a pause is corrected.

The architecture already keeps app features offline. This draft proposes excluding journal data from OS cloud backups and device transfer on both platforms, keeping a missed-fast reason optional and user-entered, and storing no reason for an exemption. Because the app uses a single database, check the effect of any backup exclusion on existing records before choosing an implementation. Resolve the backup boundary before the contract is finalized.

## Contract placement

- `app/lib/domain/models/prayer_journal.dart`: journal records, exemption intervals, weekly view and fasting ledger balance. Reuse `PrayerTime` for obligatory prayers and the timetable's civil-date representation (UTC midnight).
- `app/lib/data/repositories/prayer_journal_repository.dart`: `PrayerJournalRepository` reads daily and weekly history, writes or clears prayer marks, records and resumes exemptions, and records missed fasts and their make-up or undo. Reads distinguish unrecorded and future prayers from recorded statuses. The same civil date remains the record key after a city change.
- `app/lib/config/dependencies.dart`: `prayerJournalRepositoryProvider` and existing clock and timetable dependencies for time-sensitive reads.
- `app/testing/fakes/fake_prayer_journal_repository.dart`: in-memory implementation for consumers #46–#50.
- `app/lib/data/repositories/prayer_journal_repository_drift.dart`: production repository using the existing `AppDatabase`. Add a schema migration and verify that existing records survive.
- `app/test/data/repositories/prayer_journal_repository_contract.dart`: run the same behavior scenarios against the fake and production repository. Add a temporary-file reopen test for the production repository and a migration test under `app/test/data/database/`.

The first code PR publishes the contract, provider, fake and shared tests. The implementation PR wires storage to that contract. Each missed fast has one ledger entry and at most one current make-up date, so repeating an undo leaves the balance unchanged. Use synthetic dates and reasons in tests.
