import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/prayer_city.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../prayer/widgets/prayer_time_labels.dart';
import '../view_models/habit_analytics_date.dart';
import '../view_models/planner_timeline_view_model.dart';
import 'add_planner_activity_screen.dart';
import 'habit_life_area.dart';
import 'planner_activity_detail_screen.dart';

class PlannerTimelineScreen extends ConsumerWidget {
  const PlannerTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(plannerTimelineViewModelProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plannerTimelineTitle, maxLines: 2),
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: state.when(
            data: (snapshot) => snapshot == null
                ? [
                    Semantics(
                      liveRegion: true,
                      child: Text(l10n.plannerTimelineUnavailable),
                    ),
                    _Retry(
                      onPressed: ref
                          .read(plannerTimelineViewModelProvider.notifier)
                          .retry,
                    ),
                  ]
                : _dayWidgets(context, snapshot.day, snapshot.city, ref),
            loading: () => [
              Semantics(
                liveRegion: true,
                child: Text(l10n.plannerTimelineLoading),
              ),
            ],
            error: (_, _) => [
              Semantics(
                liveRegion: true,
                child: Text(l10n.plannerTimelineError),
              ),
              _Retry(
                onPressed: ref
                    .read(plannerTimelineViewModelProvider.notifier)
                    .retry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton(
      onPressed: onPressed,
      child: Text(AppLocalizations.of(context).habitCalendarRetry),
    ),
  );
}

List<Widget> _dayWidgets(
  BuildContext context,
  PlannerDay day,
  PrayerCity? city,
  WidgetRef ref,
) {
  final l10n = AppLocalizations.of(context);
  final material = MaterialLocalizations.of(context);
  final theme = Theme.of(context).textTheme;
  String time(DateTime instant) => material.formatTimeOfDay(
    TimeOfDay.fromDateTime(habitCivilTime(instant, city)),
    alwaysUse24HourFormat: true,
  );

  Future<void> showDetail(int id) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => PlannerActivityDetailScreen(id: id)),
    );
    if (context.mounted) ref.invalidate(plannerTimelineViewModelProvider);
  }

  Future<void> quickAdd(PlannerInterval interval) async {
    final local = habitCivilTime(interval.start, city);
    final start = PlannerPrayerStart(
      date: DateTime.utc(local.year, local.month, local.day),
      prayer: interval.prayer,
      offset: Duration.zero,
    );
    var title = '';
    final draftTitle = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _QuickEntrySheet(
        label: l10n.plannerQuickAdd(prayerName(l10n, interval.prayer)),
        onTitleChanged: (value) => title = value,
        onDetails: () => Navigator.of(context).pop(title),
      ),
    );
    if (!context.mounted || draftTitle == null) return;
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddPlannerActivityScreen(
          quickDraft: (title: draftTitle, start: start),
        ),
      ),
    );
    if (context.mounted && added == true) {
      ref.invalidate(plannerTimelineViewModelProvider);
    }
  }

  return [
    Text(
      material.formatFullDate(day.date),
      key: const Key('planner-opening-date'),
      style: theme.titleLarge,
    ),
    if (day.activities.isEmpty && day.unresolved.isEmpty) ...[
      const SizedBox(height: VaslSpace.s8),
      Text(l10n.plannerTimelineEmpty),
    ],
    const SizedBox(height: VaslSpace.s8),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton(
        key: const Key('planner-add-activity'),
        onPressed: () async {
          final added = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => const AddPlannerActivityScreen(allowPrayer: true),
            ),
          );
          if (context.mounted && added == true) {
            ref.invalidate(plannerTimelineViewModelProvider);
          }
        },
        child: Text(l10n.activityAdd),
      ),
    ),
    for (final interval in day.intervals) ...[
      const SizedBox(height: VaslSpace.s16),
      Column(
        key: ValueKey('planner-interval-${interval.prayer.name}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            key: interval == day.activeInterval
                ? const Key('planner-active-interval')
                : null,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  prayerName(l10n, interval.prayer),
                  style: theme.titleMedium,
                ),
              ),
              Text(time(interval.start)),
              if (interval == day.activeInterval)
                Semantics(
                  container: true,
                  excludeSemantics: true,
                  label: l10n.plannerTimelineCurrent,
                  liveRegion: true,
                  child: Text(l10n.plannerTimelineCurrent),
                ),
            ],
          ),
          const SizedBox(height: VaslSpace.s8),
          TextButton(
            key: ValueKey('planner-quick-add-${interval.prayer.name}'),
            onPressed: () => quickAdd(interval),
            child: Text(
              l10n.plannerQuickAdd(prayerName(l10n, interval.prayer)),
            ),
          ),
          for (final (:activity, :start) in day.activities)
            if (!start.isBefore(interval.start) && start.isBefore(interval.end))
              _Activity(
                activity: activity,
                time: time(start),
                onTap: () => showDetail(activity.id),
              ),
        ],
      ),
      const Divider(),
    ],
    if (day.unresolved.isNotEmpty) ...[
      const SizedBox(height: VaslSpace.s16),
      Semantics(
        header: true,
        child: Text(l10n.plannerTimelineUnresolved, style: theme.titleMedium),
      ),
      for (final activity in day.unresolved)
        _Activity(activity: activity, onTap: () => showDetail(activity.id)),
    ],
  ];
}

class _QuickEntrySheet extends StatelessWidget {
  const _QuickEntrySheet({
    required this.label,
    required this.onTitleChanged,
    required this.onDetails,
  });

  final String label;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: VaslSpace.s16),
              TextField(
                key: const Key('planner-quick-title'),
                decoration: InputDecoration(labelText: l10n.activityName),
                onChanged: onTitleChanged,
              ),
              const SizedBox(height: VaslSpace.s16),
              FilledButton(
                key: const Key('planner-quick-details'),
                onPressed: onDetails,
                child: Text(l10n.plannerQuickDetails),
              ),
              const SizedBox(height: VaslSpace.s8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.activity, required this.onTap, this.time});

  final PlannerActivity activity;
  final VoidCallback onTap;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = activity.draft;
    final area = HabitLifeArea.fromCategory(draft.categoryKey);
    final minutes = NumberFormat.decimalPattern(l10n.localeName)
        .format(draft.duration.inMinutes);
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: VaslColors.of(context).muted);
    return Padding(
      padding: const EdgeInsets.only(top: VaslSpace.s8),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(draft.title, style: Theme.of(context).textTheme.titleSmall),
            Wrap(
              spacing: VaslSpace.s12,
              children: [
                if (time case final value?) Text(value, style: muted),
                Text(l10n.habitAnalysisMinutes(minutes), style: muted),
                Text(
                  area?.label(l10n) ?? l10n.plannerTimelineOtherArea,
                  style: muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
