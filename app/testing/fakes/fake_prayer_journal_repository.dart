import 'package:vasl/data/repositories/prayer_journal_repository_stored.dart';

class FakePrayerJournalRepository extends StoredPrayerJournalRepository {
  FakePrayerJournalRepository({required super.clock, super.timetable});

  final _entries = PrayerJournalEntries();

  @override
  Future<PrayerJournalEntries> readEntries() async => _entries;

  @override
  Future<void> changeEntries(
    void Function(PrayerJournalEntries) change,
  ) async => change(_entries);
}
