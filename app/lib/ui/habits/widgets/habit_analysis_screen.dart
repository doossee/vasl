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

class HabitAnalysisScreen extends ConsumerWidget {
  const HabitAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final analysis = ref.watch(habitAnalysisViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.habitAnalysisTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: analysis.when(
            data: (totals) => _activityDetails(context, l10n, totals),
            loading: () => [
              Semantics(
                liveRegion: true,
                child: Text(l10n.habitAnalysisLoading),
              ),
            ],
            error: (_, _) => [
              Semantics(liveRegion: true, child: Text(l10n.habitAnalysisError)),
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
        ),
      ),
    );
  }
}

enum _LifeArea {
  physical,
  social,
  financial,
  educational,
  spiritual;

  static _LifeArea? fromCategory(String key) => switch (key) {
    'physical' || 'health' => physical,
    'social' => social,
    'financial' => financial,
    'educational' || 'learning' => educational,
    'spiritual' => spiritual,
    _ => null,
  };

  String label(AppLocalizations l10n) => switch (this) {
    physical => l10n.habitAnalysisPhysical,
    social => l10n.habitAnalysisSocial,
    financial => l10n.habitAnalysisFinancial,
    educational => l10n.habitAnalysisEducational,
    spiritual => l10n.habitAnalysisSpiritual,
  };

  double get angle => 2 * math.pi * index / values.length;
}

List<Widget> _activityDetails(
  BuildContext context,
  AppLocalizations l10n,
  ActivityTotals totals,
) {
  final areas = {for (final area in _LifeArea.values) area: Duration.zero};
  var other = Duration.zero;
  for (final entry in totals.durationByCategory.entries) {
    final area = _LifeArea.fromCategory(entry.key);
    if (area == null) {
      other += entry.value;
    } else {
      areas[area] = areas[area]! + entry.value;
    }
  }

  final maxDuration = areas.values.reduce((a, b) => a > b ? a : b);
  final locale = l10n.localeName;
  final dates = DateFormat(
    DateFormat.localeExists(locale)
        ? DateFormat.YEAR_ABBR_MONTH_DAY
        : DateFormat.YEAR_NUM_MONTH_DAY,
    locale,
  );
  final minutesFormat = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 2;
  final colors = VaslColors.of(context);

  String formatDuration(Duration duration) {
    final minutes = duration.inMicroseconds / Duration.microsecondsPerMinute;
    final formatted = minutesFormat.format(minutes);
    if (minutes > 0 && formatted == minutesFormat.format(0)) {
      return l10n.habitAnalysisLessThan(
        l10n.habitAnalysisMinutes(minutesFormat.format(0.01)),
      );
    }
    return l10n.habitAnalysisMinutes(formatted);
  }

  return [
    Text(
      l10n.habitAnalysisCompletedTime,
      style: Theme.of(context).textTheme.titleMedium,
    ),
    const SizedBox(height: VaslSpace.s4),
    Text(
      l10n.habitCalendarDateRange(
        dates.format(totals.range.start),
        dates.format(totals.range.end.subtract(const Duration(days: 1))),
      ),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: colors.muted),
    ),
    if (maxDuration == Duration.zero) ...[
      const SizedBox(height: VaslSpace.s16),
      Text(l10n.habitAnalysisEmpty),
    ],
    const SizedBox(height: VaslSpace.s12),
    ExcludeSemantics(
      child: SizedBox(
        height: VaslSpace.s64 * 3,
        child: CustomPaint(
          key: const Key('habit-analysis-chart'),
          painter: _LifeAreaChart(colors, [
            for (final area in _LifeArea.values)
              maxDuration == Duration.zero
                  ? 0.0
                  : areas[area]!.inMicroseconds / maxDuration.inMicroseconds,
          ]),
        ),
      ),
    ),
    const SizedBox(height: VaslSpace.s8),
    for (final area in _LifeArea.values)
      _DurationRow(
        label: area.label(l10n),
        duration: formatDuration(areas[area]!),
        area: area,
      ),
    if (other > Duration.zero)
      _DurationRow(
        label: l10n.habitAnalysisOther,
        duration: formatDuration(other),
      ),
  ];
}

class _DurationRow extends StatelessWidget {
  const _DurationRow({required this.label, required this.duration, this.area});

  final String label;
  final String duration;
  final _LifeArea? area;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: AppLocalizations.of(context)
          .habitAnalysisValueLabel(label, duration),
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
                flex: 2,
                child: Text(
                  duration,
                  textAlign: TextAlign.end,
                  style: text.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LifeAreaChart extends CustomPainter {
  const _LifeAreaChart(this.colors, this.values);

  final VaslColors colors;
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - VaslSpace.s12;
    Offset point(_LifeArea area, double fraction) =>
        center +
        Offset(math.sin(area.angle), -math.cos(area.angle)) *
            (radius * fraction);
    Path polygon(double Function(_LifeArea) fraction) => Path()
      ..addPolygon([
        for (final area in _LifeArea.values) point(area, fraction(area)),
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
    for (final area in _LifeArea.values) {
      canvas.drawLine(center, point(area, 1), axis);
    }

    final data = polygon((area) => values[area.index]);
    final accent = Paint()..color = colors.accent;
    canvas.drawPath(
      data,
      Paint()..color = colors.accent.withValues(alpha: VaslTint.glow),
    );
    canvas.drawPath(data, axis..color = colors.accent);
    for (final area in _LifeArea.values) {
      final value = values[area.index];
      if (value > 0) {
        canvas.drawCircle(point(area, value), VaslSpace.s4, accent);
      }
    }
  }

  @override
  bool shouldRepaint(_LifeAreaChart oldDelegate) =>
      oldDelegate.colors != colors || !listEquals(oldDelegate.values, values);
}
