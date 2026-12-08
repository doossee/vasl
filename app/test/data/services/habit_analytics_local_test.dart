import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/domain/models/habit_analytics.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';

import 'habit_analytics_contract.dart';

DateTime december(int day) => DateTime.utc(2026, 12, day);

PlannerActivityDraft activity(int day, int minutes) => (
  title: 'Reflection',
  categoryKey: 'spiritual',
  duration: Duration(minutes: minutes),
  start: PlannerFixedStart(date: december(day), minuteOfDay: 540),
);

void main() {
  late File file;
  late AppDatabase database;
  late ProviderContainer container;

  void connect() {
    database = AppDatabase(NativeDatabase(file));
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
  }

  Future<void> close() async {
    container.dispose();
    await database.close();
  }

  setUp(() async {
    final folder = await Directory.systemTemp.createTemp('vasl_analytics_');
    file = File.fromUri(folder.uri.resolve('analytics.sqlite'));
    addTearDown(() => folder.delete(recursive: true));
    connect();
    addTearDown(close);
  });

  test('zero scheduled days gives an absent percentage', () async {
    final result = await container
        .read(habitAnalyticsProvider)
        .load(december(4), AnalyticsPeriod.week);
    expect(result.habits, isEmpty);
    expect(result.completionPercent, isNull);
  });

  test(
    'unscheduled days preserve streaks and corrections survive reopen',
    () async {
      final recurrence = container.read(plannerRecurrenceRepositoryProvider);
      final id = await recurrence.create((
        activity: activity(1, 14),
        repeat: PlannerRepeat.custom({DateTime.tuesday, DateTime.thursday}),
      ));
      var analytics = container.read(habitAnalyticsProvider);
      final first = (seriesId: id, date: december(1));
      final second = (seriesId: id, date: december(3));
      await analytics.setCompleted(first, true);
      await analytics.setCompleted(second, true);

      final result = await analytics.load(december(4), AnalyticsPeriod.week);
      final habit = result.habits.single;
      expect(habit.days, hasLength(60));
      expect(result.streakRange.start, DateTime.utc(2026, 9, 6));
      expect(habit.days[december(1)], HabitDayState.completed);
      expect(habit.days[december(2)], HabitDayState.unscheduled);
      expect(habit.days[december(3)], HabitDayState.completed);
      expect(habit.days[december(4)], HabitDayState.unscheduled);
      expect(habit.currentStreak, 2);
      expect(habit.bestStreak, 2);
      expect(habit.completionPercent, 100);
      expect(result.completionPercent, 100);
      expect(result.current.completedCount, 2);

      await recurrence.editFrom(id, (
        activity: activity(8, 20),
        repeat: PlannerRepeat.daily,
      ));
      await analytics.setCompleted(second, false);
      await analytics.setCompleted(second, false);
      await expectLater(
        analytics.setCompleted((seriesId: id, date: december(2)), true),
        throwsStateError,
      );

      await close();
      connect();
      analytics = container.read(habitAnalyticsProvider);
      final corrected = await analytics.load(december(4), AnalyticsPeriod.week);
      expect(
        corrected.habits.single.days[december(1)],
        HabitDayState.completed,
      );
      expect(corrected.habits.single.days[december(3)], HabitDayState.missed);
      expect(corrected.habits.single.currentStreak, 0);
      expect(corrected.habits.single.bestStreak, 1);
      expect(corrected.habits.single.completionPercent, 50);
      expect(corrected.completionPercent, 50);
      expect(corrected.current.duration, const Duration(minutes: 14));
    },
  );

  test('first and second weeks compare completed duration', () async {
    final planner = container.read(plannerRepositoryProvider);
    final analytics = container.read(habitAnalyticsProvider);
    final first = await planner.create(activity(4, 14));
    await planner.setCompletedStart(first.id, december(4));

    final initial = await checkFirstWeek(analytics);

    final second = await planner.create(activity(11, 21));
    await planner.setCompletedStart(second.id, december(11));
    final later = await analytics.load(december(11), AnalyticsPeriod.week);
    expect(later.previous?.range, initial.current.range);
    expect(later.current.completedCount, 1);
    expect(later.current.dailyAverage, const Duration(minutes: 3));
    expect(later.categoryChanges, {'spiritual': const Duration(minutes: 7)});
  });

  test('legacy planner rows normalize to scheduled with no completions', () async {
    await database
        .into(database.plannerSeries)
        .insert(
          PlannerSeriesCompanion.insert(
            scheduleJson:
                '{"segments":[{"activity":{"title":"Reading",'
                '"category":"educational","durationUs":1200000000,'
                '"dateMs":${december(1).millisecondsSinceEpoch},"minute":540},"repeat":"weekly"}],'
                '"overrides":[]}',
          ),
        );
    final analytics = container.read(habitAnalyticsProvider);
    final result = await analytics.load(december(8), AnalyticsPeriod.week);
    expect(result.habits.single.days[december(1)], HabitDayState.missed);
    expect(result.previous?.completedCount, 0);
    expect(result.categoryChanges, isEmpty);
  });

  test('closed periods of 30 or 90 days exclude the next day', () async {
    final planner = container.read(plannerRepositoryProvider);
    final activityAfterRange = await planner.create(activity(5, 20));
    await planner.setCompletedStart(activityAfterRange.id, december(5));

    final analytics = container.read(habitAnalyticsProvider);
    for (final period in [AnalyticsPeriod.month, AnalyticsPeriod.quarter]) {
      final result = await analytics.load(december(4), period);
      expect(result.current.range.end, december(5));
      expect(
        result.current.range.end.difference(result.current.range.start).inDays,
        period.days,
      );
      expect(result.current.completedCount, 0);
    }
  });
}
