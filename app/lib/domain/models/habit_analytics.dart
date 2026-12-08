enum HabitDayState { unscheduled, missed, completed }

enum AnalyticsPeriod {
  week(7),
  month(30),
  quarter(90);

  const AnalyticsPeriod(this.days);
  final int days;
}

typedef AnalyticsRange = ({DateTime start, DateTime end});
typedef HabitSummary = ({
  int seriesId,
  String title,
  Map<DateTime, HabitDayState> days,
  double completionPercent,
  int currentStreak,
  int bestStreak,
});
typedef ActivityTotals = ({
  AnalyticsRange range,
  int completedCount,
  Duration duration,
  Duration dailyAverage,
  Map<String, Duration> durationByCategory,
});
typedef HabitAnalyticsSnapshot = ({
  AnalyticsRange habitRange,
  AnalyticsRange streakRange,
  List<HabitSummary> habits,
  double? completionPercent,
  ActivityTotals current,
  ActivityTotals? previous,
  Map<String, Duration>? categoryChanges,
});
