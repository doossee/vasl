import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/habit_analytics.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import 'habit_analytics_date.dart';

final habitAnalysisPeriodProvider =
    NotifierProvider.autoDispose<HabitAnalysisPeriod, AnalyticsPeriod>(
      HabitAnalysisPeriod.new,
    );

class HabitAnalysisPeriod extends Notifier<AnalyticsPeriod> {
  @override
  AnalyticsPeriod build() => AnalyticsPeriod.week;

  void select(AnalyticsPeriod period) => state = period;
}

final habitAnalysisViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      HabitAnalysisViewModel,
      HabitAnalyticsSnapshot
    >(HabitAnalysisViewModel.new, retry: (_, _) => null);

class HabitAnalysisViewModel extends AsyncNotifier<HabitAnalyticsSnapshot> {
  @override
  Future<HabitAnalyticsSnapshot> build() async {
    final period = ref.watch(habitAnalysisPeriodProvider);
    final analytics = ref.watch(habitAnalyticsProvider);
    final lastClosedDate = await lastClosedHabitDate(ref);
    return analytics.load(lastClosedDate, period);
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}
