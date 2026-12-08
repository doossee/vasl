import 'habit_analytics.dart';
import 'planner_activity.dart';
import 'planner_schedule.dart';

const _day = Duration(days: 1);

class HabitAnalyticsCalculator {
  HabitAnalyticsCalculator(DateTime lastClosedDate, this._period)
    : _end = lastClosedDate.add(_day);

  final AnalyticsPeriod _period;
  final DateTime _end;

  AnalyticsRange get currentRange => _rangeEnding(_end, _period.days);
  AnalyticsRange get previousRange =>
      _rangeEnding(currentRange.start, _period.days);

  HabitAnalyticsSnapshot calculate(
    Map<int, PlannerSchedule> schedules,
    List<PlannerActivity> activities,
  ) {
    final history = _rangeEnding(_end, 60);
    final streak = _rangeEnding(_end, 90);
    final previous = previousRange;
    final earliest = previous.start.isBefore(streak.start)
        ? previous.start
        : streak.start;
    final entries = <_Activity>[
      for (final activity in activities)
        (
          date: activity.draft.start.date,
          draft: activity.draft,
          completed: activity.completedStart != null,
        ),
    ];
    final habits = <HabitSummary>[];
    var totalScheduled = 0;
    var totalCompleted = 0;
    for (final MapEntry(key: id, value: schedule) in schedules.entries) {
      final habitEntries = <_Activity>[];
      for (final occurrence in schedule.occurrences(id, earliest, _end)) {
        final date = occurrence.key.date;
        final entry = (
          date: date,
          draft: occurrence.draft,
          completed: schedule.completedDates.contains(date),
        );
        entries.add(entry);
        if (!date.isBefore(streak.start)) habitEntries.add(entry);
      }
      if (habitEntries.isEmpty) continue;

      final completed = habitEntries.where((entry) => entry.completed).length;
      habits.add(_summarizeHabit(id, history, habitEntries, completed));
      totalScheduled += habitEntries.length;
      totalCompleted += completed;
    }

    final previousEntries = entries.where(
      (entry) => _contains(previous, entry.date),
    );
    final previousTotals = previousEntries.isEmpty
        ? null
        : _summarizePeriod(previous, previousEntries);
    final current = currentRange;
    final currentTotals = _summarizePeriod(
      current,
      entries.where((entry) => _contains(current, entry.date)),
    );
    return (
      habitRange: history,
      streakRange: streak,
      habits: List.unmodifiable(habits),
      completionPercent: totalScheduled == 0
          ? null
          : 100 * totalCompleted / totalScheduled,
      current: currentTotals,
      previous: previousTotals,
      categoryChanges: previousTotals == null
          ? null
          : _categoryChanges(currentTotals, previousTotals),
    );
  }

  ActivityTotals _summarizePeriod(
    AnalyticsRange range,
    Iterable<_Activity> entries,
  ) {
    var count = 0;
    var duration = Duration.zero;
    final categories = <String, Duration>{};
    for (final entry in entries) {
      if (!entry.completed) continue;
      count++;
      duration += entry.draft.duration;
      categories.update(
        entry.draft.categoryKey,
        (total) => total + entry.draft.duration,
        ifAbsent: () => entry.draft.duration,
      );
    }
    return (
      range: range,
      completedCount: count,
      duration: duration,
      dailyAverage: duration ~/ _period.days,
      durationByCategory: Map.unmodifiable(categories),
    );
  }
}

typedef _Activity = ({
  DateTime date,
  PlannerActivityDraft draft,
  bool completed,
});

AnalyticsRange _rangeEnding(DateTime end, int days) =>
    (start: end.subtract(Duration(days: days)), end: end);

bool _contains(AnalyticsRange range, DateTime date) =>
    !date.isBefore(range.start) && date.isBefore(range.end);

HabitSummary _summarizeHabit(
  int id,
  AnalyticsRange history,
  List<_Activity> items,
  int completed,
) {
  final days = <DateTime, HabitDayState>{
    for (
      var date = history.start;
      date.isBefore(history.end);
      date = date.add(_day)
    )
      date: HabitDayState.unscheduled,
  };
  var current = 0;
  var best = 0;
  for (final item in items) {
    current = item.completed ? current + 1 : 0;
    if (current > best) best = current;
    if (days.containsKey(item.date)) {
      days[item.date] = item.completed
          ? HabitDayState.completed
          : HabitDayState.missed;
    }
  }
  return (
    seriesId: id,
    title: items.last.draft.title,
    days: Map.unmodifiable(days),
    completionPercent: 100 * completed / items.length,
    currentStreak: current,
    bestStreak: best,
  );
}

Map<String, Duration> _categoryChanges(
  ActivityTotals current,
  ActivityTotals previous,
) {
  final now = current.durationByCategory;
  final before = previous.durationByCategory;
  return Map.unmodifiable({
    for (final key in {...now.keys, ...before.keys})
      key: (now[key] ?? Duration.zero) - (before[key] ?? Duration.zero),
  });
}
