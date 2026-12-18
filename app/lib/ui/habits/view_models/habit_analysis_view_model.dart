import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/habit_analytics.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import 'habit_analytics_date.dart';

final habitAnalysisViewModelProvider =
    AsyncNotifierProvider.autoDispose<HabitAnalysisViewModel, ActivityTotals>(
      HabitAnalysisViewModel.new,
      retry: (_, _) => null,
    );

class HabitAnalysisViewModel extends AsyncNotifier<ActivityTotals> {
  @override
  Future<ActivityTotals> build() async {
    final analytics = ref.watch(habitAnalyticsProvider);
    final lastClosedDate = await lastClosedHabitDate(ref);
    final snapshot = await analytics.load(lastClosedDate, AnalyticsPeriod.week);
    return snapshot.current;
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}
