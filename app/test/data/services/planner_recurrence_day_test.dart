import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository.dart';
import 'package:vasl/data/services/planner_recurrence_day.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../testing/fakes/fake_prayer_repository.dart';
import '../repositories/planner_recurrence_contract.dart';

void main() {
  late PlannerRecurrenceRepository repository;
  late PlannerRecurrenceDay days;
  var omitSunset = false;

  setUp(() {
    omitSunset = false;
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final prayers = FakePrayerRepository((date, _) {
      final day = date ?? december(8);
      return PrayerTimetable(
        city: (
          id: 1,
          name: 'East',
          countryCode: 'UZ',
          administrativeCode: '',
          latitude: 0,
          longitude: 0,
          timeZoneId: 'Asia/Tashkent',
        ),
        date: day,
        entries: {
          if (!omitSunset || day != december(9))
            PrayerTime.maghrib: day.add(const Duration(hours: 12)),
        },
      );
    });
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        prayerRepositoryProvider.overrideWithValue(prayers),
        clockProvider.overrideWithValue(() => december(8)),
      ],
    );
    addTearDown(container.dispose);
    repository = container.read(plannerRecurrenceRepositoryProvider);
    days = container.read(plannerRecurrenceDayProvider);
  });

  Future<int> addPrayer(DateTime date, PrayerTime prayer, Duration offset) =>
      repository.create((
        activity: (
          title: 'Reading',
          categoryKey: 'learning',
          duration: const Duration(minutes: 20),
          start: PlannerPrayerStart(date: date, prayer: prayer, offset: offset),
        ),
        repeat: PlannerRepeat.daily,
      ));

  test(
    'opening Maghrib is included and closing Maghrib moves to the next day',
    () async {
      await addPrayer(december(8), PrayerTime.maghrib, Duration.zero);
      await addPrayer(
        december(8),
        PrayerTime.maghrib,
        const Duration(minutes: 15),
      );
      final first = (await days.load(december(8)))!;
      final next = (await days.load(december(9)))!;

      expect(first.timed.map((item) => item.start), [
        DateTime.utc(2026, 12, 8, 12),
        DateTime.utc(2026, 12, 8, 12, 15),
      ]);
      expect(next.timed.map((item) => item.start), [
        DateTime.utc(2026, 12, 9, 12),
        DateTime.utc(2026, 12, 9, 12, 15),
      ]);
    },
  );

  test(
    'a long prayer offset is found by resolving its original nominal date',
    () async {
      final id = await addPrayer(
        december(4),
        PrayerTime.maghrib,
        const Duration(days: 3),
      );
      final day = (await days.load(december(8)))!;
      expect(day.timed.single.occurrence.key, (
        seriesId: id,
        date: december(5),
      ));
      expect(day.timed.single.start, DateTime.utc(2026, 12, 8, 12));
    },
  );

  test(
    'missing Fajr is unresolved and missing closing Maghrib disables the day',
    () async {
      final id = await addPrayer(
        december(9),
        PrayerTime.fajr,
        const Duration(minutes: 15),
      );
      final day = (await days.load(december(8)))!;
      expect(day.timed, isEmpty);
      expect(day.unresolved.single.key, (seriesId: id, date: december(9)));

      omitSunset = true;
      expect(await days.load(december(8)), isNull);
    },
  );
}
