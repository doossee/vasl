import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/prayer_city.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

typedef PlannerTimelineSnapshot = ({
  DateTime? date,
  PlannerDay? day,
  PrayerCity? city,
});

final plannerDateSelectionProvider =
    NotifierProvider.autoDispose<PlannerDateSelection, DateTime?>(
      PlannerDateSelection.new,
    );

class PlannerDateSelection extends Notifier<DateTime?> {
  // A null selection follows the timeline service's Maghrib-based Today.
  @override
  DateTime? build() => null;

  void select(DateTime? date) => state = date;
}

final plannerTimelineViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      PlannerTimelineViewModel,
      PlannerTimelineSnapshot
    >(PlannerTimelineViewModel.new, retry: (_, _) => null);

class PlannerTimelineViewModel extends AsyncNotifier<PlannerTimelineSnapshot> {
  @override
  Future<PlannerTimelineSnapshot> build() async {
    final selected = ref.watch(plannerDateSelectionProvider);
    final timeline = ref.watch(plannerTimelineProvider);
    final clock = ref.watch(clockProvider);
    final city = await ref.watch(prayerCityProvider.future);
    final date = selected ?? await timeline.today();
    final day = date == null ? null : await timeline.load(date);
    if (ref.mounted && day != null && day.intervals.isNotEmpty) {
      final interval = day.activeInterval;
      final timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final now = clock();
        final insideDay = _containsInstant(day, now);
        final intervalChanged = interval == null
            ? insideDay || selected == null
            : now.isBefore(interval.start) || !now.isBefore(interval.end);
        if (intervalChanged) ref.invalidateSelf();
      });
      ref.onDispose(timer.cancel);
    }
    return (date: date, day: day, city: city);
  }

  bool canKeepRows(PlannerTimelineSnapshot? previous, DateTime? selected) {
    final day = previous?.day;
    if (day == null) return false;
    // While Today is loading, the old opening date is still effective only
    // inside its half-open Maghrib-to-Maghrib range.
    return selected != null
        ? selected == day.date
        : _containsInstant(day, ref.read(clockProvider)());
  }

  void retry() {
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
    }
    ref.invalidateSelf();
  }
}

bool _containsInstant(PlannerDay day, DateTime instant) =>
    day.intervals.isNotEmpty &&
    !instant.isBefore(day.intervals.first.start) &&
    instant.isBefore(day.intervals.last.end);
