import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';

typedef PlannerMonthChoice = ({DateTime? date});

class PlannerMonthPicker extends StatefulWidget {
  const PlannerMonthPicker({super.key, required this.selected});

  final DateTime selected;

  @override
  State<PlannerMonthPicker> createState() => _PlannerMonthPickerState();
}

class _PlannerMonthPickerState extends State<PlannerMonthPicker> {
  late DateTime _month = DateTime.utc(
    widget.selected.year,
    widget.selected.month,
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
        child: ListView(
          key: const Key('planner-month-grid'),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l10n.plannerPreviousMonth,
                  onPressed: () => _moveMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      material.formatMonthYear(_month),
                      style: theme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.plannerNextMonth,
                  onPressed: () => _moveMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: VaslSpace.s8),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var col = 0; col < daysPerWeek; col++)
                    Expanded(
                      child: Text(
                        material.narrowWeekdays[(col + DateTime.monday) %
                            daysPerWeek],
                        textAlign: TextAlign.center,
                        style: theme.bodySmall?.copyWith(color: colors.muted),
                      ),
                    ),
                ],
              ),
            ),
            for (var row = 0; row * daysPerWeek < leading + dayCount; row++)
              Row(
                children: [
                  for (var col = 0; col < daysPerWeek; col++)
                    Expanded(
                      child: _cell(
                        row * daysPerWeek + col - leading + 1,
                        dayCount,
                        material,
                        colors,
                      ),
                    ),
                ],
              ),
          ],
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
    int day,
    int dayCount,
    MaterialLocalizations material,
    VaslColors colors,
  ) {
    if (day < 1 || day > dayCount) return const SizedBox.shrink();
    final date = DateTime.utc(_month.year, _month.month, day);
    final selected = date == widget.selected;
    return MergeSemantics(
      child: Semantics(
        label: material.formatFullDate(date),
        selected: selected,
        child: TextButton(
          key: ValueKey(('planner-month-day', date)),
          onPressed: () => _choose(date),
          style: TextButton.styleFrom(
            minimumSize: const Size(VaslSize.target, VaslSize.target),
            padding: EdgeInsets.zero,
            side: selected ? BorderSide(color: colors.accent) : null,
          ),
          child: ExcludeSemantics(child: Text(material.formatDecimal(day))),
        ),
      ),
    );
  }
}
