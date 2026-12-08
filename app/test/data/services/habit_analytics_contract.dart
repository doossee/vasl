import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/habit_analytics.dart';
import 'package:vasl/domain/models/habit_analytics.dart';

Future<HabitAnalyticsSnapshot> checkFirstWeek(HabitAnalytics analytics) async {
  final snapshot = await analytics.load(
    DateTime.utc(2026, 12, 4),
    AnalyticsPeriod.week,
  );
  expect(snapshot.current.range, (
    start: DateTime.utc(2026, 11, 28),
    end: DateTime.utc(2026, 12, 5),
  ));
  expect(snapshot.current.completedCount, 1);
  expect(snapshot.current.duration, const Duration(minutes: 14));
  expect(snapshot.current.dailyAverage, const Duration(minutes: 2));
  expect(snapshot.current.durationByCategory, {
    'spiritual': const Duration(minutes: 14),
  });
  expect(snapshot.previous, isNull);
  expect(snapshot.categoryChanges, isNull);
  return snapshot;
}
