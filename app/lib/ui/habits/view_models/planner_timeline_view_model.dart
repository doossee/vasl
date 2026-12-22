import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/prayer_city.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

final plannerTimelineViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      PlannerTimelineViewModel,
      ({PlannerDay day, PrayerCity? city})?
    >(PlannerTimelineViewModel.new, retry: (_, _) => null);

class PlannerTimelineViewModel
    extends AsyncNotifier<({PlannerDay day, PrayerCity? city})?> {
  @override
  Future<({PlannerDay day, PrayerCity? city})?> build() async {
    final timeline = ref.watch(plannerTimelineProvider);
    final clock = ref.watch(clockProvider);
    final city = await ref.watch(prayerCityProvider.future);
    final today = await timeline.today();
    if (today == null) return null;
    final day = await timeline.load(today);
    if (!ref.mounted || day == null) return null;

    final interval = day.activeInterval;
    // A slow load can cross a boundary between today() and load(). Check again
    // shortly in that case, rather than showing a stale day until reopened.
    final timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = clock();
      if (interval == null ||
          now.isBefore(interval.start) ||
          !now.isBefore(interval.end)) {
        ref.invalidateSelf();
      }
    });
    ref.onDispose(timer.cancel);
    return (day: day, city: city);
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}
