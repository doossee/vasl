import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../config/dependencies.dart';
import '../../../domain/models/habit_analytics.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

final habitCalendarViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      HabitCalendarViewModel,
      HabitAnalyticsSnapshot
    >(HabitCalendarViewModel.new, retry: (_, _) => null);

class HabitCalendarViewModel extends AsyncNotifier<HabitAnalyticsSnapshot> {
  @override
  Future<HabitAnalyticsSnapshot> build() async {
    final analytics = ref.watch(habitAnalyticsProvider);
    final clock = ref.watch(clockProvider);
    final city = await ref.watch(prayerCityProvider.future);
    final now = clock();
    final local = city == null
        ? now.toLocal()
        : tz.TZDateTime.from(now, prayerTimeZone(city.timeZoneId));
    final lastClosedDate = DateTime.utc(local.year, local.month, local.day - 1);

    return analytics.load(lastClosedDate, AnalyticsPeriod.week);
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}
