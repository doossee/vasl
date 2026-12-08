import 'package:vasl/data/services/planner_timeline.dart';
import 'package:vasl/domain/models/planner_activity.dart';

class FakePlannerTimeline implements PlannerTimeline {
  FakePlannerTimeline({
    this.todayDate,
    Map<DateTime, PlannerDay> days = const {},
    Map<int, DateTime> starts = const {},
  }) : _days = Map.unmodifiable(days),
       _starts = Map.unmodifiable(starts);

  final DateTime? todayDate;
  final Map<DateTime, PlannerDay> _days;
  final Map<int, DateTime> _starts;

  @override
  Future<DateTime?> today() async => todayDate;

  @override
  Future<PlannerDay?> load(DateTime openingCivilDate) async =>
      _days[openingCivilDate];

  @override
  Future<DateTime?> resolveStart(PlannerActivity activity) async =>
      activity.completedStart ?? _starts[activity.id];
}
