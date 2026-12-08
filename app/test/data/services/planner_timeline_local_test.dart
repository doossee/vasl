import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/planner_timeline_local.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../testing/fakes/fake_planner_repository.dart';
import '../../../testing/fakes/fake_prayer_repository.dart';

void main() {
  final opening = DateTime.utc(2026, 12, 8);
  final next = DateTime.utc(2026, 12, 9);
  late DateTime now;
  late PrayerCity city;
  late Set<PrayerTime> missing;
  DateTime? missingOn;
  late FakePlannerRepository activities;
  late LocalPlannerTimeline timeline;

  setUp(() {
    now = DateTime.utc(2026, 12, 8, 12);
    city = (
      id: 1,
      name: 'East',
      countryCode: 'UZ',
      administrativeCode: '',
      latitude: 0,
      longitude: 0,
      timeZoneId: 'Asia/Tashkent',
    );
    missing = {};
    missingOn = null;
    activities = FakePlannerRepository();
    final prayers = FakePrayerRepository((date, _) {
      final east = city.id == 1;
      final day = (date ?? now.add(Duration(hours: east ? 5 : 4))).day;
      DateTime instant(int hour, int minute) =>
          DateTime.utc(2026, 12, day, hour - (east ? 5 : 4), minute);
      bool available(PrayerTime prayer) =>
          !missing.contains(prayer) ||
          (missingOn != null && missingOn!.day != day);
      return PrayerTimetable(
        city: city,
        date: DateTime.utc(2026, 12, day),
        entries: {
          if (available(PrayerTime.maghrib))
            PrayerTime.maghrib: instant(17, day == 9 ? 1 : 0),
          PrayerTime.isha: instant(18, 20),
          if (available(PrayerTime.fajr)) PrayerTime.fajr: instant(6, 10),
          PrayerTime.sunrise: instant(7, 30),
          PrayerTime.dhuhr: instant(12, east ? 20 : 40),
          PrayerTime.asr: instant(15, 10),
        },
      );
    });
    timeline = LocalPlannerTimeline(activities, prayers, clock: () => now);
  });

  Future<PlannerActivity> activity(PlannerStart start) => activities.create((
    title: 'Reading',
    categoryKey: 'learning',
    duration: const Duration(minutes: 20),
    start: start,
  ));

  test(
    'today changes at Maghrib and remains on the same day at midnight',
    () async {
      now = DateTime.utc(2026, 12, 8, 11, 59);
      expect(await timeline.today(), DateTime.utc(2026, 12, 7));
      now = DateTime.utc(2026, 12, 8, 12);
      expect(await timeline.today(), opening);
      expect(
        (await timeline.load(opening))?.activeInterval?.prayer,
        PrayerTime.maghrib,
      );
      now = DateTime.utc(2026, 12, 8, 19);
      expect(await timeline.today(), opening);
      expect(
        (await timeline.load(opening))?.activeInterval?.prayer,
        PrayerTime.isha,
      );
      now = DateTime.utc(2026, 12, 9, 12, 1);
      expect(await timeline.today(), next);
      expect((await timeline.load(opening))?.activeInterval, isNull);
    },
  );

  test('08:00 belongs to Fajr and an activity exactly at closing Maghrib is excluded', () async {
    final morning = await activity(
      PlannerFixedStart(date: next, minuteOfDay: 8 * 60),
    );
    await activity(PlannerFixedStart(date: next, minuteOfDay: 17 * 60 + 1));
    final day = (await timeline.load(opening))!;
    final timed = day.activities.single;
    expect(timed.activity.id, morning.id);
    final interval = day.intervals.singleWhere(
      (interval) =>
          !timed.start.isBefore(interval.start) &&
          timed.start.isBefore(interval.end),
    );
    expect(interval, (
      prayer: PrayerTime.fajr,
      start: DateTime.utc(2026, 12, 9, 1, 10),
      end: DateTime.utc(2026, 12, 9, 7, 20),
    ));
  });

  test('a missing sunset makes the day unavailable', () async {
    missing = {PrayerTime.maghrib};
    missingOn = next;
    expect(await timeline.load(opening), isNull);
    expect(await timeline.today(), isNull);
  });

  test(
    'confirmed travel changes pending starts and retains the completed instant',
    () async {
      final fixed = await activity(
        PlannerFixedStart(date: opening, minuteOfDay: 9 * 60),
      );
      final relative = await activity(
        PlannerPrayerStart(
          date: opening,
          prayer: PrayerTime.dhuhr,
          offset: const Duration(minutes: 15),
        ),
      );
      final previousStart = DateTime.utc(2026, 12, 8, 9, 30);
      final completed = await activities.setCompletedStart(
        (await activity(
          PlannerFixedStart(date: opening, minuteOfDay: 14 * 60 + 30),
        )).id,
        previousStart,
      );
      expect(await timeline.resolveStart(fixed), DateTime.utc(2026, 12, 8, 4));
      expect(
        await timeline.resolveStart(relative),
        DateTime.utc(2026, 12, 8, 7, 35),
      );

      city = (
        id: 2,
        name: 'West',
        countryCode: 'AE',
        administrativeCode: '',
        latitude: 0,
        longitude: 0,
        timeZoneId: 'Asia/Dubai',
      );
      expect(await timeline.resolveStart(fixed), DateTime.utc(2026, 12, 8, 5));
      expect(
        await timeline.resolveStart(relative),
        DateTime.utc(2026, 12, 8, 8, 55),
      );
      expect(await timeline.resolveStart(completed), previousStart);
      final reopened = await activities.setCompletedStart(completed.id, null);
      expect(
        await timeline.resolveStart(reopened),
        DateTime.utc(2026, 12, 8, 10, 30),
      );
    },
  );

  test('missing Fajr leaves the corresponding activity unresolved', () async {
    final relative = await activity(
      PlannerPrayerStart(
        date: next,
        prayer: PrayerTime.fajr,
        offset: const Duration(minutes: 15),
      ),
    );
    missing = {PrayerTime.fajr};
    final day = (await timeline.load(opening))!;
    expect(day.activities, isEmpty);
    expect(day.unresolved.single.id, relative.id);
    expect(await timeline.resolveStart(relative), isNull);
  });

  test(
    'a prayer offset that crosses a civil date appears in the resolved day',
    () async {
      final offset = await activity(
        PlannerPrayerStart(
          date: DateTime.utc(2026, 12, 7),
          prayer: PrayerTime.isha,
          offset: const Duration(hours: 24),
        ),
      );
      final day = (await timeline.load(opening))!;
      expect(day.activities.single.activity.id, offset.id);
      expect(day.activities.single.start, DateTime.utc(2026, 12, 8, 13, 20));
    },
  );
}
