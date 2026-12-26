import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import 'planner_calendar_labels.dart';

typedef PlannerMonthChoice = ({DateTime? date});

class PlannerMonthPicker extends StatefulWidget {
  const PlannerMonthPicker({
    super.key,
    required this.initialMonth,
    required this.selected,
  });

  final DateTime initialMonth;
  final DateTime? selected;

  @override
  State<PlannerMonthPicker> createState() => _PlannerMonthPickerState();
}

class _PlannerMonthPickerState extends State<PlannerMonthPicker> {
  late DateTime _month = DateTime.utc(
    widget.initialMonth.year,
    widget.initialMonth.month,
  );

  void _moveMonth(int delta) => setState(() {
    _month = DateTime.utc(_month.year, _month.month + delta);
  });

  void _choose(DateTime? date) =>
      Navigator.of(context).pop<PlannerMonthChoice>((date: date));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);
    const daysPerWeek = DateTime.daysPerWeek;
    final leading = _month.weekday - DateTime.monday;
    final dayCount = DateTime.utc(_month.year, _month.month + 1, 0).day;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plannerBrowseDates, maxLines: 2),
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final grid =
                constraints.maxWidth >=
                daysPerWeek * VaslSize.target +
                    (daysPerWeek - 1) * VaslSpace.s8;
            return ListView(
              key: const Key('planner-month-grid'),
              padding: grid
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(
                      horizontal: VaslSpace.screenEdge,
                    ),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.plannerPreviousMonth,
                      onPressed: () => _moveMonth(-1),
                      icon: Icon(
                        Icons.chevron_left,
                        semanticLabel: l10n.plannerPreviousMonth,
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          plannerMonthLabel(context, _month),
                          style: theme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.plannerNextMonth,
                      onPressed: () => _moveMonth(1),
                      icon: Icon(
                        Icons.chevron_right,
                        semanticLabel: l10n.plannerNextMonth,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VaslSpace.s8),
                if (grid) ...[
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        for (var col = 0; col < daysPerWeek; col++) ...[
                          if (col > 0) const SizedBox(width: VaslSpace.s8),
                          Expanded(
                            child: Text(
                              plannerNarrowWeekday(
                                context,
                                col + DateTime.monday,
                              ),
                              textAlign: TextAlign.center,
                              style: theme.bodySmall?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (
                    var row = 0;
                    row * daysPerWeek < leading + dayCount;
                    row++
                  ) ...[
                    const SizedBox(height: VaslSpace.s8),
                    Row(
                      children: [
                        for (var col = 0; col < daysPerWeek; col++) ...[
                          if (col > 0) const SizedBox(width: VaslSpace.s8),
                          Expanded(
                            child: _cell(
                              context,
                              row * daysPerWeek + col - leading + 1,
                              dayCount,
                              material,
                              colors,
                              compact: false,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ] else
                  for (var day = 1; day <= dayCount; day++) ...[
                    if (day > 1) const SizedBox(height: VaslSpace.s8),
                    _cell(
                      context,
                      day,
                      dayCount,
                      material,
                      colors,
                      compact: true,
                    ),
                  ],
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.symmetric(horizontal: VaslSpace.screenEdge),
        child: Row(
          children: [
            TextButton(
              key: const Key('planner-return-today'),
              onPressed: () => _choose(null),
              child: Text(l10n.prayerToday),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    int day,
    int dayCount,
    MaterialLocalizations material,
    VaslColors colors, {
    required bool compact,
  }) {
    if (day < 1 || day > dayCount) return const SizedBox.shrink();
    final date = DateTime.utc(_month.year, _month.month, day);
    final selected = date == widget.selected;
    final label = plannerFullDateLabel(context, date);
    return MergeSemantics(
      child: Semantics(
        label: label,
        selected: selected,
        child: TextButton(
          key: ValueKey(('planner-month-day', date)),
          onPressed: () => _choose(date),
          style: TextButton.styleFrom(
            minimumSize: const Size(VaslSize.target, VaslSize.target),
            alignment: compact
                ? AlignmentDirectional.centerStart
                : Alignment.center,
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: VaslSpace.s12)
                : EdgeInsets.zero,
            side: selected ? BorderSide(color: colors.accent) : null,
          ),
          child: ExcludeSemantics(
            child: Text(compact ? label : material.formatDecimal(day)),
          ),
        ),
      ),
    );
  }
}
