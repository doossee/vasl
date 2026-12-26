import 'package:vasl/data/services/planner_recurrence_day.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';

class FakePlannerRecurrenceDay implements PlannerRecurrenceDay {
  FakePlannerRecurrenceDay({Map<DateTime, PlannerRecurringDay> days = const {}})
    : _days = Map.unmodifiable(days);

  final Map<DateTime, PlannerRecurringDay> _days;

  @override
  Future<PlannerRecurringDay?> load(DateTime openingCivilDate) async =>
      _days[openingCivilDate] ??
      (
        timed: const <PlannerTimedOccurrence>[],
        unresolved: const <PlannerOccurrence>[],
      );
}
