import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/habit_analytics.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import 'habit_analytics_date.dart';

final habitCalendarViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      HabitCalendarViewModel,
      HabitAnalyticsSnapshot
    >(HabitCalendarViewModel.new, retry: (_, _) => null);

class HabitCalendarViewModel extends AsyncNotifier<HabitAnalyticsSnapshot> {
  @override
  Future<HabitAnalyticsSnapshot> build() async {
    final analytics = ref.watch(habitAnalyticsProvider);
    final lastClosedDate = await lastClosedHabitDate(ref);

    return analytics.load(lastClosedDate, AnalyticsPeriod.week);
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}
