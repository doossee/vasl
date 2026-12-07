import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/prayer_journal_repository.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../testing/fakes/fake_prayer_repository.dart';

DateTime journalClock() => DateTime.utc(2026, 12, 7);
FakePrayerRepository journalTimetable() => FakePrayerRepository(
  (date, _) => PrayerTimetable(
    city: (
      id: 1,
      name: 'Tashkent',
      countryCode: 'UZ',
      administrativeCode: 'TK',
      latitude: 41.3,
      longitude: 69.2,
      timeZoneId: 'Asia/Tashkent',
    ),
    date: date ?? DateTime.utc(2026, 12, 7),
    entries: {PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10)},
  ),
);

void prayerJournalRepositoryContract(
  PrayerJournalRepository Function() create,
) {
  test(
    'correcting yesterday replaces its mark without changing today',
    () async {
      final journal = create();
      final yesterday = DateTime.utc(2026, 12, 6);
      final today = DateTime.utc(2026, 12, 7);
      await journal.savePrayer(yesterday, PrayerTime.fajr, PrayerMark.missed);

      await journal.savePrayer(yesterday, PrayerTime.fajr, PrayerMark.late);

      expect((await journal.loadDay(yesterday)).marks, {
        PrayerTime.fajr: PrayerMark.late,
      });
      expect((await journal.loadDay(today)).marks, isEmpty);
    },
  );

  test('the first day after a two-day pause is tracked', () async {
    final journal = create();
    final start = DateTime.utc(2026, 12, 4);
    final resume = DateTime.utc(2026, 12, 6);
    await journal.saveExemption(start);

    await journal.resumeTracking(resume);

    expect(
      (await journal.loadDay(DateTime.utc(2026, 12, 3))).isExempt,
      isFalse,
    );
    expect((await journal.loadDay(start)).isExempt, isTrue);
    expect((await journal.loadDay(DateTime.utc(2026, 12, 5))).isExempt, isTrue);
    expect((await journal.loadDay(resume)).isExempt, isFalse);
  });

  test('a correction restores the streak across exempt days', () async {
    final journal = create();
    final today = DateTime.utc(2026, 12, 7);
    final first = DateTime.utc(2026, 12, 3);
    final yesterday = DateTime.utc(2026, 12, 6);

    for (final prayer in obligatoryPrayers) {
      await journal.savePrayer(first, prayer, PrayerMark.onTime);
      await journal.savePrayer(
        yesterday,
        prayer,
        prayer == PrayerTime.isha ? PrayerMark.missed : PrayerMark.onTime,
      );
    }
    await journal.saveExemption(
      DateTime.utc(2026, 12, 4),
      lastExemptDay: DateTime.utc(2026, 12, 5),
    );
    expect((await journal.loadWeek(today)).streak, 0);

    await journal.savePrayer(yesterday, PrayerTime.isha, PrayerMark.late);
    final week = await journal.loadWeek(today);

    expect(week.streak, 2);
    expect(week.days.last.prayers[PrayerTime.fajr], PrayerDayStatus.future);
    expect(week.trends[PrayerTime.isha], (completed: 2, tracked: 4));
  });

  test('repeating a make-up undo restores one outstanding day', () async {
    final journal = create();
    final missed = DateTime.utc(2026, 3, 5);
    await journal.saveMissedFast(missed);
    await journal.setMakeUpDay(missed, DateTime.utc(2026, 3, 22));
    expect((await journal.loadFastingLedger()).outstanding, 0);

    await journal.setMakeUpDay(missed, null);
    await journal.setMakeUpDay(missed, null);

    final ledger = await journal.loadFastingLedger();
    expect(ledger.outstanding, 1);
    expect(ledger.entries.single.makeUpDay, isNull);
    expect(ledger.entries.single.reason, isNull);
  });
}
