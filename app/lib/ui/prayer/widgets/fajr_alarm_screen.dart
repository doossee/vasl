import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/models/fajr_alarm.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_reminder.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/fajr_alarm_view_model.dart';
import '../view_models/prayer_location_view_model.dart';

class FajrAlarmScreen extends ConsumerStatefulWidget {
  const FajrAlarmScreen({super.key});

  @override
  ConsumerState<FajrAlarmScreen> createState() => _FajrAlarmScreenState();
}

class _FajrAlarmScreenState extends ConsumerState<FajrAlarmScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // Foreground reconciliation refreshes the preview and permissions.
        ref.invalidate(fajrAlarmViewProvider);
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
    final state = ref.watch(fajrAlarmViewProvider);
    final viewModel = ref.read(fajrAlarmViewProvider.notifier);
    final city = ref.watch(prayerCityProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.s8,
        toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
        title: Text(l10n.fajrAlarmTitle, maxLines: 2),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(VaslSpace.screenEdge),
          children: [
            state.when(
              skipLoadingOnRefresh: false,
              loading: () => _AlarmMessage(l10n.fajrAlarmLoading),
              error: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AlarmMessage(l10n.fajrAlarmLoadError, error: true),
                  _AlarmAction(
                    key: const Key('fajr-alarm-retry-load'),
                    label: l10n.prayerTimetableRetry,
                    onPressed: () => ref.invalidate(fajrAlarmViewProvider),
                  ),
                ],
              ),
              data: (data) => _AlarmDetails(
                view: data,
                zone: prayerTimeZone(city?.timeZoneId ?? 'UTC'),
                onEnabled: viewModel.setEnabled,
                onOffset: viewModel.setOffset,
                onRetrySave: viewModel.retrySave,
                onReload: viewModel.reload,
                onOpenSettings: viewModel.openSettings,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlarmDetails extends StatelessWidget {
  const _AlarmDetails({
    required this.view,
    required this.zone,
    required this.onEnabled,
    required this.onOffset,
    required this.onRetrySave,
    required this.onReload,
    required this.onOpenSettings,
  });

  final FajrAlarmView view;
  final tz.Location zone;
  final Future<void> Function(bool) onEnabled;
  final Future<void> Function(int) onOffset;
  final Future<void> Function() onRetrySave;
  final Future<void> Function() onReload;
  final Future<void> Function(PrayerReminderRecovery) onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final alarm = view.alarm;
    final enabled = alarm.preference.enabled;
    final busy = view.saving || view.unconfirmed;
    final maximum = alarm.maximumOffsetMinutes;
    final effectiveMaximum = maximum == null
        ? null
        : maximum > alarm.preference.offsetMinutes
        ? maximum
        : alarm.preference.offsetMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          key: const Key('fajr-alarm-enabled'),
          container: true,
          toggled: enabled,
          enabled: !busy,
          label: l10n.fajrAlarmEnable,
          onTap: busy ? null : () => unawaited(onEnabled(!enabled)),
          excludeSemantics: true,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.fajrAlarmEnable),
            value: enabled,
            onChanged: busy ? null : (value) => unawaited(onEnabled(value)),
          ),
        ),
        if (view.unconfirmed) ...[
          _AlarmMessage(l10n.fajrAlarmUnconfirmed, error: true),
          _AlarmAction(
            key: const Key('fajr-alarm-reload'),
            label: l10n.prayerTimetableRetry,
            semanticLabel: l10n.fajrAlarmReload,
            onPressed: () => unawaited(onReload()),
          ),
        ] else if (view.saving)
          _AlarmMessage(l10n.fajrAlarmSaving)
        else if (view.failedSave != null) ...[
          _AlarmMessage(l10n.fajrAlarmSaveError, error: true),
          _AlarmAction(
            key: const Key('fajr-alarm-retry-save'),
            label: l10n.prayerTimetableRetry,
            semanticLabel: l10n.fajrAlarmRetrySave,
            onPressed: () => unawaited(onRetrySave()),
          ),
        ],
        if (alarm.block != null) ...[
          const SizedBox(height: VaslSpace.s8),
          _BlockNotice(
            block: alarm.block!,
            opening: view.opening,
            failed: view.failedRecovery,
            busy: busy,
            onOpenSettings: onOpenSettings,
          ),
        ],
        const SizedBox(height: VaslSpace.sectionGap),
        Semantics(
          container: true,
          header: true,
          child: Text(l10n.fajrAlarmNext, style: theme.titleMedium),
        ),
        const SizedBox(height: VaslSpace.s8),
        if (alarm.next == null)
          _AlarmMessage(
            maximum == null
                ? l10n.prayerReminderNoTimetable
                : l10n.fajrAlarmNoneForOffset,
          )
        else
          _AlarmPreview(
            preview: alarm.next!,
            offsetMinutes: alarm.preference.offsetMinutes,
            zone: zone,
          ),
        if (maximum != null) ...[
          const SizedBox(height: VaslSpace.sectionGap),
          Semantics(
            container: true,
            header: true,
            child: Text(l10n.fajrAlarmOffset, style: theme.titleMedium),
          ),
          const SizedBox(height: VaslSpace.s8),
          Text(
            _offsetLabel(l10n, alarm.preference.offsetMinutes),
            style: theme.bodyLarge,
          ),
          if (effectiveMaximum! > 0) ...[
            const SizedBox(height: VaslSpace.s8),
            _OffsetSlider(
              offset: alarm.preference.offsetMinutes,
              maximum: effectiveMaximum,
              enabled: !busy,
              onChanged: onOffset,
            ),
          ],
          const SizedBox(height: VaslSpace.s4),
          Text(l10n.fajrAlarmTodayWindow(maximum), style: theme.bodySmall),
        ],
      ],
    );
  }
}

class _BlockNotice extends StatelessWidget {
  const _BlockNotice({
    required this.block,
    required this.opening,
    required this.failed,
    required this.busy,
    required this.onOpenSettings,
  });

  final FajrAlarmBlock block;
  final PrayerReminderRecovery? opening;
  final PrayerReminderRecovery? failed;
  final bool busy;
  final Future<void> Function(PrayerReminderRecovery) onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (message, action, recovery) = switch (block) {
      FajrAlarmBlock.unsupported => (l10n.fajrAlarmUnsupported, null, null),
      FajrAlarmBlock.notifications => (
        l10n.fajrAlarmNotificationsBlocked,
        l10n.prayerReminderOpenNotificationSettings,
        PrayerReminderRecovery.notifications,
      ),
      FajrAlarmBlock.exactAlarms => (
        l10n.fajrAlarmExactAlarmsBlocked,
        l10n.prayerReminderOpenExactAlarmSettings,
        PrayerReminderRecovery.exactAlarms,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AlarmMessage(message),
        if (action != null && recovery != null) ...[
          _AlarmAction(
            key: Key('fajr-alarm-open-${recovery.name}'),
            label: action,
            onPressed: busy || opening != null
                ? null
                : () => unawaited(onOpenSettings(recovery)),
          ),
          if (opening != null)
            _AlarmMessage(l10n.prayerReminderOpeningSettings),
          if (failed != null)
            _AlarmMessage(l10n.prayerReminderSettingsError, error: true),
        ],
      ],
    );
  }
}

class _AlarmPreview extends StatelessWidget {
  const _AlarmPreview({
    required this.preview,
    required this.offsetMinutes,
    required this.zone,
  });

  final FajrAlarmPreview preview;
  final int offsetMinutes;
  final tz.Location zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final muted = VaslColors.of(context).muted;
    final localAt = tz.TZDateTime.from(preview.at, zone);
    final localFajr = tz.TZDateTime.from(preview.fajr, zone);
    final localSunrise = tz.TZDateTime.from(preview.sunrise, zone);

    String time(DateTime instant) => dates.formatTimeOfDay(
      TimeOfDay.fromDateTime(instant),
      alwaysUse24HourFormat: true,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(time(localAt), style: theme.displayMedium),
        Text(
          dates.formatFullDate(localAt),
          style: theme.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: VaslSpace.s12),
        _PreviewRow(label: l10n.prayerReminderFajr, value: time(localFajr)),
        _PreviewRow(label: l10n.prayerSunrise, value: time(localSunrise)),
      ],
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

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

class _OffsetSlider extends StatefulWidget {
  const _OffsetSlider({
    required this.offset,
    required this.maximum,
    required this.enabled,
    required this.onChanged,
  });

  final int offset;
  final int maximum;
  final bool enabled;
  final Future<void> Function(int) onChanged;

  @override
  State<_OffsetSlider> createState() => _OffsetSliderState();
}

class _OffsetSliderState extends State<_OffsetSlider> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = (_dragValue ?? widget.offset.toDouble())
        .clamp(0.0, widget.maximum.toDouble())
        .toDouble();
    return MergeSemantics(
      child: Semantics(
        key: const Key('fajr-alarm-offset-semantics'),
        container: true,
        label: l10n.fajrAlarmOffset,
        value: _offsetLabel(l10n, widget.offset),
        onIncrease: widget.enabled && widget.offset < widget.maximum
            ? () => unawaited(widget.onChanged(widget.offset + 1))
            : null,
        onDecrease: widget.enabled && widget.offset > 0
            ? () => unawaited(widget.onChanged(widget.offset - 1))
            : null,
        increasedValue: widget.offset < widget.maximum
            ? _offsetLabel(l10n, widget.offset + 1)
            : null,
        decreasedValue: widget.offset > 0
            ? _offsetLabel(l10n, widget.offset - 1)
            : null,
        child: ExcludeSemantics(
          child: Slider(
            key: const Key('fajr-alarm-offset'),
            value: value,
            min: 0,
            max: widget.maximum.toDouble(),
            divisions: widget.maximum > 0 ? widget.maximum : null,
            onChanged: widget.enabled && widget.maximum > 0
                ? (value) => setState(() => _dragValue = value)
                : null,
            onChangeEnd: widget.enabled && widget.maximum > 0
                ? (value) {
                    final next = value.round();
                    setState(() => _dragValue = value);
                    unawaited(
                      widget.onChanged(next).whenComplete(() {
                        if (mounted) setState(() => _dragValue = null);
                      }),
                    );
                  }
                : null,
          ),
        ),
      ),
    );
  }
}

class _AlarmMessage extends StatelessWidget {
  const _AlarmMessage(this.label, {this.error = false});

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

class _AlarmAction extends StatelessWidget {
  const _AlarmAction({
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

String _offsetLabel(AppLocalizations l10n, int minutes) => minutes == 0
    ? l10n.fajrAlarmOffsetAtFajr
    : l10n.fajrAlarmOffsetMinutes(minutes);
