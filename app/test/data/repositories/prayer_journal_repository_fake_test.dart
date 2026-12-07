import '../../../testing/fakes/fake_prayer_journal_repository.dart';
import 'prayer_journal_repository_contract.dart';

void main() {
  prayerJournalRepositoryContract(
    () => FakePrayerJournalRepository(
      clock: journalClock,
      timetable: journalTimetable(),
    ),
  );
}
