import 'package:vasl/domain/models/planner_activity.dart';

abstract interface class PlannerRepository {
  Future<PlannerActivity> create(PlannerActivityDraft draft);
  Future<PlannerActivity?> find(int id);
  Future<PlannerActivity> update(int id, PlannerActivityDraft draft);

  /// Records the resolved start on completion. Null reopens the activity.
  Future<PlannerActivity> setCompletedStart(int id, DateTime? start);

  Future<void> remove(int id);

  /// Selects by civil date encoded as UTC midnight, or by a completed UTC
  /// instant in [completedWithin]. Both ranges are half-open.
  Future<List<PlannerActivity>> startingOnDates(
    DateTime fromInclusive,
    DateTime untilExclusive, {
    ({DateTime start, DateTime end})? completedWithin,
  });
}
