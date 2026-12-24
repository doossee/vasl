import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/prayer_journal.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/fasting_ledger_view_model.dart';

class PrayerFastingScreen extends ConsumerWidget {
  const PrayerFastingScreen({super.key});

  Future<void> _add(
    BuildContext context,
    FastingLedgerState data,
    FastingLedgerViewModel viewModel,
  ) async {
    final result = await showDialog<({DateTime day, String? reason})>(
      context: context,
      builder: (_) => _AddMissedFastDialog(today: data.today),
    );
    if (result != null) {
      await viewModel.addMissedFast(result.day, reason: result.reason);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(fastingLedgerProvider);
    final viewModel = ref.read(fastingLedgerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.s8,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        title: Text(l10n.fastingTitle, maxLines: 2),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            state.when(
              skipLoadingOnRefresh: false,
              loading: () => _FastingMessage(l10n.fastingLoading),
              error: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FastingMessage(l10n.fastingLoadError, error: true),
                  _FastingAction(
                    key: const Key('fasting-retry-load'),
                    label: l10n.prayerTimetableRetry,
                    onPressed: viewModel.retryLoad,
                  ),
                ],
              ),
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.fastingBalance(data.ledger.outstanding),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: VaslSpace.s12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton(
                      key: const Key('fasting-add'),
                      onPressed: data.busy
                          ? null
                          : () => unawaited(_add(context, data, viewModel)),
                      child: Text(l10n.fastingAddMissed),
                    ),
                  ),
                  if (data.saving != null) ...[
                    const SizedBox(height: VaslSpace.s8),
                    _FastingMessage(l10n.fastingSaving),
                  ],
                  if (data.failed != null) ...[
                    const SizedBox(height: VaslSpace.s8),
                    _FastingMessage(l10n.fastingSaveError, error: true),
                    _FastingAction(
                      key: const Key('fasting-retry-save'),
                      label: l10n.prayerTimetableRetry,
                      onPressed: data.busy
                          ? null
                          : () => unawaited(viewModel.retry()),
                    ),
                  ],
                  const SizedBox(height: VaslSpace.sectionGap),
                  if (data.ledger.entries.isEmpty)
                    _FastingMessage(l10n.fastingEmpty)
                  else
                    for (final entry in data.ledger.entries)
                      _FastingEntry(
                        entry: entry,
                        today: data.today,
                        busy: data.busy,
                        onMakeUp: viewModel.recordMakeUp,
                        onUndo: viewModel.undoMakeUp,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FastingEntry extends StatelessWidget {
  const _FastingEntry({
    required this.entry,
    required this.today,
    required this.busy,
    required this.onMakeUp,
    required this.onUndo,
  });

  final MissedFast entry;
  final DateTime today;
  final bool busy;
  final Future<void> Function(DateTime missedDay, DateTime makeUpDay) onMakeUp;
  final Future<void> Function(DateTime missedDay) onUndo;

  Future<void> _recordMakeUp(BuildContext context) async {
    final chosen = await showDialog<DateTime>(
      context: context,
      builder: (_) =>
          _RecordMakeUpDialog(missedDay: entry.missedDay, today: today),
    );
    if (chosen != null) await onMakeUp(entry.missedDay, chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);
    final dayKey = fastingDayKey(entry.missedDay);
    final makeUpDay = entry.makeUpDay;

    return Semantics(
      key: Key('fasting-entry-$dayKey'),
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: VaslSpace.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dates.formatFullDate(entry.missedDay), style: text.bodyLarge),
            if (entry.reason != null)
              Text(entry.reason!, style: text.bodyMedium),
            const SizedBox(height: VaslSpace.s4),
            Text(
              makeUpDay == null
                  ? l10n.fastingOutstanding
                  : l10n.fastingMadeUpOn(dates.formatFullDate(makeUpDay)),
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: VaslSpace.s8),
            if (makeUpDay == null)
              OutlinedButton(
                key: Key('fasting-make-up-$dayKey'),
                onPressed: busy
                    ? null
                    : () => unawaited(_recordMakeUp(context)),
                child: Text(l10n.fastingRecordMakeUp),
              )
            else
              OutlinedButton(
                key: Key('fasting-undo-$dayKey'),
                onPressed: busy
                    ? null
                    : () => unawaited(onUndo(entry.missedDay)),
                child: Text(l10n.fastingUndoMakeUp),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddMissedFastDialog extends StatefulWidget {
  const _AddMissedFastDialog({required this.today});

  final DateTime today;

  @override
  State<_AddMissedFastDialog> createState() => _AddMissedFastDialogState();
}

class _AddMissedFastDialogState extends State<_AddMissedFastDialog> {
  late DateTime _day = previousJournalDay(widget.today);
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await _pickCivilDate(
      context,
      initial: _day,
      first: DateTime.utc(2000),
      last: widget.today,
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.fastingAddMissed),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton(
              key: const Key('fasting-missed-date'),
              onPressed: _pickDate,
              child: Text(l10n.fastingMissedDate(dates.formatFullDate(_day))),
            ),
            const SizedBox(height: VaslSpace.s12),
            TextField(
              key: const Key('fasting-reason'),
              controller: _reason,
              decoration: InputDecoration(labelText: l10n.fastingReason),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('fasting-save'),
          onPressed: () {
            final reason = _reason.text.trim();
            Navigator.of(context)
                .pop((day: _day, reason: reason.isEmpty ? null : reason));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _RecordMakeUpDialog extends StatefulWidget {
  const _RecordMakeUpDialog({required this.missedDay, required this.today});

  final DateTime missedDay;
  final DateTime today;

  @override
  State<_RecordMakeUpDialog> createState() => _RecordMakeUpDialogState();
}

class _RecordMakeUpDialogState extends State<_RecordMakeUpDialog> {
  late DateTime _day = widget.today;

  Future<void> _pickDate() async {
    final first = widget.missedDay.isAfter(widget.today)
        ? widget.today
        : widget.missedDay;
    final picked = await _pickCivilDate(
      context,
      initial: _day,
      first: first,
      last: widget.today,
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.fastingRecordMakeUp),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton(
              key: const Key('fasting-makeup-date'),
              onPressed: _pickDate,
              child: Text(l10n.fastingMakeUpDate(dates.formatFullDate(_day))),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('fasting-save'),
          onPressed: () => Navigator.of(context).pop(_day),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

Future<DateTime?> _pickCivilDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
  );
  if (picked == null) return null;
  return DateTime.utc(picked.year, picked.month, picked.day);
}

class _FastingMessage extends StatelessWidget {
  const _FastingMessage(this.label, {this.error = false});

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

class _FastingAction extends StatelessWidget {
  const _FastingAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: VaslSpace.s8),
    child: OutlinedButton(onPressed: onPressed, child: Text(label)),
  );
}
