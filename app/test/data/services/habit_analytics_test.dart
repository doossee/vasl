import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/habit_analytics.dart';

import '../../../testing/fakes/fake_habit_analytics.dart';

void main() {
  final end = DateTime.utc(2026, 12, 4);
  const period = AnalyticsPeriod.week;
  final key = (seriesId: 1, date: DateTime.utc(2026, 12, 3));
  final range = (
    start: DateTime.utc(2026, 11, 28),
    end: DateTime.utc(2026, 12, 5),
  );

  test(
    'first-week fixture exposes dates, totals and absent comparison',
    () async {
      final totals = (
        range: range,
        completedCount: 1,
        duration: const Duration(minutes: 14),
        dailyAverage: const Duration(minutes: 2),
        durationByCategory: const {'spiritual': Duration(minutes: 14)},
      );
      final fake = FakeHabitAnalytics(
        snapshots: {
          (end, period): (
            habitRange: (start: DateTime.utc(2026, 10, 6), end: range.end),
            streakRange: (start: DateTime.utc(2026, 9, 6), end: range.end),
            habits: const <HabitSummary>[],
            completionPercent: null,
            current: totals,
            previous: null,
            categoryChanges: null,
          ),
        },
      );

      final snapshot = await fake.load(end, period);

      expect(snapshot.habits, isEmpty);
      expect(snapshot.completionPercent, isNull);
      expect(snapshot.current, totals);
      expect(snapshot.previous, isNull);
      expect(snapshot.categoryChanges, isNull);
    },
  );

  test('clearing a fixture completion twice is idempotent', () async {
    final fake = FakeHabitAnalytics(snapshots: {}, completions: {key: true});
    await fake.setCompleted(key, false);
    await fake.setCompleted(key, false);
    expect(fake.completions[key], isFalse);
  });
}
