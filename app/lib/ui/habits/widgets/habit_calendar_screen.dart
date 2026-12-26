import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/habit_analytics.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/habit_calendar_view_model.dart';
import 'analytics_empty_example.dart';
import 'habit_analysis_screen.dart';
import 'planner_timeline_screen.dart';

class HabitCalendarScreen extends ConsumerWidget {
  const HabitCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final calendar = ref.watch(habitCalendarViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.habitCalendarTitle),
        actions: [
          IconButton(
            key: const Key('open-planner-timeline'),
            tooltip: l10n.plannerTimelineTitle,
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const PlannerTimelineScreen()),
            ),
            icon: Icon(
              Icons.event_note_outlined,
              semanticLabel: l10n.plannerTimelineTitle,
            ),
          ),
          IconButton(
            key: const Key('open-habit-analysis'),
            tooltip: l10n.habitAnalysisTitle,
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const HabitAnalysisScreen()),
            ),
            icon: Icon(
              Icons.insights_outlined,
              semanticLabel: l10n.habitAnalysisTitle,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: calendar.when(
          data: (snapshot) => _Calendar(snapshot: snapshot),
          loading: () => _CalendarMessage(message: l10n.habitCalendarLoading),
          error: (_, _) => _CalendarMessage(
            message: l10n.habitCalendarError,
            action: TextButton(
              onPressed: () =>
                  ref.read(habitCalendarViewModelProvider.notifier).retry(),
              child: Text(l10n.habitCalendarRetry),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarMessage extends StatelessWidget {
  const _CalendarMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(VaslSpace.screenEdge),
    children: [
      Semantics(liveRegion: true, child: Text(message)),
      if (action case final button?) ...[
        const SizedBox(height: VaslSpace.s8),
        Align(alignment: AlignmentDirectional.centerStart, child: button),
      ],
    ],
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.snapshot});

  final HabitAnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final streakRange = snapshot.streakRange;
    final lastClosedDate = streakRange.end.subtract(const Duration(days: 1));
    final dates = _calendarDateFormat(
      l10n.localeName,
      DateFormat.YEAR_ABBR_MONTH_DAY,
    );
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(VaslSpace.screenEdge),
      children: [
        Text(
          l10n.habitCalendarStreakDays(
            streakRange.end.difference(streakRange.start).inDays,
          ),
          style: text.titleSmall,
        ),
        Text(
          l10n.habitCalendarDateRange(
            dates.format(streakRange.start),
            dates.format(lastClosedDate),
          ),
          style: text.bodySmall?.copyWith(color: VaslColors.of(context).muted),
        ),
        const SizedBox(height: VaslSpace.s16),
        _ConsistencySummary(snapshot: snapshot),
        const SizedBox(height: VaslSpace.s16),
        if (snapshot.habits.isEmpty) ...[
          Semantics(liveRegion: true, child: Text(l10n.habitCalendarEmpty)),
          const SizedBox(height: VaslSpace.s8),
          AnalyticsEmptyExample(example: l10n.habitCalendarExample),
        ] else
          ..._history(context),
      ],
    );
  }

  List<Widget> _history(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      Text(
        l10n.habitCalendarGridDays(
          snapshot.habitRange.end.difference(snapshot.habitRange.start).inDays,
        ),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: VaslSpace.s16),
      Wrap(
        spacing: VaslSpace.s16,
        runSpacing: VaslSpace.s8,
        children: [
          for (final state in [
            HabitDayState.completed,
            HabitDayState.missed,
            HabitDayState.unscheduled,
          ])
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DayMark(state: state),
                const SizedBox(width: VaslSpace.s8),
                Flexible(child: Text(_stateLabel(l10n, state))),
              ],
            ),
        ],
      ),
      const SizedBox(height: VaslSpace.s16),
      for (final habit in snapshot.habits) ...[
        const Divider(),
        _HabitRow(key: ValueKey(habit.seriesId), habit: habit),
      ],
    ];
  }
}

class _ConsistencySummary extends StatelessWidget {
  const _ConsistencySummary({required this.snapshot});

  final HabitAnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final longestStreak = snapshot.habits.fold(
      0,
      (longest, habit) => math.max(longest, habit.bestStreak),
    );
    final percent = snapshot.completionPercent;
    final completion = percent == null
        ? l10n.habitConsistencyNoScheduledDays
        : NumberFormat.percentPattern(locale).format(percent / 100);
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        for (final (label, value) in [
          (
            l10n.habitConsistencyLongestStreak,
            l10n.habitConsistencyStreakDays(longestStreak),
          ),
          (l10n.habitConsistencyCompletion, completion),
          (
            l10n.habitConsistencyActiveHabits,
            NumberFormat.decimalPattern(locale).format(snapshot.habits.length),
          ),
        ])
          Semantics(
            container: true,
            excludeSemantics: true,
            label: l10n.habitConsistencyMetricLabel(label, value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: VaslSpace.s4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(label, style: text.bodyMedium)),
                  const SizedBox(width: VaslSpace.s16),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        value,
                        style: text.titleMedium,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({super.key, required this.habit});

  final HabitSummary habit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = habit.days.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final shortDate = DateFormat.Md(l10n.localeName);
    final fullDate = _calendarDateFormat(
      l10n.localeName,
      DateFormat.YEAR_MONTH_WEEKDAY_DAY,
    );
    final cellWidth = MediaQuery.textScalerOf(context).scale(VaslSpace.s48);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: VaslSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(habit.title, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: VaslSpace.s12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              children: [
                for (final MapEntry(key: date, value: state) in days)
                  Semantics(
                    container: true,
                    label: l10n.habitCalendarDayLabel(
                      habit.title,
                      fullDate.format(date),
                      _stateLabel(l10n, state),
                    ),
                    excludeSemantics: true,
                    child: SizedBox(
                      width: cellWidth,
                      child: Column(
                        children: [
                          _DayMark(state: state),
                          const SizedBox(height: VaslSpace.s4),
                          Text(
                            shortDate.format(date),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({required this.state});

  final HabitDayState state;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: VaslSpace.s16,
        child: switch (state) {
          HabitDayState.completed => Icon(
            Icons.check,
            size: VaslSpace.s16,
            color: colors.accent,
          ),
          HabitDayState.missed => Icon(
            Icons.close,
            size: VaslSpace.s16,
            color: colors.error,
          ),
          HabitDayState.unscheduled => DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.muted, width: VaslSize.hairline),
            ),
          ),
        },
      ),
    );
  }
}

String _stateLabel(AppLocalizations l10n, HabitDayState state) =>
    switch (state) {
      HabitDayState.completed => l10n.habitCalendarCompleted,
      HabitDayState.missed => l10n.habitCalendarMissed,
      HabitDayState.unscheduled => l10n.habitCalendarUnscheduled,
    };

DateFormat _calendarDateFormat(String locale, String pattern) => DateFormat(
  DateFormat.localeExists(locale) ? pattern : DateFormat.YEAR_NUM_MONTH_DAY,
  locale,
);
