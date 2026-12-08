import '../../domain/models/planner_activity.dart';
import '../../domain/models/planner_recurrence.dart';
import '../../domain/models/planner_schedule.dart';
import '../repositories/planner_recurrence_repository_local.dart';
import 'planner_recurrence_day.dart';
import 'planner_timeline.dart';

class LocalPlannerRecurrenceDay implements PlannerRecurrenceDay {
  LocalPlannerRecurrenceDay(this._schedules, this._timeline);

  final PlannerScheduleStore _schedules;
  final PlannerTimeline _timeline;

  @override
  Future<PlannerRecurringDay?> load(DateTime openingCivilDate) async {
    requireRecurrenceDate(openingCivilDate);
    final day = await _timeline.load(openingCivilDate);
    if (day == null) return null;
    final start = day.intervals.first.start;
    final end = day.intervals.last.end;
    final closingDate = openingCivilDate.add(_day);
    final candidates = <PlannerOccurrenceKey, PlannerOccurrence>{};
    final schedules = await _schedules.read();

    for (final entry in schedules.entries) {
      final schedule = entry.value;
      for (final occurrence in schedule.occurrences(
        entry.key,
        openingCivilDate,
        closingDate.add(_day),
      )) {
        candidates[occurrence.key] = occurrence;
      }
      final offsets = {
        for (final segment in schedule.segments)
          _offsetOf(segment.activity.start),
        for (final draft in schedule.overrides.values) _offsetOf(draft.start),
      };
      for (final offset in offsets) {
        // A local date can differ from the UTC date of its instant. Keep
        // neighboring dates as candidates and filter by the resolved instant.
        final from = _utcDate(start.subtract(offset)).subtract(_day);
        final until = _utcDate(end.subtract(offset)).add(_twoDays);
        for (final occurrence in schedule.occurrences(entry.key, from, until)) {
          candidates[occurrence.key] = occurrence;
        }
      }
    }

    final timed = <PlannerTimedOccurrence>[];
    final unresolved = <PlannerOccurrence>[];
    for (final occurrence in candidates.values) {
      final instant = await _timeline.resolveStart((
        id: occurrence.key.seriesId,
        draft: occurrence.draft,
        completedStart: null,
      ));
      if (instant == null) {
        if (occurrence.key.date == openingCivilDate ||
            occurrence.key.date == closingDate) {
          unresolved.add(occurrence);
        }
      } else if (!instant.isBefore(start) && instant.isBefore(end)) {
        timed.add((occurrence: occurrence, start: instant));
      }
    }

    timed.sort((first, second) {
      final byTime = first.start.compareTo(second.start);
      return byTime != 0
          ? byTime
          : _compare(first.occurrence, second.occurrence);
    });
    unresolved.sort(_compare);
    return (
      timed: List<PlannerTimedOccurrence>.unmodifiable(timed),
      unresolved: List<PlannerOccurrence>.unmodifiable(unresolved),
    );
  }
}

const _day = Duration(days: 1);
const _twoDays = Duration(days: 2);

Duration _offsetOf(PlannerStart start) => switch (start) {
  PlannerFixedStart() => Duration.zero,
  PlannerPrayerStart(:final offset) => offset,
};

DateTime _utcDate(DateTime instant) {
  final utc = instant.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day);
}

int _compare(PlannerOccurrence first, PlannerOccurrence second) {
  final byDate = first.key.date.compareTo(second.key.date);
  return byDate != 0
      ? byDate
      : first.key.seriesId.compareTo(second.key.seriesId);
}
