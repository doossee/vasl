import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/calendar.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../core/widgets/vasl_card.dart';
import '../view_models/history_view_model.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final range = ref.watch(historyRangeProvider);
    final days = ref.watch(historyProvider).value ?? const [];
    final total = days.fold(0, (sum, day) => sum + day.count);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.history)),
      body: VaslBackdrop(
        style: VaslBackdropStyle.waves,
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            _RangePicker(
              selected: range,
              onPicked: ref.read(historyRangeProvider.notifier).pick,
            ),
            const SizedBox(height: VaslSpace.s24),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(l10n.totalCount(total), style: text.displaySmall),
            ),
            if (days.length > 1) ...[
              const SizedBox(height: VaslSpace.s24),
              _Bars(days),
            ],
            const SizedBox(height: VaslSpace.s24),
            VaslCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: VaslSpace.s16,
                  vertical: VaslSpace.s4,
                ),
                child: Column(
                  children: [
                    for (final (index, day) in days.indexed) ...[
                      if (index > 0) const Divider(height: VaslSize.hairline),
                      HistoryRow(day),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangePicker extends StatelessWidget {
  const _RangePicker({required this.selected, required this.onPicked});

  final HistoryRange selected;
  final ValueChanged<HistoryRange> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = VaslColors.of(context);
    final text = Theme.of(context).textTheme;

    return VaslCard(
      shape: const StadiumBorder(),
      child: Row(
        children: [
          for (final range in HistoryRange.values)
            Expanded(
              child: Semantics(
                container: true,
                button: true,
                selected: range == selected,
                child: Material(
                  key: Key('range-${range.name}'),
                  type: MaterialType.transparency,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onPicked(range),
                    child: Ink(
                      height: VaslSize.target,
                      padding: const EdgeInsets.symmetric(
                        horizontal: VaslSpace.s8,
                      ),
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        gradient: range == selected
                            ? accentGradient(colors)
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          switch (range) {
                            HistoryRange.day => l10n.day,
                            HistoryRange.week => l10n.week,
                            HistoryRange.month => l10n.month,
                          },
                          style: text.labelLarge?.copyWith(
                            color: range == selected
                                ? colors.background
                                : colors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The days as bars; the rows below say the same to a screen reader.
class _Bars extends StatelessWidget {
  const _Bars(this.days);

  static const _height = VaslSpace.s64 * 2;

  final List<HistoryDay> days;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final text = Theme.of(context).textTheme;
    final weekdays = MaterialLocalizations.of(context).narrowWeekdays;
    final isWeek = days.length <= DateTime.daysPerWeek;
    final most = days.fold(1, (most, day) => math.max(most, day.count));

    Widget label(String value, TextStyle? style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(value, style: style),
    );

    return ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final day in days)
            Expanded(
              child: Column(
                children: [
                  if (isWeek) ...[
                    label('${day.count}', text.bodySmall),
                    const SizedBox(height: VaslSpace.s8),
                  ],
                  Container(
                    width: isWeek ? VaslSpace.s12 : VaslSpace.s4,
                    height: math.max(VaslSpace.s4, _height * day.count / most),
                    decoration: ShapeDecoration(
                      color: day.count == 0 ? colors.hairline : null,
                      gradient: day.count == 0
                          ? null
                          : accentGradient(
                              colors,
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                      shape: const StadiumBorder(),
                    ),
                  ),
                  if (isWeek) ...[
                    const SizedBox(height: VaslSpace.s8),
                    label(
                      weekdays[day.date.weekday % DateTime.daysPerWeek],
                      text.bodySmall?.copyWith(color: colors.text),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HistoryRow extends StatelessWidget {
  const HistoryRow(this.day, {super.key});

  final HistoryDay day;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: VaslSpace.s12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                MaterialLocalizations.of(context).formatMediumDate(day.date),
                style: text.bodyLarge,
              ),
            ),
            const SizedBox(width: VaslSpace.s16),
            Text('${day.count}', style: text.titleMedium),
          ],
        ),
      ),
    );
  }
}
