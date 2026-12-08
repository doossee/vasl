import '../../domain/models/planner_recurrence.dart';

typedef PlannerTimedOccurrence = ({
  PlannerOccurrence occurrence,
  DateTime start,
});
typedef PlannerRecurringDay = ({
  List<PlannerTimedOccurrence> timed,
  List<PlannerOccurrence> unresolved,
});

abstract interface class PlannerRecurrenceDay {
  Future<PlannerRecurringDay?> load(DateTime openingCivilDate);
}
