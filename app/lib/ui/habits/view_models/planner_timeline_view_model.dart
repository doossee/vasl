import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/prayer_city.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import 'habit_analytics_date.dart';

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
  DateTime? _todayClosing;

  @override
  Future<PlannerTimelineSnapshot> build() async {
    final selected = ref.watch(plannerDateSelectionProvider);
    final timeline = ref.watch(plannerTimelineProvider);
    final clock = ref.watch(clockProvider);
    final cityFuture = ref.watch(prayerCityProvider.future);
    final closing = selected == null ? _todayClosing : null;
    // The previous interval timer is disposed on refresh. Keep watching its
    // closing boundary while the replacement query is pending.
    Timer? pendingExpiry;
    if (closing != null && clock().isBefore(closing)) {
      pendingExpiry = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!clock().isBefore(closing)) {
          ref.invalidateSelf(asReload: true);
        }
      });
      ref.onDispose(pendingExpiry.cancel);
    }
    final current = ref;
    final PrayerCity? city;
    final DateTime? date;
    final PlannerDay? day;
    try {
      city = await cityFuture;
      date = selected ?? await timeline.today();
      day = date == null ? null : await timeline.load(date);
    } finally {
      pendingExpiry?.cancel();
    }
    if (current.mounted &&
        pendingExpiry != null &&
        !clock().isBefore(closing!)) {
      // The query can finish between clock ticks. Discard it before it can
      // restore the previous date, and recompute Today from the service.
      current.invalidateSelf(asReload: true);
      return (date: null, day: null, city: city);
    }
    if (current.mounted) {
      _todayClosing = selected == null ? day?.intervals.lastOrNull?.end : null;
    }
    if (current.mounted && day != null && day.intervals.isNotEmpty) {
      final loaded = day;
      final interval = loaded.activeInterval;
      final timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final now = clock();
        final insideDay = _containsInstant(loaded, now);
        final intervalChanged = interval == null
            ? insideDay || selected == null
            : now.isBefore(interval.start) || !now.isBefore(interval.end);
        if (intervalChanged) ref.invalidateSelf();
      });
      ref.onDispose(timer.cancel);
    }
    return (date: date, day: day, city: city);
  }

  DateTime fallbackPickerMonth() {
    final city = ref.read(prayerCityProvider).value;
    final civil = habitCivilTime(ref.read(clockProvider)(), city);
    return DateTime.utc(civil.year, civil.month);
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
