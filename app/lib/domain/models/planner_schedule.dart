import 'planner_activity.dart';
import 'planner_recurrence.dart';

const _day = Duration(days: 1);

void requireRecurrenceDate(DateTime date) {
  if (!date.isUtc || date != DateTime.utc(date.year, date.month, date.day)) {
    throw ArgumentError.value(
      date,
      'date',
      'Use UTC midnight for a civil date',
    );
  }
}

bool repeatsOn(PlannerSeriesDraft series, DateTime date) {
  final anchor = series.activity.start.date;
  if (date.isBefore(anchor)) return false;
  return switch (series.repeat.kind) {
    PlannerRepeatKind.daily => true,
    PlannerRepeatKind.weekdays => date.weekday <= DateTime.friday,
    PlannerRepeatKind.weekly => date.weekday == anchor.weekday,
    PlannerRepeatKind.monthly => date.day == anchor.day,
    PlannerRepeatKind.custom => series.repeat.weekdaysSelected.contains(
      date.weekday,
    ),
  };
}

Iterable<DateTime> recurrenceDates(
  PlannerSeriesDraft series,
  DateTime from,
  DateTime until,
) sync* {
  final anchor = series.activity.start.date;
  var date = from.isBefore(anchor) ? anchor : from;
  while (date.isBefore(until)) {
    if (repeatsOn(series, date)) yield date;
    date = date.add(_day);
  }
}

PlannerActivityDraft activityOn(PlannerActivityDraft draft, DateTime date) => (
  title: draft.title,
  categoryKey: draft.categoryKey,
  duration: draft.duration,
  start: switch (draft.start) {
    PlannerFixedStart(:final minuteOfDay) => PlannerFixedStart(
      date: date,
      minuteOfDay: minuteOfDay,
    ),
    PlannerPrayerStart(:final prayer, :final offset) => PlannerPrayerStart(
      date: date,
      prayer: prayer,
      offset: offset,
    ),
  },
);

PlannerRecurrencePreview previewSchedule(
  PlannerSeriesDraft series,
  DateTime from,
  DateTime month,
) {
  requireRecurrenceDate(from);
  requireRecurrenceDate(month);
  if (month.day != 1) {
    throw ArgumentError.value(month, 'month', 'Use the first day of the month');
  }
  validatePlannerDraft(series.activity);
  final anchor = series.activity.start.date;
  var next = from.isBefore(anchor) ? anchor : from;
  while (!repeatsOn(series, next)) {
    next = next.add(_day);
  }
  final until = DateTime.utc(month.year, month.month + 1);
  return (
    next: activityOn(series.activity, next).start,
    countInMonth: recurrenceDates(series, month, until).length,
    duration: series.activity.duration,
  );
}

class PlannerSchedule {
  PlannerSchedule({
    required Iterable<PlannerSeriesDraft> segments,
    Map<DateTime, PlannerActivityDraft> overrides = const {},
    Set<DateTime> completedDates = const {},
  }) : completedDates = Set.unmodifiable(completedDates),
       segments = List.unmodifiable(segments),
       overrides = Map.unmodifiable(overrides);

  final List<PlannerSeriesDraft> segments;
  final Map<DateTime, PlannerActivityDraft> overrides;
  final Set<DateTime> completedDates;

  PlannerSchedule editFrom(PlannerSeriesDraft replacement) {
    final date = replacement.activity.start.date;
    if (date.isBefore(segments.first.activity.start.date)) {
      throw StateError('Cannot edit a series before it starts');
    }
    return PlannerSchedule(
      segments: [
        ...segments.where(
          (segment) => segment.activity.start.date.isBefore(date),
        ),
        replacement,
      ],
      completedDates: completedDates.where((day) => day.isBefore(date)).toSet(),
      overrides: Map.fromEntries(
        overrides.entries.where((entry) => entry.key.isBefore(date)),
      ),
    );
  }

  PlannerSchedule editOccurrence(DateTime date, PlannerActivityDraft draft) {
    _requireOccurrence(date);
    return PlannerSchedule(
      segments: segments,
      overrides: {...overrides, date: draft},
      completedDates: completedDates,
    );
  }

  PlannerSchedule setCompleted(DateTime date, bool completed) {
    _requireOccurrence(date);
    final updated = {...completedDates};
    if (completed) {
      updated.add(date);
    } else {
      updated.remove(date);
    }
    return PlannerSchedule(
      segments: segments,
      overrides: overrides,
      completedDates: updated,
    );
  }

  void _requireOccurrence(DateTime date) {
    final segment = segments.lastWhere(
      (segment) => !segment.activity.start.date.isAfter(date),
      orElse: () => throw StateError('No occurrence on this date'),
    );
    if (!repeatsOn(segment, date)) {
      throw StateError('No occurrence on this date');
    }
  }

  Iterable<PlannerOccurrence> occurrences(
    int id,
    DateTime from,
    DateTime until,
  ) sync* {
    for (var index = 0; index < segments.length; index++) {
      final segment = segments[index];
      final nextStart = index + 1 < segments.length
          ? segments[index + 1].activity.start.date
          : until;
      final end = nextStart.isBefore(until) ? nextStart : until;
      for (final date in recurrenceDates(segment, from, end)) {
        yield (
          key: (seriesId: id, date: date),
          draft: overrides[date] ?? activityOn(segment.activity, date),
        );
      }
    }
  }
}
