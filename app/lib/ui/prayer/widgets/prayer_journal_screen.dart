import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/prayer_journal.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/prayer_journal_view_model.dart';
import 'prayer_fasting_screen.dart';
import 'prayer_time_labels.dart';
import 'prayer_week_overview.dart';

class PrayerJournalScreen extends ConsumerWidget {
  const PrayerJournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(prayerJournalProvider);
    final viewModel = ref.read(prayerJournalProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.s8,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        title: Text(l10n.prayerJournalTitle, maxLines: 2),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            state.when(
              skipLoadingOnRefresh: false,
              loading: () => _JournalMessage(l10n.prayerJournalLoading),
              error: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _JournalMessage(l10n.prayerJournalLoadError, error: true),
                  _JournalAction(
                    key: const Key('prayer-journal-retry-load'),
                    label: l10n.prayerTimetableRetry,
                    onPressed: viewModel.retryLoad,
                  ),
                ],
              ),
              data: (data) => _JournalDetails(
                data: data,
                onBrowse: viewModel.browseBy,
                onToday: viewModel.showToday,
                onSelect: viewModel.selectMark,
                onRetrySave: viewModel.retrySave,
                onPause: viewModel.pauseTracking,
                onRetryPause: viewModel.retryPause,
                onResume: viewModel.resumeTracking,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalDetails extends StatelessWidget {
  const _JournalDetails({
    required this.data,
    required this.onBrowse,
    required this.onToday,
    required this.onSelect,
    required this.onRetrySave,
    required this.onPause,
    required this.onRetryPause,
    required this.onResume,
  });

  final PrayerJournalState data;
  final ValueChanged<int> onBrowse;
  final VoidCallback onToday;
  final Future<void> Function(PrayerTime, PrayerMark) onSelect;
  final Future<void> Function(PrayerTime) onRetrySave;
  final Future<void> Function() onPause;
  final Future<void> Function() onRetryPause;
  final Future<void> Function(DateTime) onResume;

  Future<void> _openResume(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final today = data.today;
    final tomorrow = DateTime.utc(today.year, today.month, today.day + 1);
    final chosen = await showDialog<DateTime>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.prayerJournalResume),
        children: [
          for (final (label, day) in [
            (l10n.prayerJournalResumeToday, today),
            (l10n.prayerJournalResumeTomorrow, tomorrow),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: VaslSpace.s16),
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(day),
                child: Text(label),
              ),
            ),
        ],
      ),
    );
    if (chosen != null && context.mounted) await onResume(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final busy = data.busy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _DayButton(
              key: const Key('prayer-journal-previous-day'),
              label: l10n.prayerJournalPreviousDay,
              icon: Icons.chevron_left,
              onPressed: busy ? null : () => onBrowse(-1),
            ),
            Expanded(
              child: Text(
                dates.formatFullDate(data.day.day),
                textAlign: TextAlign.center,
                style: theme.titleMedium,
              ),
            ),
            _DayButton(
              key: const Key('prayer-journal-next-day'),
              label: l10n.prayerJournalNextDay,
              icon: Icons.chevron_right,
              onPressed: busy || data.followingToday ? null : () => onBrowse(1),
            ),
          ],
        ),
        if (!data.followingToday)
          Center(
            child: TextButton(
              key: const Key('prayer-journal-today'),
              onPressed: busy ? null : onToday,
              child: Text(l10n.prayerToday),
            ),
          ),
        const SizedBox(height: VaslSpace.s12),
        if (data.pausedThisDay) ...[
          _JournalMessage(
            l10n.prayerJournalPausedSince(
              dates.formatFullDate(data.pausedSince!),
            ),
          ),
          _JournalAction(
            key: const Key('prayer-journal-resume'),
            label: l10n.prayerJournalResume,
            onPressed: busy ? null : () => _openResume(context),
          ),
        ] else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              key: const Key('prayer-journal-pause'),
              onPressed: busy ? null : () => onPause(),
              child: Text(l10n.prayerJournalPause),
            ),
          ),
        if (data.savingPause) ...[
          const SizedBox(height: VaslSpace.s8),
          _JournalMessage(l10n.prayerJournalPauseSaving),
        ],
        if (data.pauseFailed) ...[
          const SizedBox(height: VaslSpace.s8),
          _JournalMessage(l10n.prayerJournalPauseError, error: true),
          _JournalAction(
            key: const Key('prayer-journal-pause-retry'),
            label: l10n.prayerTimetableRetry,
            onPressed: busy ? null : () => onRetryPause(),
          ),
        ],
        if (data.day.isExempt) ...[
          const SizedBox(height: VaslSpace.s12),
          _JournalMessage(l10n.prayerJournalPaused),
        ],
        const SizedBox(height: VaslSpace.sectionGap),
        for (final prayer in obligatoryPrayers) ...[
          _PrayerJournalRow(
            key: ValueKey(prayer),
            prayer: prayer,
            data: data,
            onSelect: onSelect,
          ),
          if (data.saving == prayer) ...[
            const SizedBox(height: VaslSpace.s8),
            _JournalMessage(l10n.prayerJournalSaving),
          ],
          if (data.failed.containsKey(prayer)) ...[
            const SizedBox(height: VaslSpace.s8),
            _JournalMessage(l10n.prayerJournalSaveError, error: true),
            _JournalAction(
              key: const Key('prayer-journal-retry-save'),
              label: l10n.prayerTimetableRetry,
              semanticLabel: l10n.prayerJournalRetrySave(
                prayerName(l10n, prayer),
              ),
              onPressed: busy ? null : () => unawaited(onRetrySave(prayer)),
            ),
          ],
          const SizedBox(height: VaslSpace.s8),
        ],
        const SizedBox(height: VaslSpace.sectionGap),
        PrayerWeekOverview(lastDay: data.day.day),
        const SizedBox(height: VaslSpace.sectionGap),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const Key('prayer-fasting'),
            onPressed: () => unawaited(
              Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const PrayerFastingScreen()),
              ),
            ),
            child: Text(l10n.fastingTitle),
          ),
        ),
      ],
    );
  }
}

class _PrayerJournalRow extends StatefulWidget {
  const _PrayerJournalRow({
    super.key,
    required this.prayer,
    required this.data,
    required this.onSelect,
  });

  final PrayerTime prayer;
  final PrayerJournalState data;
  final Future<void> Function(PrayerTime, PrayerMark) onSelect;

  @override
  State<_PrayerJournalRow> createState() => _PrayerJournalRowState();
}

class _PrayerJournalRowState extends State<_PrayerJournalRow> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final l10n = AppLocalizations.of(context);
    final prayer = widget.prayer;
    final name = prayerName(l10n, prayer);
    final current = widget.data.day.marks[prayer];
    final selected = await showDialog<PrayerMark>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(name),
        children: [
          for (final option in PrayerMark.values)
            Semantics(
              selected: option == current,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: VaslSpace.s16),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(option),
                  child: Wrap(
                    spacing: VaslSpace.s8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(_markLabel(l10n, option)),
                      if (option == current)
                        const ExcludeSemantics(child: Icon(Icons.check)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (!mounted) return;
    if (selected == null) {
      _focus.requestFocus();
      return;
    }
    await widget.onSelect(prayer, selected);
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final prayer = widget.prayer;
    final data = widget.data;
    final name = prayerName(l10n, prayer);
    final status = data.day.prayers[prayer]!;
    final statusLabel = _statusLabel(l10n, status);
    final editable = !data.busy && prayerJournalMarkEditable(status);

    void edit() => unawaited(_choose());

    return Semantics(
      key: Key('prayer-journal-${prayer.name}'),
      container: true,
      label: name,
      value: statusLabel,
      button: true,
      enabled: editable,
      onTap: editable ? edit : null,
      excludeSemantics: true,
      child: OutlinedButton(
        focusNode: _focus,
        onPressed: editable ? edit : null,
        style: OutlinedButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: VaslSpace.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.bodyLarge),
              Text(statusLabel, style: theme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    button: true,
    enabled: onPressed != null,
    onTap: onPressed,
    excludeSemantics: true,
    child: Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: IconButton(onPressed: onPressed, icon: Icon(icon)),
    ),
  );
}

class _JournalMessage extends StatelessWidget {
  const _JournalMessage(this.label, {this.error = false});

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

class _JournalAction extends StatelessWidget {
  const _JournalAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: VaslSpace.s8),
    child: OutlinedButton(
      onPressed: onPressed,
      child: semanticLabel == null
          ? Text(label)
          : Semantics(
              label: semanticLabel,
              excludeSemantics: true,
              child: Text(label),
            ),
    ),
  );
}

String _markLabel(AppLocalizations l10n, PrayerMark mark) => switch (mark) {
  PrayerMark.onTime => l10n.prayerJournalMarkOnTime,
  PrayerMark.late => l10n.prayerJournalMarkLate,
  PrayerMark.missed => l10n.prayerJournalMarkMissed,
};

String _statusLabel(AppLocalizations l10n, PrayerDayStatus status) =>
    switch (status) {
      PrayerDayStatus.onTime => l10n.prayerJournalMarkOnTime,
      PrayerDayStatus.late => l10n.prayerJournalMarkLate,
      PrayerDayStatus.missed => l10n.prayerJournalMarkMissed,
      PrayerDayStatus.unrecorded => l10n.prayerJournalStatusUnrecorded,
      PrayerDayStatus.future => l10n.prayerJournalStatusFuture,
      PrayerDayStatus.exempt => l10n.prayerJournalStatusExempt,
      PrayerDayStatus.unavailable => l10n.prayerTimetableUnavailable,
    };
