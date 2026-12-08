import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/planner_repository_drift.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'planner_repository_contract.dart';

void main() {
  group('Drift planner repository', () {
    late AppDatabase database;
    setUp(() async {
      final folder = await Directory.systemTemp.createTemp(
        'vasl_planner_contract_',
      );
      addTearDown(() => folder.delete(recursive: true));
      database = AppDatabase(
        NativeDatabase(File.fromUri(folder.uri.resolve('planner.sqlite'))),
      );
      addTearDown(database.close);
    });
    plannerRepositoryContract(() => DriftPlannerRepository(database));

    test('stores the prayer anchor civil date and exact offset', () async {
      final planner = DriftPlannerRepository(database);
      final date = DateTime.utc(2026, 12, 8);
      final created = await planner.create((
        title: 'Reading',
        categoryKey: 'learning',
        duration: const Duration(minutes: 20),
        start: PlannerPrayerStart(
          date: date,
          prayer: PrayerTime.dhuhr,
          offset: const Duration(minutes: 15),
        ),
      ));
      final stored =
          (await planner.find(created.id))!.draft.start as PlannerPrayerStart;
      expect(stored.date, date);
      expect(stored.prayer, PrayerTime.dhuhr);
      expect(stored.offset, const Duration(minutes: 15));
    });
  });

  test(
    'edited duration, completion and removal survive database reopen',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'vasl_planner_reopen_',
      );
      addTearDown(() => folder.delete(recursive: true));
      final file = File.fromUri(folder.uri.resolve('planner.sqlite'));
      final date = DateTime.utc(2026, 12, 8);
      final start = PlannerFixedStart(date: date, minuteOfDay: 9 * 60);
      final resolved = DateTime.utc(2026, 12, 8, 4);
      var database = AppDatabase(NativeDatabase(file));
      late final int id;
      try {
        final planner = DriftPlannerRepository(database);
        final reading = await planner.create((
          title: 'Reading',
          categoryKey: 'learning',
          duration: const Duration(minutes: 20),
          start: start,
        ));
        id = reading.id;
        await planner.update(id, (
          title: 'Reading',
          categoryKey: 'learning',
          duration: const Duration(minutes: 30),
          start: start,
        ));
        await planner.setCompletedStart(id, resolved);
      } finally {
        await database.close();
      }

      database = AppDatabase(NativeDatabase(file));
      try {
        final planner = DriftPlannerRepository(database);
        final reading = (await planner.find(id))!;
        expect(reading.draft.title, 'Reading');
        expect(reading.draft.categoryKey, 'learning');
        expect(reading.draft.duration, const Duration(minutes: 30));
        expect((reading.draft.start as PlannerFixedStart).minuteOfDay, 9 * 60);
        expect(reading.completedStart, resolved);
        await planner.setCompletedStart(id, null);
        expect((await planner.find(id))?.completedStart, isNull);
        await planner.remove(id);
      } finally {
        await database.close();
      }

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      expect(await DriftPlannerRepository(database).find(id), isNull);
    },
  );
}
