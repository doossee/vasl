import '../../domain/models/habit_analytics.dart';
import '../../domain/models/planner_recurrence.dart';

abstract interface class HabitAnalytics {
  Future<HabitAnalyticsSnapshot> load(
    DateTime lastClosedDate,
    AnalyticsPeriod period,
  );
  Future<void> setCompleted(PlannerOccurrenceKey key, bool completed);
}
