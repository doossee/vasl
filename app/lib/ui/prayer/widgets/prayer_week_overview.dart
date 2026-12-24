import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/prayer_journal.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/prayer_week_view_model.dart';
import 'prayer_time_labels.dart';

class PrayerWeekOverview extends ConsumerWidget {
  const PrayerWeekOverview({super.key, required this.lastDay});

  final DateTime lastDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final week = ref.watch(prayerWeekProvider(lastDay));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.prayerWeekTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: VaslSpace.s12),
        week.when(
          loading: () => _WeekMessage(l10n.prayerWeekLoading),
          error: (_, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WeekMessage(l10n.prayerWeekLoadError, error: true),
              Padding(
                padding: const EdgeInsets.only(top: VaslSpace.s8),
                child: OutlinedButton(
                  key: const Key('prayer-week-retry'),
                  onPressed: () => ref.invalidate(prayerWeekProvider(lastDay)),
                  child: Text(l10n.prayerTimetableRetry),
                ),
              ),
            ],
          ),
          data: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                key: const Key('prayer-week-streak'),
                container: true,
                label: l10n.prayerWeekStreak(
                  l10n.habitConsistencyStreakDays(data.week.streak),
                ),
                excludeSemantics: true,
                child: Text(
                  l10n.prayerWeekStreak(
                    l10n.habitConsistencyStreakDays(data.week.streak),
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: VaslSpace.s8),
              for (var index = 0; index < data.week.days.length; index++)
                _WeekDayRow(
                  key: Key('prayer-week-day-$index'),
                  day: data.week.days[index],
                ),
              const SizedBox(height: VaslSpace.s24),
              Text(
                l10n.prayerTrendsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: VaslSpace.s4),
              _WeekMessage(l10n.prayerTrendsExemptNote),
              const SizedBox(height: VaslSpace.s8),
              for (final prayer in obligatoryPrayers)
                _PrayerTrendRow(
                  prayer: prayer,
                  trend: data.week.trends[prayer]!,
                ),
              const SizedBox(height: VaslSpace.s24),
              Text(
                l10n.prayerTrendFastingBalance,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: VaslSpace.s4),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.fastingBalance(data.fasting.outstanding),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeekDayRow extends StatelessWidget {
  const _WeekDayRow({super.key, required this.day});

  final PrayerJournalDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final statuses = [
      for (final prayer in obligatoryPrayers) day.prayers[prayer]!,
    ];
    final total = obligatoryPrayers.length;
    final completed = _count(statuses, const {
      PrayerDayStatus.onTime,
      PrayerDayStatus.late,
    });
    final missed = _count(statuses, const {PrayerDayStatus.missed});
    final unrecorded = _count(statuses, const {PrayerDayStatus.unrecorded});
    final future = _count(statuses, const {PrayerDayStatus.future});
    final allFuture = future == total;

    final summary = day.isExempt
        ? l10n.prayerJournalStatusExempt
        : allFuture
        ? l10n.prayerJournalStatusFuture
        : l10n.countOfTarget(completed, total);
    final detail = day.isExempt
        ? l10n.prayerJournalStatusExempt
        : l10n.prayerWeekDayDetail(
            completed,
            total,
            missed,
            unrecorded,
            future,
          );

    return Semantics(
      container: true,
      label: dates.formatFullDate(day.day),
      value: detail,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: VaslSpace.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dates.formatShortMonthDay(day.day),
                    style: text.bodyLarge,
                  ),
                ),
                Flexible(
                  child: Text(
                    summary,
                    textAlign: TextAlign.end,
                    style: text.bodyMedium,
                  ),
                ),
              ],
            ),
            if (!day.isExempt) ...[
              const SizedBox(height: VaslSpace.s4),
              Wrap(
                spacing: VaslSpace.s8,
                children: [
                  for (final status in statuses) _StatusIcon(status: status),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrayerTrendRow extends StatelessWidget {
  const _PrayerTrendRow({required this.prayer, required this.trend});

  final PrayerTime prayer;
  final PrayerTrend trend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = prayerName(l10n, prayer);
    final value = trend.tracked == 0
        ? l10n.prayerTrendNoTrackedDays
        : l10n.countOfTarget(trend.completed, trend.tracked);
    return Semantics(
      key: Key('prayer-trend-${prayer.name}'),
      container: true,
      label: name,
      value: value,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: VaslSpace.s4),
        child: Row(
          children: [
            Expanded(child: Text(name, style: text.bodyLarge)),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: text.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final PrayerDayStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final (icon, color) = switch (status) {
      PrayerDayStatus.onTime ||
      PrayerDayStatus.late => (Icons.check_circle, colors.accent),
      PrayerDayStatus.missed => (Icons.cancel, colors.error),
      PrayerDayStatus.future => (Icons.schedule, colors.muted),
      PrayerDayStatus.unrecorded ||
      PrayerDayStatus.unavailable ||
      PrayerDayStatus.exempt => (Icons.radio_button_unchecked, colors.muted),
    };
    return ExcludeSemantics(
      child: Icon(icon, size: VaslSize.iconInline, color: color),
    );
  }
}

class _WeekMessage extends StatelessWidget {
  const _WeekMessage(this.label, {this.error = false});

  final String label;
  final bool error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      label,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: error
            ? VaslColors.of(context).error
            : VaslColors.of(context).muted,
      ),
    ),
  );
}

int _count(List<PrayerDayStatus> statuses, Set<PrayerDayStatus> wanted) =>
    statuses.where(wanted.contains).length;
