import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/planner_activity.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../prayer/widgets/prayer_time_labels.dart';
import '../view_models/habit_analytics_date.dart';
import '../view_models/planner_activity_detail_view_model.dart';
import 'add_planner_activity_screen.dart';
import 'habit_life_area.dart';

class PlannerActivityDetailScreen extends ConsumerWidget {
  const PlannerActivityDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(plannerActivityDetailProvider(id));
    final action = ref.watch(plannerActivityActionProvider(id));
    return PopScope(
      canPop: !action.isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.plannerActivityDetails, maxLines: 2),
          toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            children: detail.when(
              loading: () => [
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.plannerTimelineLoading),
                ),
              ],
              error: (_, _) => [
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.plannerActivityLoadError),
                ),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(plannerActivityDetailProvider(id)),
                  child: Text(l10n.habitCalendarRetry),
                ),
              ],
              data: (value) => value == null
                  ? [
                      Semantics(
                        liveRegion: true,
                        child: Text(l10n.plannerActivityMissing),
                      ),
                    ]
                  : _details(context, ref, value, action),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _details(
    BuildContext context,
    WidgetRef ref,
    PlannerActivityDetail value,
    AsyncValue<void> state,
  ) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final draft = value.activity.draft;
    final completed = value.activity.completedStart != null;
    final actions = ref.read(plannerActivityActionProvider(id).notifier);
    final enabled = !state.isLoading;
    final start = value.start;
    final area = HabitLifeArea.fromCategory(draft.categoryKey);
    return [
      Semantics(
        header: true,
        child: Text(
          draft.title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      const SizedBox(height: VaslSpace.s12),
      Text(material.formatFullDate(draft.start.date)),
      Text(switch (draft.start) {
        PlannerFixedStart() => l10n.plannerFixedTime,
        PlannerPrayerStart(:final prayer, :final offset) =>
          l10n.plannerPrayerOffsetValue(
            prayerName(l10n, prayer),
            offset.inMinutes,
          ),
      }),
      Text(
        start == null
            ? l10n.plannerActivityNoStart
            : material.formatTimeOfDay(
                TimeOfDay.fromDateTime(habitCivilTime(start, value.city)),
                alwaysUse24HourFormat: true,
              ),
      ),
      Text(l10n.habitAnalysisMinutes('${draft.duration.inMinutes}')),
      Text(area?.label(l10n) ?? l10n.plannerTimelineOtherArea),
      const SizedBox(height: VaslSpace.s12),
      Semantics(
        liveRegion: true,
        child: Text(
          completed
              ? l10n.plannerActivityCompleted
              : l10n.plannerActivityPending,
        ),
      ),
      const SizedBox(height: VaslSpace.s16),
      if (state.hasError)
        Semantics(
          liveRegion: true,
          child: Text(l10n.plannerActivityActionError),
        ),
      FilledButton(
        key: Key(
          completed ? 'planner-reopen-activity' : 'planner-complete-activity',
        ),
        onPressed: enabled && (completed || start != null)
            ? () => actions.setCompleted(!completed)
            : null,
        child: Text(
          completed ? l10n.plannerReopenActivity : l10n.plannerCompleteActivity,
        ),
      ),
      OutlinedButton(
        key: const Key('planner-edit-activity'),
        onPressed: enabled
            ? () async {
                final saved = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) =>
                        AddPlannerActivityScreen(activity: value.activity),
                  ),
                );
                if (context.mounted && saved == true) {
                  ref.invalidate(plannerActivityDetailProvider(id));
                }
              }
            : null,
        child: Text(l10n.plannerEditActivity),
      ),
      TextButton(
        key: const Key('planner-remove-activity'),
        onPressed: enabled ? () => _remove(context, actions) : null,
        child: Text(l10n.plannerRemoveActivity),
      ),
    ];
  }

  Future<void> _remove(
    BuildContext context,
    PlannerActivityAction actions,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.plannerRemoveActivity),
        content: Text(l10n.plannerRemoveConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('planner-confirm-remove'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.plannerRemoveActivity),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final removed = await actions.remove();
    if (removed && context.mounted) Navigator.pop(context);
  }
}
