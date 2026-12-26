import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/prayer_timetable_view_model.dart';
import 'fajr_alarm_screen.dart';
import 'prayer_additional_times_section.dart';
import 'prayer_calculation_settings_screen.dart';
import 'prayer_city_picker_screen.dart';
import 'prayer_journal_screen.dart';
import 'prayer_reminders_screen.dart';
import 'prayer_time_labels.dart';

class PrayerTimetableScreen extends ConsumerStatefulWidget {
  const PrayerTimetableScreen({super.key});

  @override
  ConsumerState<PrayerTimetableScreen> createState() =>
      _PrayerTimetableScreenState();
}

class _PrayerTimetableScreenState extends ConsumerState<PrayerTimetableScreen> {
  late final AppLifecycleListener _lifecycle;
  final _alarmFocus = FocusNode();
  final _remindersFocus = FocusNode();
  final _journalFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(prayerTimetableProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _alarmFocus.dispose();
    _remindersFocus.dispose();
    _journalFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(prayerTimetableProvider);
    final viewModel = ref.read(prayerTimetableProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.screenEdge,
        title: Text(l10n.tabPrayer),
        actions: [
          IconButton(
            key: const Key('fajr-alarm'),
            focusNode: _alarmFocus,
            tooltip: l10n.fajrAlarmTitle,
            onPressed: () => unawaited(
              Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const FajrAlarmScreen()),
              ),
            ),
            icon: Icon(Icons.alarm, semanticLabel: l10n.fajrAlarmTitle),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            Wrap(
              alignment: WrapAlignment.start,
              spacing: VaslSpace.s12,
              runSpacing: VaslSpace.s8,
              children: [
                OutlinedButton(
                  key: const Key('prayer-reminders'),
                  focusNode: _remindersFocus,
                  onPressed: () => unawaited(
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const PrayerRemindersScreen(),
                      ),
                    ),
                  ),
                  child: Text(l10n.prayerRemindersTitle),
                ),
                OutlinedButton(
                  key: const Key('prayer-journal'),
                  focusNode: _journalFocus,
                  onPressed: () => unawaited(
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const PrayerJournalScreen(),
                      ),
                    ),
                  ),
                  child: Text(l10n.prayerJournalTitle),
                ),
              ],
            ),
            const SizedBox(height: VaslSpace.s12),
            state.when(
              skipLoadingOnRefresh: false,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _TimetableStatus(
                message: l10n.prayerTimetableLoadError,
                action: l10n.prayerTimetableRetry,
                onPressed: viewModel.refresh,
              ),
              data: (data) => data == null
                  ? _TimetableStatus(
                      message: l10n.prayerTimetableNoCity,
                      action: l10n.prayerCityChoose,
                      onPressed: () => unawaited(
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => const PrayerCityPickerScreen(),
                          ),
                        ),
                      ),
                    )
                  : _TimetableDetails(
                      data: data,
                      onBrowse: viewModel.browseBy,
                      onToday: viewModel.showToday,
                      onCorrection: viewModel.saveCorrection,
                      onCalculationSettings: () => unawaited(
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => PrayerCalculationSettingsScreen(
                              settings: data.settings,
                              onSave: (draft) => ref
                                  .read(prayerTimetableProvider.notifier)
                                  .saveCalculationSettings(draft),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimetableStatus extends StatelessWidget {
  const _TimetableStatus({
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(liveRegion: true, child: Text(message)),
      const SizedBox(height: VaslSpace.s8),
      OutlinedButton(onPressed: onPressed, child: Text(action)),
    ],
  );
}

class _TimetableDetails extends StatelessWidget {
  const _TimetableDetails({
    required this.data,
    required this.onBrowse,
    required this.onToday,
    required this.onCorrection,
    required this.onCalculationSettings,
  });

  final PrayerTimetableViewData data;
  final ValueChanged<int> onBrowse;
  final VoidCallback onToday;
  final Future<void> Function(int) onCorrection;
  final VoidCallback onCalculationSettings;

  @override
  Widget build(BuildContext context) {
    final timetable = data.timetable;
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final zone = prayerTimeZone(timetable.city.timeZoneId);
    final theme = Theme.of(context).textTheme;
    final muted = VaslColors.of(context).muted;
    final hijri = timetable.hijriDate;
    final next = timetable.nextPrayer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(timetable.city.name, style: theme.headlineLarge),
        const SizedBox(height: VaslSpace.s8),
        Row(
          children: [
            _DateButton(
              key: const Key('prayer-previous-date'),
              label: l10n.prayerPreviousDate,
              onPressed: data.savingSettings ? null : () => onBrowse(-1),
              icon: Icons.chevron_left,
            ),
            Expanded(
              child: Text(
                dates.formatFullDate(timetable.date),
                textAlign: TextAlign.center,
                style: theme.titleMedium,
              ),
            ),
            _DateButton(
              key: const Key('prayer-next-date'),
              label: l10n.prayerNextDate,
              onPressed: data.savingSettings ? null : () => onBrowse(1),
              icon: Icons.chevron_right,
            ),
          ],
        ),
        Text(
          hijri == null
              ? l10n.prayerHijriUnavailable
              : l10n.prayerHijriDate(
                  '${hijri.day}',
                  '${hijri.month}',
                  '${hijri.year}',
                ),
          textAlign: TextAlign.center,
          style: theme.bodyMedium?.copyWith(color: muted),
        ),
        if (!data.followingToday)
          Center(
            child: TextButton(
              onPressed: data.savingSettings ? null : onToday,
              child: Text(l10n.prayerToday),
            ),
          ),
        if (data.followingToday && next != null) ...[
          const SizedBox(height: VaslSpace.sectionGap),
          _Countdown(
            prayer: next.prayer,
            remaining: next.at.difference(data.now),
          ),
        ],
        const SizedBox(height: VaslSpace.sectionGap),
        for (final prayer in PrayerTime.values)
          _PrayerTimeRow(
            label: prayerName(l10n, prayer),
            value: switch (timetable.entries[prayer]) {
              final DateTime instant => dates.formatTimeOfDay(
                TimeOfDay.fromDateTime(tz.TZDateTime.from(instant, zone)),
                alwaysUse24HourFormat: true,
              ),
              null => l10n.prayerTimetableUnavailable,
            },
          ),
        const SizedBox(height: VaslSpace.sectionGap),
        PrayerAdditionalTimesSection(
          key: const Key('prayer-additional-times'),
          timetable: timetable,
        ),
        const SizedBox(height: VaslSpace.sectionGap),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const Key('prayer-calculation-settings'),
            onPressed: data.savingSettings ? null : onCalculationSettings,
            child: Text(l10n.prayerCalculationSettings),
          ),
        ),
        const SizedBox(height: VaslSpace.s16),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: VaslSpace.s12,
          children: [
            Text(l10n.prayerHijriCorrection, style: theme.bodyLarge),
            DropdownButton<int>(
              key: const Key('prayer-hijri-correction'),
              value: data.settings.hijriCorrection,
              onChanged: data.savingSettings
                  ? null
                  : (value) {
                      if (value != null) unawaited(onCorrection(value));
                    },
              items: [
                DropdownMenuItem(value: -1, child: Text(l10n.prayerHijriMinus)),
                DropdownMenuItem(value: 0, child: Text(l10n.prayerHijriZero)),
                DropdownMenuItem(value: 1, child: Text(l10n.prayerHijriPlus)),
              ],
            ),
          ],
        ),
        if (data.correctionFailed)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.prayerHijriSaveError,
              style: theme.bodyMedium?.copyWith(
                color: VaslColors.of(context).error,
              ),
            ),
          ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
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

class _Countdown extends StatelessWidget {
  const _Countdown({required this.prayer, required this.remaining});

  final PrayerTime prayer;
  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final seconds = remaining.isNegative
        ? 0
        : (remaining.inMilliseconds + Duration.millisecondsPerSecond - 1) ~/
              Duration.millisecondsPerSecond;
    final hours = seconds ~/ Duration.secondsPerHour;
    final minutes =
        seconds ~/ Duration.secondsPerMinute % Duration.minutesPerHour;
    final partSeconds = seconds % Duration.secondsPerMinute;
    final digits = NumberFormat('00', l10n.localeName);

    return MergeSemantics(
      key: const Key('prayer-countdown'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.prayerNext, style: theme.titleMedium),
          Text(prayerName(l10n, prayer), style: theme.headlineMedium),
          Semantics(
            label: l10n.prayerCountdownSpoken(hours, minutes, partSeconds),
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${digits.format(hours)}:${digits.format(minutes)}:${digits.format(partSeconds)}',
                style: theme.displayMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerTimeRow extends StatelessWidget {
  const _PrayerTimeRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: VaslSize.hairline),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: VaslSpace.s12),
          child: MergeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: VaslSpace.s12,
              runSpacing: VaslSpace.s4,
              children: [
                Text(label, style: theme.bodyLarge),
                Text(
                  value,
                  style: theme.bodyLarge?.copyWith(
                    color: VaslColors.of(context).muted,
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
