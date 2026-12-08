import 'package:vasl/data/repositories/planner_recurrence_repository_local.dart';
import 'package:vasl/domain/models/planner_schedule.dart';

class FakePlannerRecurrenceRepository extends LocalPlannerRecurrenceRepository {
  FakePlannerRecurrenceRepository() : super(_MemoryPlannerScheduleStore());
}

class _MemoryPlannerScheduleStore implements PlannerScheduleStore {
  final _schedules = <int, PlannerSchedule>{};
  int _nextId = 1;

  @override
  Future<int> insert(PlannerSchedule schedule) async {
    final id = _nextId++;
    _schedules[id] = schedule;
    return id;
  }

  @override
  Future<Map<int, PlannerSchedule>> read() async =>
      Map.unmodifiable(_schedules);

  @override
  Future<void> change(
    int id,
    PlannerSchedule Function(PlannerSchedule) edit,
  ) async {
    final schedule = _schedules[id];
    if (schedule == null) throw StateError('Planner series $id does not exist');
    _schedules[id] = edit(schedule);
  }
}
