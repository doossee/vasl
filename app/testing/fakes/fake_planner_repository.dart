import 'package:vasl/data/repositories/planner_repository.dart';
import 'package:vasl/domain/models/planner_activity.dart';

class FakePlannerRepository implements PlannerRepository {
  final _activities = <int, PlannerActivity>{};
  var _nextId = 1;

  @override
  Future<PlannerActivity> create(PlannerActivityDraft draft) async {
    validatePlannerDraft(draft);
    final id = _nextId++;
    return _activities[id] = (id: id, draft: draft, completedStart: null);
  }

  @override
  Future<PlannerActivity?> find(int id) async => _activities[id];

  @override
  Future<PlannerActivity> update(int id, PlannerActivityDraft draft) async {
    validatePlannerDraft(draft);
    final activity = _require(id);
    return _activities[id] = (
      id: id,
      draft: draft,
      completedStart: activity.completedStart,
    );
  }

  @override
  Future<PlannerActivity> setCompletedStart(int id, DateTime? start) async {
    final activity = _require(id);
    return _activities[id] = (
      id: id,
      draft: activity.draft,
      completedStart: start == null
          ? null
          : activity.completedStart ?? start.toUtc(),
    );
  }

  @override
  Future<void> remove(int id) async {
    _activities.remove(id);
  }

  @override
  Future<List<PlannerActivity>> startingOnDates(
    DateTime fromInclusive,
    DateTime untilExclusive, {
    ({DateTime start, DateTime end})? completedWithin,
  }) async => [
    for (final activity in _activities.values)
      if (_inRange(activity.draft.start.date, fromInclusive, untilExclusive) ||
          _matchesCompletion(activity.completedStart, completedWithin))
        activity,
  ];

  PlannerActivity _require(int id) =>
      _activities[id] ??
      (throw StateError('Planner activity $id does not exist'));
}

bool _matchesCompletion(
  DateTime? instant,
  ({DateTime start, DateTime end})? bounds,
) =>
    instant != null &&
    bounds != null &&
    _inRange(instant, bounds.start, bounds.end);

bool _inRange(DateTime value, DateTime start, DateTime end) =>
    !value.isBefore(start) && value.isBefore(end);
