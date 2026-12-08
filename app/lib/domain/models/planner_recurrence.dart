import 'planner_activity.dart';

enum PlannerRepeatKind { daily, weekdays, weekly, monthly, custom }

final class PlannerRepeat {
  const PlannerRepeat._(this.kind, [this.weekdaysSelected = const {}]);

  static const daily = PlannerRepeat._(PlannerRepeatKind.daily);
  static const weekdays = PlannerRepeat._(PlannerRepeatKind.weekdays);
  static const weekly = PlannerRepeat._(PlannerRepeatKind.weekly);
  static const monthly = PlannerRepeat._(PlannerRepeatKind.monthly);

  factory PlannerRepeat.custom(Set<int> weekdays) {
    if (weekdays.isEmpty) {
      throw ArgumentError.value(
        weekdays,
        'weekdays',
        'Select at least one day',
      );
    }
    for (final day in weekdays) {
      RangeError.checkValueInInterval(day, DateTime.monday, DateTime.sunday);
    }
    return PlannerRepeat._(
      PlannerRepeatKind.custom,
      Set.unmodifiable(weekdays),
    );
  }

  final PlannerRepeatKind kind;
  final Set<int> weekdaysSelected;
}

typedef PlannerSeriesDraft = ({
  PlannerActivityDraft activity,
  PlannerRepeat repeat,
});

typedef PlannerOccurrenceKey = ({int seriesId, DateTime date});
typedef PlannerOccurrence = ({
  PlannerOccurrenceKey key,
  PlannerActivityDraft draft,
});
typedef PlannerRecurrencePreview = ({
  PlannerStart next,
  int countInMonth,
  Duration duration,
});
