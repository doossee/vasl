import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/prayer_reminder.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/prayer_reminders_view_model.dart';
import 'prayer_time_labels.dart';

class PrayerRemindersScreen extends ConsumerStatefulWidget {
  const PrayerRemindersScreen({super.key});

  @override
  ConsumerState<PrayerRemindersScreen> createState() =>
      _PrayerRemindersScreenState();
}

class _PrayerRemindersScreenState extends ConsumerState<PrayerRemindersScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // App-level foreground reconciliation remains responsible for scheduling.
        ref.invalidate(prayerReminderStatusProvider);
        ref.invalidate(prayerReminderHasTimetableProvider);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timetable = ref.watch(prayerReminderHasTimetableProvider);
    final choices = ref.watch(prayerReminderChoicesProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.s8,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        title: Text(l10n.prayerRemindersTitle, maxLines: 2),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            if (timetable.hasError) ...[
              _ReminderMessage(l10n.prayerTimetableLoadError, error: true),
              _ReminderAction(
                key: const Key('prayer-reminder-retry-timetable'),
                label: l10n.prayerTimetableRetry,
                onPressed: () =>
                    ref.invalidate(prayerReminderHasTimetableProvider),
              ),
              const SizedBox(height: VaslSpace.s12),
            ] else if (timetable.asData?.value == false) ...[
              _ReminderMessage(l10n.prayerReminderNoTimetable),
              const SizedBox(height: VaslSpace.s12),
            ],
            const _DeliveryStatus(),
            const SizedBox(height: VaslSpace.sectionGap),
            choices.when(
              loading: () =>
                  _ReminderMessage(l10n.prayerReminderLoadingPreferences),
              error: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ReminderMessage(
                    l10n.prayerReminderPreferencesError,
                    error: true,
                  ),
                  _ReminderAction(
                    key: const Key('prayer-reminder-retry-preferences'),
                    label: l10n.prayerTimetableRetry,
                    onPressed: () =>
                        ref.invalidate(prayerReminderChoicesProvider),
                  ),
                ],
              ),
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.prayerReminderPreferences,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: VaslSpace.s12),
                  for (final prayer in reminderPrayers) ...[
                    _PrayerReminderRow(prayer: prayer, choices: data),
                    const SizedBox(height: VaslSpace.s8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryStatus extends ConsumerWidget {
  const _DeliveryStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(prayerReminderStatusProvider);
    final settings = ref.watch(prayerReminderSettingsProvider);
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    Widget recovery(String label, PrayerReminderRecovery action) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ReminderAction(
          label: label,
          onPressed: settings.opening != null
              ? null
              : () => unawaited(
                  ref
                      .read(prayerReminderSettingsProvider.notifier)
                      .open(action),
                ),
        ),
        if (settings.opening == action)
          _ReminderMessage(l10n.prayerReminderOpeningSettings),
        if (settings.failed == action)
          _ReminderMessage(l10n.prayerReminderSettingsError, error: true),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.prayerReminderDelivery,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: VaslSpace.s8),
        ...status.when(
          skipLoadingOnRefresh: false,
          loading: () => [
            _ReminderMessage(l10n.prayerReminderCheckingDelivery),
          ],
          error: (_, _) => [
            _ReminderMessage(l10n.prayerReminderStatusError, error: true),
            _ReminderAction(
              key: const Key('prayer-reminder-retry-status'),
              label: l10n.prayerTimetableRetry,
              onPressed: () => ref.invalidate(prayerReminderStatusProvider),
            ),
          ],
          data: (access) => !access.supported
              ? [_ReminderMessage(l10n.prayerReminderUnsupported)]
              : [
                  if (!access.notificationsAllowed ||
                      (android && !access.exactAlarmsAllowed))
                    _ReminderMessage(l10n.prayerReminderDeliveryDisabled),
                  _ReminderMessage(
                    access.notificationsAllowed
                        ? l10n.prayerReminderNotificationsAllowed
                        : l10n.prayerReminderNotificationsDenied,
                  ),
                  if (!access.notificationsAllowed)
                    recovery(
                      l10n.prayerReminderOpenNotificationSettings,
                      PrayerReminderRecovery.notifications,
                    ),
                  if (android) ...[
                    const SizedBox(height: VaslSpace.s8),
                    _ReminderMessage(
                      access.exactAlarmsAllowed
                          ? l10n.prayerReminderExactAlarmsAllowed
                          : l10n.prayerReminderExactAlarmsDenied,
                    ),
                    if (!access.exactAlarmsAllowed)
                      recovery(
                        l10n.prayerReminderOpenExactAlarmSettings,
                        PrayerReminderRecovery.exactAlarms,
                      ),
                    const SizedBox(height: VaslSpace.s8),
                    _ReminderMessage(
                      access.batteryRestricted
                          ? l10n.prayerReminderBatteryRestricted
                          : l10n.prayerReminderBatteryUnrestricted,
                    ),
                    if (access.batteryRestricted)
                      recovery(
                        l10n.prayerReminderOpenBatterySettings,
                        PrayerReminderRecovery.battery,
                      ),
                  ],
                ],
        ),
      ],
    );
  }
}

class _PrayerReminderRow extends ConsumerWidget {
  const _PrayerReminderRow({required this.prayer, required this.choices});

  final PrayerTime prayer;
  final PrayerReminderChoices choices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final name = prayerName(l10n, prayer);
    final preference = choices.preferences[prayer];
    final mode = preference?.mode;
    final label = mode == null
        ? l10n.prayerReminderModeUnconfirmed
        : _modeLabel(l10n, mode);
    final timingLabel = preference == null
        ? l10n.prayerReminderModeUnconfirmed
        : _leadTimeLabel(l10n, preference.leadTime);
    final pending = choices.saving == prayer;
    final canEdit = choices.saving == null && mode != null;

    Future<void> choose() async {
      final selected = await showDialog<PrayerReminderMode>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(name),
          children: [
            for (final option in PrayerReminderMode.values)
              Semantics(
                selected: option == mode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VaslSpace.s16,
                  ),
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(option),
                    child: Wrap(
                      spacing: VaslSpace.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(_modeLabel(l10n, option)),
                        if (option == mode)
                          const ExcludeSemantics(child: Icon(Icons.check)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
      if (selected != null && context.mounted) {
        await ref
            .read(prayerReminderChoicesProvider.notifier)
            .selectMode(prayer, selected);
      }
    }

    void edit() => unawaited(choose());

    Future<void> chooseTiming() async {
      final selected = await showDialog<Duration>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(name),
          children: [
            for (final option in reminderLeadTimeOptions)
              Semantics(
                selected: preference?.leadTime == option,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VaslSpace.s16,
                  ),
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(option),
                    child: Wrap(
                      spacing: VaslSpace.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(_leadTimeLabel(l10n, option)),
                        if (preference?.leadTime == option)
                          const ExcludeSemantics(child: Icon(Icons.check)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
      if (selected != null && context.mounted) {
        await ref
            .read(prayerReminderChoicesProvider.notifier)
            .selectLeadTime(prayer, selected);
      }
    }

    void editTiming() => unawaited(chooseTiming());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          key: Key('prayer-reminder-${prayer.name}'),
          container: true,
          label: name,
          value: label,
          button: true,
          enabled: canEdit,
          onTap: canEdit ? edit : null,
          excludeSemantics: true,
          child: OutlinedButton(
            onPressed: canEdit ? edit : null,
            style: OutlinedButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: VaslSpace.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.bodyLarge),
                  Text(label, style: theme.bodyMedium),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: VaslSpace.s4),
        Semantics(
          key: Key('prayer-reminder-timing-${prayer.name}'),
          container: true,
          label: l10n.prayerReminderTimingFor(name),
          value: timingLabel,
          button: true,
          enabled: canEdit,
          onTap: canEdit ? editTiming : null,
          excludeSemantics: true,
          child: OutlinedButton(
            onPressed: canEdit ? editTiming : null,
            style: OutlinedButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
            ),
            child: Text(l10n.prayerReminderTiming(timingLabel)),
          ),
        ),
        if (pending) _ReminderMessage(l10n.prayerReminderSaving),
        if (choices.failed.containsKey(prayer)) ...[
          _ReminderMessage(l10n.prayerReminderSaveError, error: true),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _ReminderAction(
              key: const Key('prayer-reminder-retry-save'),
              label: l10n.prayerTimetableRetry,
              semanticLabel: l10n.prayerReminderRetrySave(name),
              onPressed: choices.saving != null
                  ? null
                  : () => unawaited(
                      ref
                          .read(prayerReminderChoicesProvider.notifier)
                          .retrySave(prayer),
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReminderMessage extends StatelessWidget {
  const _ReminderMessage(this.label, {this.error = false});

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

class _ReminderAction extends StatelessWidget {
  const _ReminderAction({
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

String _leadTimeLabel(AppLocalizations l10n, Duration leadTime) {
  final minutes = leadTime.inMinutes;
  return minutes == 0
      ? l10n.prayerReminderTimingOnTime
      : l10n.prayerReminderTimingMinutesBefore(minutes);
}

String _modeLabel(AppLocalizations l10n, PrayerReminderMode mode) =>
    switch (mode) {
      PrayerReminderMode.off => l10n.prayerReminderModeOff,
      PrayerReminderMode.vibration => l10n.prayerReminderModeVibration,
      PrayerReminderMode.shortAdhan => l10n.prayerReminderModeShortAdhan,
      PrayerReminderMode.fullAdhan => l10n.prayerReminderModeFullAdhan,
    };
