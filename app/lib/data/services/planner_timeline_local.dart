import 'package:timezone/timezone.dart' as tz;
import 'package:vasl/data/repositories/planner_repository.dart';
import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_civil_time.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'planner_timeline.dart';

class LocalPlannerTimeline implements PlannerTimeline {
  LocalPlannerTimeline(this._activities, this._prayers, {required this.clock});

  final PlannerRepository _activities;
  final PrayerRepository _prayers;
  final DateTime Function() clock;

  @override
  Future<DateTime?> today() async {
    final now = clock();
    final current = await _prayers.load();
    final sunset = current?.entries[PrayerTime.maghrib];
    if (current == null || sunset == null) return null;
    final opening = now.isBefore(sunset)
        ? current.date.subtract(const Duration(days: 1))
        : current.date;
    final day = await _readDay(opening, current: current);
    return day != null && _contains(now, day.start, day.end) ? opening : null;
  }

  @override
  Future<PlannerDay?> load(DateTime openingCivilDate) async {
    final now = clock();
    final prayerDay = await _readDay(openingCivilDate);
    if (prayerDay == null) return null;
    final (:start, :end, :opening, :closing) = prayerDay;
    final intervals = _intervals(opening, closing, start, end);
    final cache = <DateTime, Future<PrayerTimetable?>>{
      opening.date: Future.value(opening),
      closing.date: Future.value(closing),
    };
    final zone = prayerTimeZone(opening.city.timeZoneId);
    final timed = <({PlannerActivity activity, DateTime start})>[];
    final unresolved = <PlannerActivity>[];
    // Relative offsets can cross civil dates. Cache each anchor timetable
    // for this query so activities sharing a date resolve consistently.
    final candidates = await _activities.startingOnDates(
      _firstCivilDate,
      _lastCivilDate,
      completedWithin: (start: start, end: end),
    );

    for (final activity in candidates) {
      final planned = activity.draft.start;
      final instant =
          activity.completedStart ??
          await _resolve(
            planned,
            zone,
            (date) => cache.putIfAbsent(date, () => _prayers.load(date: date)),
            expectedCity: opening.city.id,
          );
      if (instant == null) {
        if (planned.date == opening.date || planned.date == closing.date) {
          unresolved.add(activity);
        }
      } else if (_contains(instant, start, end)) {
        timed.add((activity: activity, start: instant));
      }
    }
    timed.sort((first, second) {
      final byStart = first.start.compareTo(second.start);
      return byStart != 0
          ? byStart
          : first.activity.id.compareTo(second.activity.id);
    });
    return (
      date: openingCivilDate,
      intervals: List<PlannerInterval>.unmodifiable(intervals),
      activeInterval: intervals
          .where((interval) => _contains(now, interval.start, interval.end))
          .firstOrNull,
      activities:
          List<({PlannerActivity activity, DateTime start})>.unmodifiable(
            timed,
          ),
      unresolved: List<PlannerActivity>.unmodifiable(unresolved),
    );
  }

  @override
  Future<DateTime?> resolveStart(PlannerActivity activity) async {
    final completed = activity.completedStart;
    if (completed != null) return completed;
    final date = activity.draft.start.date;
    final table = await _prayers.load(date: date);
    if (table == null) return null;
    return _resolve(
      activity.draft.start,
      prayerTimeZone(table.city.timeZoneId),
      (_) async => table,
      expectedCity: table.city.id,
    );
  }

  Future<_PrayerDay?> _readDay(
    DateTime date, {
    PrayerTimetable? current,
  }) async {
    final next = date.add(const Duration(days: 1));
    final opening = current?.date == date
        ? current
        : await _prayers.load(date: date);
    final closing = current?.date == next
        ? current
        : await _prayers.load(date: next);
    if (opening == null ||
        closing == null ||
        opening.date != date ||
        closing.date != next ||
        opening.city.id != closing.city.id) {
      return null;
    }
    final start = opening.entries[PrayerTime.maghrib];
    final end = closing.entries[PrayerTime.maghrib];
    if (start == null || end == null || !end.isAfter(start)) return null;
    return (opening: opening, closing: closing, start: start, end: end);
  }
}

typedef _PrayerDay = ({
  PrayerTimetable opening,
  PrayerTimetable closing,
  DateTime start,
  DateTime end,
});

final _firstCivilDate = DateTime.fromMillisecondsSinceEpoch(
  -8640000000000000,
  isUtc: true,
);
final _lastCivilDate = DateTime.fromMillisecondsSinceEpoch(
  8640000000000000,
  isUtc: true,
);

bool _contains(DateTime instant, DateTime start, DateTime end) =>
    !instant.isBefore(start) && instant.isBefore(end);

List<PlannerInterval> _intervals(
  PrayerTimetable opening,
  PrayerTimetable closing,
  DateTime start,
  DateTime end,
) {
  final anchors = <DateTime, PrayerTime>{start: PrayerTime.maghrib};
  for (final table in [opening, closing]) {
    for (final entry in table.entries.entries) {
      if (entry.key != PrayerTime.sunrise &&
          entry.value.isAfter(start) &&
          entry.value.isBefore(end)) {
        anchors.putIfAbsent(entry.value, () => entry.key);
      }
    }
  }
  final boundaries = [...anchors.keys, end]..sort();
  return [
    for (var index = 0; index < boundaries.length - 1; index++)
      (
        prayer: anchors[boundaries[index]]!,
        start: boundaries[index],
        end: boundaries[index + 1],
      ),
  ];
}

Future<DateTime?> _resolve(
  PlannerStart planned,
  tz.Location zone,
  Future<PrayerTimetable?> Function(DateTime) tableFor, {
  required int expectedCity,
}) async {
  switch (planned) {
    case PlannerFixedStart():
      return _fixedStart(planned, zone);
    case PlannerPrayerStart():
      final table = await tableFor(planned.date);
      if (table == null ||
          table.city.id != expectedCity ||
          table.date != planned.date) {
        return null;
      }
      return table.entries[planned.prayer]?.add(planned.offset);
  }
}

DateTime _fixedStart(PlannerFixedStart planned, tz.Location zone) {
  final date = planned.date;
  return tz.TZDateTime(
    zone,
    date.year,
    date.month,
    date.day,
    planned.minuteOfDay ~/ 60,
    planned.minuteOfDay % 60,
  ).toUtc();
}
