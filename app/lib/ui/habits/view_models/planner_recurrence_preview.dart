import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/planner_recurrence.dart';

class PlannerPreviewQuery {
  const PlannerPreviewQuery({
    required this.series,
    required this.from,
    required this.month,
  });

  final PlannerSeriesDraft series;
  final DateTime from;
  final DateTime month;

  @override
  bool operator ==(Object other) =>
      other is PlannerPreviewQuery &&
      other.from == from &&
      other.month == month &&
      _sameActivity(series.activity, other.series.activity) &&
      other.series.repeat.kind == series.repeat.kind &&
      _sameSet(
        other.series.repeat.weekdaysSelected,
        series.repeat.weekdaysSelected,
      );

  @override
  int get hashCode {
    final days = series.repeat.weekdaysSelected.toList()..sort();
    return Object.hash(
      from,
      month,
      series.activity.title,
      series.activity.categoryKey,
      series.activity.duration,
      _startHash(series.activity.start),
      series.repeat.kind,
      Object.hashAll(days),
    );
  }
}

final plannerRecurrencePreviewProvider = FutureProvider.autoDispose
    .family<PlannerRecurrencePreview, PlannerPreviewQuery>(
      (ref, query) => ref
          .watch(plannerRecurrenceRepositoryProvider)
          .preview(query.series, query.from, query.month),
      retry: (_, _) => null,
    );

bool _sameActivity(PlannerActivityDraft first, PlannerActivityDraft second) =>
    first.title == second.title &&
    first.categoryKey == second.categoryKey &&
    first.duration == second.duration &&
    _sameStart(first.start, second.start);

bool _sameStart(PlannerStart first, PlannerStart second) {
  if (first.date != second.date) return false;
  return switch (first) {
    PlannerFixedStart(:final minuteOfDay) =>
      second is PlannerFixedStart && second.minuteOfDay == minuteOfDay,
    PlannerPrayerStart(:final prayer, :final offset) =>
      second is PlannerPrayerStart &&
          second.prayer == prayer &&
          second.offset == offset,
  };
}

int _startHash(PlannerStart start) => switch (start) {
  PlannerFixedStart(:final minuteOfDay) => Object.hash(start.date, minuteOfDay),
  PlannerPrayerStart(:final prayer, :final offset) => Object.hash(
    start.date,
    prayer,
    offset,
  ),
};

bool _sameSet(Set<int> first, Set<int> second) =>
    first.length == second.length && first.containsAll(second);
