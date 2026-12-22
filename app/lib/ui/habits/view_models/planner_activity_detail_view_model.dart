import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/prayer_city.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

typedef PlannerActivityDetail = ({
  PlannerActivity activity,
  DateTime? start,
  PrayerCity? city,
});

final plannerActivityDetailProvider = AsyncNotifierProvider.autoDispose
    .family<PlannerActivityDetailViewModel, PlannerActivityDetail?, int>(
      PlannerActivityDetailViewModel.new,
      retry: (_, _) => null,
    );

class PlannerActivityDetailViewModel
    extends AsyncNotifier<PlannerActivityDetail?> {
  PlannerActivityDetailViewModel(this.id);

  final int id;

  @override
  Future<PlannerActivityDetail?> build() async {
    final repository = ref.watch(plannerRepositoryProvider);
    final timeline = ref.watch(plannerTimelineProvider);
    final city = await ref.watch(prayerCityProvider.future);
    final activity = await repository.find(id);
    if (activity == null) return null;
    return (
      activity: activity,
      start: await timeline.resolveStart(activity),
      city: city,
    );
  }
}

final plannerActivityActionProvider = NotifierProvider.autoDispose
    .family<PlannerActivityAction, AsyncValue<void>, int>(
      PlannerActivityAction.new,
    );

class PlannerActivityAction extends Notifier<AsyncValue<void>> {
  PlannerActivityAction(this.id);

  final int id;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> setCompleted(bool completed) => _run(() async {
    final repository = ref.read(plannerRepositoryProvider);
    if (!completed) {
      await repository.setCompletedStart(id, null);
      return;
    }
    final timeline = ref.read(plannerTimelineProvider);
    final activity = await repository.find(id);
    final start = activity == null
        ? null
        : await timeline.resolveStart(activity);
    if (start == null) throw StateError('Activity has no resolved start');
    await repository.setCompletedStart(id, start);
  });

  Future<bool> remove() =>
      _run(() => ref.read(plannerRepositoryProvider).remove(id));

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (!ref.mounted) return false;
    state = result;
    if (result.hasValue) ref.invalidate(plannerActivityDetailProvider(id));
    return result.hasValue;
  }
}
