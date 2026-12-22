import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/habit_analytics.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/habit_analysis_view_model.dart';
import 'analytics_empty_example.dart';
import 'habit_life_area.dart';

class HabitAnalysisScreen extends ConsumerWidget {
  const HabitAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(habitAnalysisPeriodProvider);
    final analysis = ref.watch(habitAnalysisViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.habitAnalysisTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: VaslSpace.s8,
                runSpacing: VaslSpace.s8,
                children: [
                  for (final option in AnalyticsPeriod.values)
                    ChoiceChip(
                      label: Text(l10n.habitAnalysisDays(option.days)),
                      selected: period == option,
                      onSelected: (selected) {
                        if (selected) {
                          ref
                              .read(habitAnalysisPeriodProvider.notifier)
                              .select(option);
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: VaslSpace.s16),
              ...analysis.when(
                skipLoadingOnRefresh: false,
                data: (snapshot) => _activityDetails(context, l10n, snapshot),
                loading: () => [
                  Semantics(
                    liveRegion: true,
                    child: Text(l10n.habitAnalysisLoading),
                  ),
                ],
                error: (_, _) => [
                  Semantics(
                    liveRegion: true,
                    child: Text(l10n.habitAnalysisError),
                  ),
                  const SizedBox(height: VaslSpace.s8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: ref
                          .read(habitAnalysisViewModelProvider.notifier)
                          .retry,
                      child: Text(l10n.habitCalendarRetry),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

({List<Duration> areas, Duration other}) _groupDurations(
  Map<String, Duration> durations,
) {
  final areas = List.filled(HabitLifeArea.values.length, Duration.zero);
  var other = Duration.zero;
  for (final entry in durations.entries) {
    final area = HabitLifeArea.fromCategory(entry.key);
    if (area == null) {
      other += entry.value;
    } else {
      areas[area.index] += entry.value;
    }
  }
  return (areas: areas, other: other);
}

List<Widget> _activityDetails(
  BuildContext context,
  AppLocalizations l10n,
  HabitAnalyticsSnapshot snapshot,
) {
  final current = _groupDurations(snapshot.current.durationByCategory);
  final previousTotals = snapshot.previous;
  final previous = previousTotals == null
      ? null
      : _groupDurations(previousTotals.durationByCategory);
  final changes = _groupDurations(snapshot.categoryChanges ?? const {});
  final maxDuration = [
    ...current.areas,
    ...?previous?.areas,
  ].reduce((a, b) => a > b ? a : b);
  List<double> chartValues(List<Duration> areas) => [
    for (final duration in areas)
      maxDuration == Duration.zero
          ? 0.0
          : duration.inMicroseconds / maxDuration.inMicroseconds,
  ];
  final locale = l10n.localeName;
  final dates = DateFormat(
    DateFormat.localeExists(locale)
        ? DateFormat.YEAR_ABBR_MONTH_DAY
        : DateFormat.YEAR_NUM_MONTH_DAY,
    locale,
  );
  final minutesFormat = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 2;
  final smallChangeFormat = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 8;
  final colors = VaslColors.of(context);
  final text = Theme.of(context).textTheme;

  String formatDuration(Duration duration, {bool signed = false}) {
    final minutes = duration.inMicroseconds / Duration.microsecondsPerMinute;
    final formatted = minutesFormat.format(minutes);
    if (signed) {
      final value =
          minutes != 0 &&
              minutesFormat.format(minutes.abs()) == minutesFormat.format(0)
          ? smallChangeFormat.format(minutes)
          : formatted;
      return l10n.habitAnalysisMinutes(minutes > 0 ? '+$value' : value);
    }
    if (minutes > 0 && formatted == minutesFormat.format(0)) {
      return l10n.habitAnalysisLessThan(
        l10n.habitAnalysisMinutes(minutesFormat.format(0.01)),
      );
    }
    return l10n.habitAnalysisMinutes(formatted);
  }

  List<Widget> summary(
    ActivityTotals totals,
    String title, {
    required bool prior,
  }) => [
    Row(
      children: [
        ExcludeSemantics(child: _SeriesMarker(prior: prior)),
        const SizedBox(width: VaslSpace.s8),
        Expanded(child: Text(title, style: text.titleMedium)),
      ],
    ),
    Text(
      l10n.habitCalendarDateRange(
        dates.format(totals.range.start),
        dates.format(totals.range.end.subtract(const Duration(days: 1))),
      ),
      style: text.bodyMedium?.copyWith(color: colors.muted),
    ),
    const SizedBox(height: VaslSpace.s4),
    Text(
      l10n.habitAnalysisCompletedCount(
        NumberFormat.decimalPattern(locale).format(totals.completedCount),
      ),
    ),
    Text(l10n.habitAnalysisTotalDuration(formatDuration(totals.duration))),
    Text(l10n.habitAnalysisDailyAverage(formatDuration(totals.dailyAverage))),
  ];

  List<String> rowValues(Duration value, Duration? prior, Duration change) =>
      prior == null
      ? [formatDuration(value)]
      : [
          l10n.habitAnalysisCurrentValue(formatDuration(value)),
          l10n.habitAnalysisPreviousValue(formatDuration(prior)),
          l10n.habitAnalysisChangeValue(formatDuration(change, signed: true)),
        ];

  return [
    ...summary(snapshot.current, l10n.habitAnalysisCurrentPeriod, prior: false),
    const SizedBox(height: VaslSpace.s16),
    if (previousTotals == null)
      Text(
        l10n.habitAnalysisNoPrevious,
        style: text.bodyMedium?.copyWith(color: colors.muted),
      )
    else
      ...summary(previousTotals, l10n.habitAnalysisPreviousPeriod, prior: true),
    const SizedBox(height: VaslSpace.s16),
    Text(l10n.habitAnalysisCompletedTime, style: text.titleMedium),
    if (current.areas.every((value) => value == Duration.zero)) ...[
      const SizedBox(height: VaslSpace.s4),
      Text(l10n.habitAnalysisEmpty),
    ],
    if (snapshot.current.completedCount == 0 &&
        (previousTotals?.completedCount ?? 0) == 0) ...[
      const SizedBox(height: VaslSpace.s8),
      AnalyticsEmptyExample(example: l10n.habitAnalysisExample),
    ],
    const SizedBox(height: VaslSpace.s12),
    ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: VaslSpace.s64 * 3,
        child: CustomPaint(
          key: const Key('habit-analysis-chart'),
          painter: HabitLifeAreaChart(
            colors,
            chartValues(current.areas),
            previous == null ? null : chartValues(previous.areas),
          ),
        ),
      ),
    ),
    const SizedBox(height: VaslSpace.s8),
    for (final area in HabitLifeArea.values)
      _DurationRow(
        label: area.label(l10n),
        values: rowValues(
          current.areas[area.index],
          previous?.areas[area.index],
          changes.areas[area.index],
        ),
        area: area,
      ),
    if (current.other > Duration.zero ||
        (previous?.other ?? Duration.zero) > Duration.zero)
      _DurationRow(
        label: l10n.habitAnalysisOther,
        values: rowValues(current.other, previous?.other, changes.other),
      ),
  ];
}

class _SeriesMarker extends StatelessWidget {
  const _SeriesMarker({required this.prior});

  final bool prior;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    return SizedBox.square(
      dimension: VaslSpace.s8,
      child: DecoratedBox(
        decoration: prior
            ? BoxDecoration(border: Border.all(color: colors.text))
            : BoxDecoration(color: colors.accent, shape: BoxShape.circle),
      ),
    );
  }
}

class _DurationRow extends StatelessWidget {
  const _DurationRow({required this.label, required this.values, this.area});

  final String label;
  final List<String> values;
  final HabitLifeArea? area;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: AppLocalizations.of(context)
          .habitAnalysisValueLabel(label, values.join('\n')),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.hairline)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: VaslSpace.s8),
          child: Row(
            children: [
              SizedBox.square(
                dimension: VaslSize.iconInline,
                child: area == null
                    ? null
                    : Transform.rotate(
                        angle: area!.angle,
                        child: Column(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.muted,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox.square(
                                dimension: VaslSpace.s4,
                              ),
                            ),
                            ColoredBox(
                              color: colors.muted,
                              child: const SizedBox(
                                width: VaslSize.hairline,
                                height: VaslSpace.s8,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(width: VaslSpace.s8),
              Expanded(flex: 3, child: Text(label, style: text.bodyMedium)),
              const SizedBox(width: VaslSpace.s8),
              Expanded(
                flex: values.length == 1 ? 2 : 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final value in values)
                      Text(
                        value,
                        textAlign: TextAlign.end,
                        style: text.titleSmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HabitLifeAreaChart extends CustomPainter {
  const HabitLifeAreaChart(this.colors, this.values, this.previous);

  final VaslColors colors;
  final List<double> values;
  final List<double>? previous;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - VaslSpace.s12;
    Offset point(HabitLifeArea area, double fraction) =>
        center +
        Offset(math.sin(area.angle), -math.cos(area.angle)) *
            (radius * fraction);
    Path polygon(double Function(HabitLifeArea) fraction) => Path()
      ..addPolygon([
        for (final area in HabitLifeArea.values) point(area, fraction(area)),
      ], true);

    final axis = Paint()
      ..color = colors.muted
      ..strokeWidth = VaslSize.hairline
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;
    final grid = Paint()
      ..color = colors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = VaslSize.hairline;
    canvas.drawPath(polygon((_) => 0.5), grid);
    canvas.drawPath(polygon((_) => 1), axis);
    for (final area in HabitLifeArea.values) {
      canvas.drawLine(center, point(area, 1), axis);
    }

    final data = polygon((area) => values[area.index]);
    final accent = Paint()..color = colors.accent;
    canvas.drawPath(
      data,
      Paint()..color = colors.accent.withValues(alpha: VaslTint.glow),
    );
    canvas.drawPath(data, axis..color = colors.accent);
    for (final area in HabitLifeArea.values) {
      final value = values[area.index];
      if (value > 0) {
        canvas.drawCircle(point(area, value), VaslSpace.s4, accent);
      }
    }

    final prior = previous;
    if (prior != null) {
      final outline = axis..color = colors.text;
      canvas.drawPath(polygon((area) => prior[area.index]), outline);
      for (final area in HabitLifeArea.values) {
        final value = prior[area.index];
        if (value > 0) {
          canvas.drawRect(
            Rect.fromCenter(
              center: point(area, value),
              width: VaslSpace.s12,
              height: VaslSpace.s12,
            ),
            outline,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(HabitLifeAreaChart oldDelegate) =>
      oldDelegate.colors != colors ||
      !listEquals(oldDelegate.values, values) ||
      !listEquals(oldDelegate.previous, previous);
}
