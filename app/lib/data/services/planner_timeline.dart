import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

typedef PlannerInterval = ({PrayerTime prayer, DateTime start, DateTime end});

typedef PlannerDay = ({
  DateTime date,
  List<PlannerInterval> intervals,
  PlannerInterval? activeInterval,
  List<({PlannerActivity activity, DateTime start})> activities,
  List<PlannerActivity> unresolved,
});

abstract interface class PlannerTimeline {
  Future<DateTime?> today();
  Future<PlannerDay?> load(DateTime openingCivilDate);
  Future<DateTime?> resolveStart(PlannerActivity activity);
}
