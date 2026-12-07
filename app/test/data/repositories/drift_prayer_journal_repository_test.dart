import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/prayer_journal_repository_drift.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_journal_repository_contract.dart';

Future<Uint8List> testCodec(Uint8List data) async => data;

DriftPrayerJournalRepository repository(AppDatabase database) =>
    DriftPrayerJournalRepository(
      database,
      clock: journalClock,
      timetable: journalTimetable(),
      protect: testCodec,
      unprotect: testCodec,
    );

void main() {
  group('journal contract', () {
    late AppDatabase database;
    setUp(() => database = AppDatabase(NativeDatabase.memory()));
    tearDown(() => database.close());

    prayerJournalRepositoryContract(() => repository(database));
  });

  test(
    'a correction, a pause and an outstanding fast survive reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'vasl_journal_test_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = File.fromUri(directory.uri.resolve('journal.sqlite'));
      final first = AppDatabase(NativeDatabase(path));
      final journal = repository(first);
      final yesterday = DateTime.utc(2026, 12, 6);
      final today = DateTime.utc(2026, 12, 7);
      final missed = DateTime.utc(2026, 3, 5);

      try {
        await journal.savePrayer(yesterday, PrayerTime.fajr, PrayerMark.missed);
        await journal.savePrayer(yesterday, PrayerTime.fajr, PrayerMark.late);
        await journal.saveExemption(today);
        await journal.saveMissedFast(missed);
        await journal.setMakeUpDay(missed, DateTime.utc(2026, 3, 22));
        await journal.setMakeUpDay(missed, null);
        await journal.setMakeUpDay(missed, null);
      } finally {
        await first.close();
      }

      final reopened = AppDatabase(NativeDatabase(path));
      addTearDown(reopened.close);
      final reopenedJournal = repository(reopened);
      expect(
        (await reopenedJournal.loadDay(yesterday)).marks[PrayerTime.fajr],
        PrayerMark.late,
      );
      expect((await reopenedJournal.loadDay(today)).isExempt, isTrue);
      expect((await reopenedJournal.loadFastingLedger()).outstanding, 1);
    },
  );

  test('parallel writes preserve both prayer marks', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final journal = repository(database);
    final yesterday = DateTime.utc(2026, 12, 6);
    await Future.wait([
      journal.savePrayer(yesterday, PrayerTime.fajr, PrayerMark.late),
      journal.savePrayer(yesterday, PrayerTime.isha, PrayerMark.onTime),
    ]);

    expect((await journal.loadDay(yesterday)).marks, {
      PrayerTime.fajr: PrayerMark.late,
      PrayerTime.isha: PrayerMark.onTime,
    });
  });
  test(
    'only sealed bytes enter SQLite and a foreign key opens an empty journal',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final ciphertext = Uint8List.fromList([12, 34, 56, 78]);
      final original = DriftPrayerJournalRepository(
        database,
        clock: journalClock,
        timetable: journalTimetable(),
        protect: (_) async => ciphertext,
        unprotect: (_) async => null,
      );
      final missed = DateTime.utc(2026, 3, 5);
      await original.saveMissedFast(missed, reason: 'synthetic reason');

      final stored = await database
          .select(database.prayerJournalVaults)
          .getSingle();
      expect(stored.payload, orderedEquals(ciphertext));

      final restored = DriftPrayerJournalRepository(
        database,
        clock: journalClock,
        timetable: journalTimetable(),
        protect: (_) async => throw StateError('Read must not create a key'),
        unprotect: (data) async {
          expect(data, orderedEquals(ciphertext));
          return null;
        },
      );
      expect((await restored.loadFastingLedger()).entries, isEmpty);
      expect(
        (await database.select(database.prayerJournalVaults).getSingle())
            .payload,
        orderedEquals(ciphertext),
      );
    },
  );
}
