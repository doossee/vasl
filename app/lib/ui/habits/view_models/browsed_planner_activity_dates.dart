import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../config/dependencies.dart';
import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/prayer_city.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_timetable.dart';

typedef BrowsedPlannerDay = ({PlannerDay day, PrayerCity city});

// Load only on opening the editor. An adjustment can put a prayer on a
// different civil date from the timetable used to resolve its saved anchor.
final browsedActivityDatesProvider = FutureProvider.autoDispose
    .family<BrowsedPlannerActivityDates, BrowsedPlannerDay>((ref, input) async {
      final (:day, :city) = input;
      final prayers = ref.watch(prayerRepositoryProvider);
      final next = day.date.add(const Duration(days: 1));
      final opening = await prayers.load(date: day.date);
      final closing = await prayers.load(date: next);
      if (opening == null ||
          closing == null ||
          opening.city.id != city.id ||
          closing.city.id != city.id ||
          opening.date != day.date ||
          closing.date != next ||
          opening.entries[PrayerTime.maghrib] != day.intervals.first.start ||
          closing.entries[PrayerTime.maghrib] != day.intervals.last.end) {
        throw StateError('Planner timetables no longer match the browsed day');
      }
      return BrowsedPlannerActivityDates._(day, city.timeZoneId, [
        opening,
        closing,
      ]);
    }, retry: (_, _) => null);

/// Civil start/anchor dates that resolve inside a specific planner day.
class BrowsedPlannerActivityDates {
  BrowsedPlannerActivityDates._(PlannerDay day, String timeZoneId, this._tables)
    : _intervals = day.intervals,
      _zone = prayerTimeZone(timeZoneId);

  final List<PrayerTimetable> _tables;
  final List<PlannerInterval> _intervals;
  final tz.Location _zone;

  DateTime get _opening => _intervals.first.start;
  DateTime get _closing => _intervals.last.end;

  Set<PrayerTime> get prayers => {
    for (final interval in _intervals) interval.prayer,
  };

  List<DateTime> fixed(int minute) {
    final dates = {_civilDate(_opening), _civilDate(_closing)};
    return [
      for (final date in dates)
        if (_containsClockTime(date, minute)) date,
    ];
  }

  List<DateTime> relative(PrayerTime prayer, Duration offset) => [
    for (final table in _tables)
      if (table.entries[prayer] case final anchor?)
        if (_isAnchor(prayer, anchor) && _contains(anchor.add(offset)))
          table.date,
  ];

  bool _isAnchor(PrayerTime prayer, DateTime instant) =>
      (prayer == PrayerTime.maghrib && instant == _closing) ||
      _intervals.any((row) => row.prayer == prayer && row.start == instant);

  bool _containsClockTime(DateTime date, int minute) {
    final time = tz.TZDateTime(
      _zone,
      date.year,
      date.month,
      date.day,
      minute ~/ Duration.minutesPerHour,
      minute % Duration.minutesPerHour,
    );
    // A nonexistent local clock time must not silently move to another time.
    return time.hour * Duration.minutesPerHour + time.minute == minute &&
        _contains(time);
  }

  DateTime _civilDate(DateTime instant) {
    final local = tz.TZDateTime.from(instant, _zone);
    return DateTime.utc(local.year, local.month, local.day);
  }

  bool _contains(DateTime instant) =>
      !instant.isBefore(_opening) && instant.isBefore(_closing);
}
