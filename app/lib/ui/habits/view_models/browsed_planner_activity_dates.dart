import 'package:timezone/timezone.dart' as tz;

import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_timetable.dart';

/// Civil start/anchor dates that resolve inside a specific planner day.
class BrowsedPlannerActivityDates {
  BrowsedPlannerActivityDates(PlannerDay day, String timeZoneId)
    : _intervals = day.intervals,
      _zone = prayerTimeZone(timeZoneId);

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
    for (final interval in _intervals)
      if (interval.prayer == prayer && _contains(interval.start.add(offset)))
        _civilDate(interval.start),
  ];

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
