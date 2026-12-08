import '../../domain/models/habit_analytics.dart';
import '../../domain/models/habit_analytics_calculator.dart';
import '../../domain/models/planner_recurrence.dart';
import '../../domain/models/planner_schedule.dart';
import '../repositories/planner_recurrence_repository_local.dart';
import '../repositories/planner_repository.dart';
import 'habit_analytics.dart';

class LocalHabitAnalytics implements HabitAnalytics {
  const LocalHabitAnalytics(this._planner, this._schedules);

  final PlannerRepository _planner;
  final PlannerScheduleStore _schedules;

  @override
  Future<HabitAnalyticsSnapshot> load(
    DateTime lastClosedDate,
    AnalyticsPeriod period,
  ) async {
    requireRecurrenceDate(lastClosedDate);
    final calculator = HabitAnalyticsCalculator(lastClosedDate, period);
    final schedules = await _schedules.read();
    final activities = await _planner.startingOnDates(
      calculator.previousRange.start,
      calculator.currentRange.end,
    );
    return calculator.calculate(schedules, activities);
  }

  @override
  Future<void> setCompleted(PlannerOccurrenceKey key, bool completed) {
    requireRecurrenceDate(key.date);
    return _schedules.change(
      key.seriesId,
      (schedule) => schedule.setCompleted(key.date, completed),
    );
  }
}
