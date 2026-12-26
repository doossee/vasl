import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/planner_recurrence_day.dart';
import '../../../data/services/planner_timeline.dart';
import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/planner_recurrence.dart';
import '../../../domain/models/prayer_city.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../prayer/widgets/prayer_time_labels.dart';
import '../view_models/add_planner_activity_view_model.dart';
import '../view_models/habit_analytics_date.dart';
import '../view_models/planner_timeline_view_model.dart';
import 'add_planner_activity_screen.dart';
import 'habit_life_area.dart';
import 'planner_activity_detail_screen.dart';
import 'planner_calendar_labels.dart';
import 'planner_month_picker.dart';

class PlannerTimelineScreen extends ConsumerWidget {
  const PlannerTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(plannerTimelineViewModelProvider);
    final selected = ref.watch(plannerDateSelectionProvider);
    final keepRows =
        state.isRefreshing &&
        ref
            .read(plannerTimelineViewModelProvider.notifier)
            .canKeepRows(state.value, selected);
    final date =
        selected ?? (keepRows ? state.value : state.asData?.value)?.date;

    void selectDate(DateTime? date) {
      ref.read(plannerDateSelectionProvider.notifier).select(date);
      if (date == selected) ref.invalidate(plannerTimelineViewModelProvider);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plannerTimelineTitle, maxLines: 2),
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        actions: [
          Tooltip(
            message: l10n.plannerBrowseDates,
            excludeFromSemantics: true,
            child: Semantics(
              label: l10n.plannerBrowseDates,
              child: IconButton(
                key: const Key('planner-browse-dates'),
                icon: const Icon(Icons.calendar_month_outlined),
                onPressed: () async {
                  final initialMonth =
                      date ??
                      ref
                          .read(plannerTimelineViewModelProvider.notifier)
                          .fallbackPickerMonth();
                  final choice = await Navigator.of(context)
                      .push<PlannerMonthChoice>(
                        MaterialPageRoute(
                          builder: (_) => PlannerMonthPicker(
                            initialMonth: initialMonth,
                            selected: date,
                          ),
                        ),
                      );
                  if (context.mounted && choice != null) {
                    selectDate(choice.date);
                  }
                },
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            if (date != null)
              Text(
                plannerFullDateLabel(context, date),
                key: const Key('planner-opening-date'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            if (selected != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('planner-return-today'),
                  onPressed: () => selectDate(null),
                  child: Text(l10n.prayerToday),
                ),
              ),
            ...state.when(
              data: (snapshot) => switch (snapshot.day) {
                null => [
                  Semantics(
                    liveRegion: true,
                    child: Text(l10n.plannerTimelineUnavailable),
                  ),
                  _Retry(
                    onPressed: ref
                        .read(plannerTimelineViewModelProvider.notifier)
                        .retry,
                  ),
                ],
                final day => _dayWidgets(
                  context,
                  day,
                  snapshot.city,
                  ref,
                  browsedDate: selected,
                  recurring: snapshot.recurring,
                ),
              },
              skipLoadingOnRefresh: keepRows,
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
          ],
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
  WidgetRef ref, {
  required DateTime? browsedDate,
  PlannerRecurringDay? recurring,
}) {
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

  Future<void> editRecurring(PlannerOccurrence occurrence) async {
    final scope = await showDialog<PlannerRecurringEditScope>(
      context: context,
      builder: (dialog) {
        final dialogL10n = AppLocalizations.of(dialog);
        return AlertDialog(
          scrollable: true,
          title: Text(dialogL10n.plannerEditRecurringTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(dialogL10n.plannerEditRecurringExplain),
              const SizedBox(height: VaslSpace.s8),
              TextButton(
                key: const Key('planner-edit-occurrence-only'),
                onPressed: () =>
                    Navigator.of(dialog)
                        .pop(PlannerRecurringEditScope.occurrence),
                child: Text(dialogL10n.plannerEditOccurrenceOnly),
              ),
              TextButton(
                key: const Key('planner-edit-occurrence-future'),
                onPressed: () =>
                    Navigator.of(dialog).pop(PlannerRecurringEditScope.future),
                child: Text(dialogL10n.plannerEditOccurrenceAndFuture),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: Text(dialogL10n.cancel),
            ),
          ],
        );
      },
    );
    if (scope == null || !context.mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AddPlannerActivityScreen(occurrence: occurrence, editScope: scope),
      ),
    );
    if (context.mounted && saved == true) {
      ref.invalidate(plannerTimelineViewModelProvider);
    }
  }

  final recurringTimed = recurring?.timed ?? const <PlannerTimedOccurrence>[];
  final recurringUnresolved =
      recurring?.unresolved ?? const <PlannerOccurrence>[];
  final hasActivities =
      day.activities.isNotEmpty ||
      day.unresolved.isNotEmpty ||
      recurringTimed.isNotEmpty ||
      recurringUnresolved.isNotEmpty;

  final editorDay = city != null && day.intervals.isNotEmpty
      ? (day: day, city: city)
      : null;

  Future<void> quickAdd(PlannerInterval interval) async {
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
          initialDate: day.date,
          browsedDay: editorDay,
          quickDraft: (title: draftTitle, prayer: interval.prayer),
        ),
      ),
    );
    if (context.mounted && added == true) {
      ref.invalidate(plannerTimelineViewModelProvider);
    }
  }

  return [
    if (!hasActivities) ...[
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
              builder: (_) => AddPlannerActivityScreen(
                allowPrayer: true,
                initialDate: browsedDate,
                browsedDay: browsedDate == null ? null : editorDay,
              ),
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
          _QuickAddButton(
            buttonKey: ValueKey('planner-quick-add-${interval.prayer.name}'),
            label: l10n.plannerQuickAdd(prayerName(l10n, interval.prayer)),
            onPressed: () => quickAdd(interval),
          ),
          for (final row in _intervalRows(
            day,
            recurringTimed,
            interval,
            showDetail,
            editRecurring,
          ))
            _Activity(
              key: ValueKey('planner-row-${row.key}'),
              draft: row.draft,
              time: time(row.start),
              onTap: row.onTap,
            ),
        ],
      ),
      const Divider(),
    ],
    if (day.unresolved.isNotEmpty || recurringUnresolved.isNotEmpty) ...[
      const SizedBox(height: VaslSpace.s16),
      Semantics(
        header: true,
        child: Text(l10n.plannerTimelineUnresolved, style: theme.titleMedium),
      ),
      for (final activity in day.unresolved)
        _Activity(
          key: ValueKey('planner-row-activity-${activity.id}'),
          draft: activity.draft,
          onTap: () => showDetail(activity.id),
        ),
      for (final occurrence in recurringUnresolved)
        _Activity(
          key: ValueKey('planner-row-${_occurrenceKey(occurrence)}'),
          draft: occurrence.draft,
          onTap: () => editRecurring(occurrence),
        ),
    ],
  ];
}

class _QuickAddButton extends StatefulWidget {
  const _QuickAddButton({
    required this.buttonKey,
    required this.label,
    required this.onPressed,
  });

  final Key buttonKey;
  final String label;
  final Future<void> Function() onPressed;

  @override
  State<_QuickAddButton> createState() => _QuickAddButtonState();
}

class _QuickAddButtonState extends State<_QuickAddButton> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    _focus.requestFocus();
    await widget.onPressed();
    if (mounted) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => TextButton(
    key: widget.buttonKey,
    focusNode: _focus,
    onPressed: () => unawaited(_run()),
    child: Text(widget.label),
  );
}

typedef _PlannerRow = ({
  DateTime start,
  String key,
  PlannerActivityDraft draft,
  VoidCallback onTap,
});

String _occurrenceKey(PlannerOccurrence occurrence) =>
    'occurrence-${occurrence.key.seriesId}-'
    '${occurrence.key.date.millisecondsSinceEpoch}';

List<_PlannerRow> _intervalRows(
  PlannerDay day,
  List<PlannerTimedOccurrence> recurringTimed,
  PlannerInterval interval,
  void Function(int) showDetail,
  void Function(PlannerOccurrence) editRecurring,
) {
  bool contains(DateTime start) =>
      !start.isBefore(interval.start) && start.isBefore(interval.end);
  final rows =
      <_PlannerRow>[
        for (final (:activity, :start) in day.activities)
          if (contains(start))
            (
              start: start,
              key: 'activity-${activity.id}',
              draft: activity.draft,
              onTap: () => showDetail(activity.id),
            ),
        for (final (:occurrence, :start) in recurringTimed)
          if (contains(start))
            (
              start: start,
              key: _occurrenceKey(occurrence),
              draft: occurrence.draft,
              onTap: () => editRecurring(occurrence),
            ),
      ]..sort((first, second) {
        final byStart = first.start.compareTo(second.start);
        return byStart != 0 ? byStart : first.key.compareTo(second.key);
      });
  return rows;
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
  const _Activity({
    super.key,
    required this.draft,
    required this.onTap,
    this.time,
  });

  final PlannerActivityDraft draft;
  final VoidCallback onTap;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
