import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'planner_recurrence_contract.dart';

void main() {
  group('SQLite recurrence', () {
    late File file;
    late AppDatabase database;
    late ProviderContainer container;

    PlannerRecurrenceRepository connect() {
      database = AppDatabase(NativeDatabase(file));
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      return container.read(plannerRecurrenceRepositoryProvider);
    }

    Future<PlannerRecurrenceRepository> reopen(
      PlannerRecurrenceRepository _,
    ) async {
      container.dispose();
      await database.close();
      return connect();
    }

    setUp(() async {
      final folder = await Directory.systemTemp.createTemp('vasl_recurrence_');
      file = File.fromUri(folder.uri.resolve('planner.sqlite'));
      addTearDown(() => folder.delete(recursive: true));
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
    });

    plannerRecurrenceContract(() async => connect(), reopen);

    test('prayer and custom weekdays survive database reopen', () async {
      var repository = connect();
      await repository.create((
        activity: (
          title: 'Reading',
          categoryKey: 'learning',
          duration: const Duration(minutes: 20),
          start: PlannerPrayerStart(
            date: december(7),
            prayer: PrayerTime.isha,
            offset: const Duration(hours: 48, minutes: 15),
          ),
        ),
        repeat: PlannerRepeat.custom({DateTime.tuesday}),
      ));
      repository = await reopen(repository);
      final items = await repository.occurrences(december(7), december(14));

      final start = items.single.draft.start as PlannerPrayerStart;
      expect(start.date, december(8));
      expect(start.prayer, PrayerTime.isha);
      expect(start.offset, const Duration(hours: 48, minutes: 15));
    });
  });
}
