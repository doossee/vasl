import '../../domain/models/planner_activity.dart';
import '../../domain/models/planner_recurrence.dart';

abstract interface class PlannerRecurrenceRepository {
  Future<PlannerRecurrencePreview> preview(
    PlannerSeriesDraft draft,
    DateTime from,
    DateTime month,
  );
  Future<int> create(PlannerSeriesDraft draft);
  Future<List<PlannerOccurrence>> occurrences(
    DateTime fromInclusive,
    DateTime untilExclusive,
  );
  Future<void> editOccurrence(
    PlannerOccurrenceKey key,
    PlannerActivityDraft draft,
  );
  Future<void> editFrom(int id, PlannerSeriesDraft draft);

  /// Returns the repeat rule of the segment effective on [key]'s date, or null
  /// when the series or occurrence does not exist.
  Future<PlannerRepeat?> repeatFor(PlannerOccurrenceKey key);
}
