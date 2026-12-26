import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/planner_recurrence.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import 'habit_analytics_date.dart';

enum PlannerRecurringEditScope { occurrence, future }

final activityEntryDateProvider = FutureProvider.autoDispose<DateTime>((
  ref,
) async {
  final clock = ref.read(clockProvider);
  final city = await ref.read(prayerCityProvider.future);
  final date = habitCivilTime(clock(), city);
  return DateTime.utc(date.year, date.month, date.day);
});

final addPlannerActivityViewModelProvider =
    NotifierProvider.autoDispose<AddPlannerActivityViewModel, AsyncValue<void>>(
      AddPlannerActivityViewModel.new,
    );

class AddPlannerActivityViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> save(PlannerActivityDraft draft, {int? id}) => _run(() async {
    final repository = ref.read(plannerRepositoryProvider);
    if (id == null) {
      await repository.create(draft);
    } else {
      await repository.update(id, draft);
    }
  });

  Future<bool> saveSeries(PlannerSeriesDraft series) =>
      _run(() => ref.read(plannerRecurrenceRepositoryProvider).create(series));

  Future<bool> editOccurrence(
    PlannerOccurrenceKey key,
    PlannerActivityDraft draft,
  ) => _run(
    () => ref
        .read(plannerRecurrenceRepositoryProvider)
        .editOccurrence(key, draft),
  );

  Future<bool> editFrom(int id, PlannerSeriesDraft series) => _run(
    () => ref.read(plannerRecurrenceRepositoryProvider).editFrom(id, series),
  );

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(action);
    if (!ref.mounted) return false;
    state = result;
    return result.hasValue;
  }
}
