import 'package:vasl/data/services/habit_analytics.dart';
import 'package:vasl/domain/models/habit_analytics.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';

class FakeHabitAnalytics implements HabitAnalytics {
  FakeHabitAnalytics({
    required this.snapshots,
    Map<PlannerOccurrenceKey, bool> completions = const {},
  }) : completions = Map.of(completions);

  final Map<(DateTime, AnalyticsPeriod), HabitAnalyticsSnapshot> snapshots;
  final Map<PlannerOccurrenceKey, bool> completions;

  @override
  Future<HabitAnalyticsSnapshot> load(
    DateTime lastClosedDate,
    AnalyticsPeriod period,
  ) async =>
      snapshots[(lastClosedDate, period)] ??
      (throw StateError('No analytics fixture for this date and period'));

  @override
  Future<void> setCompleted(PlannerOccurrenceKey key, bool completed) async {
    if (!completions.containsKey(key)) {
      throw StateError('No occurrence for this key');
    }
    completions[key] = completed;
  }
}
