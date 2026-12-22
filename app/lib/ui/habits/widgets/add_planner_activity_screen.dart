import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../prayer/widgets/prayer_time_labels.dart';
import '../view_models/add_planner_activity_view_model.dart';
import 'habit_life_area.dart';

class AddPlannerActivityScreen extends ConsumerWidget {
  const AddPlannerActivityScreen({
    super.key,
    this.activity,
    this.allowPrayer = false,
    this.quickDraft,
  }) : assert(activity == null || quickDraft == null);

  final PlannerActivity? activity;
  final bool allowPrayer;
  final ({String title, PlannerPrayerStart start})? quickDraft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final initialDate = activity?.draft.start.date ?? quickDraft?.start.date;
    final date = initialDate == null
        ? ref.watch(activityEntryDateProvider)
        : AsyncData(initialDate);
    final saving = ref.watch(addPlannerActivityViewModelProvider).isLoading;
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            activity == null ? l10n.activityAdd : l10n.plannerEditActivity,
            maxLines: 2,
          ),
          toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
          automaticallyImplyLeading: !saving,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            children: date.when(
              data: (date) => [
                _ActivityForm(
                  date: date,
                  activity: activity,
                  allowPrayer:
                      allowPrayer || activity != null || quickDraft != null,
                  quickDraft: quickDraft,
                ),
              ],
              loading: () => [
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.activityLoadingDate),
                ),
              ],
              error: (_, _) => [
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.activityDateError),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => ref.invalidate(activityEntryDateProvider),
                    child: Text(l10n.habitCalendarRetry),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityForm extends ConsumerStatefulWidget {
  const _ActivityForm({
    required this.date,
    required this.activity,
    required this.allowPrayer,
    required this.quickDraft,
  });

  final DateTime date;
  final PlannerActivity? activity;
  final bool allowPrayer;
  final ({String title, PlannerPrayerStart start})? quickDraft;

  PlannerStart? get initialStart => activity?.draft.start ?? quickDraft?.start;

  @override
  ConsumerState<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends ConsumerState<_ActivityForm> {
  final _form = GlobalKey<FormState>();
  String _title = '';
  int? _start;
  Duration? _duration;
  String? _area;
  PrayerTime? _prayer;
  Duration? _offset;
  bool _relative = false;

  @override
  void initState() {
    super.initState();
    final draft = widget.activity?.draft;
    _area = draft?.categoryKey;
    if (widget.initialStart case PlannerPrayerStart(:final prayer)) {
      _relative = true;
      _prayer = prayer;
    }
  }

  Future<void> _save() async {
    final form = _form.currentState!;
    if (!form.validate()) return;
    form.save();
    FocusScope.of(context).unfocus();
    final saved = await ref
        .read(addPlannerActivityViewModelProvider.notifier)
        .save((
          title: _title,
          categoryKey: _area!,
          duration: _duration!,
          start: _relative
              ? PlannerPrayerStart(
                  date: widget.date,
                  prayer: _prayer!,
                  offset: _offset!,
                )
              : PlannerFixedStart(date: widget.date, minuteOfDay: _start!),
        ), id: widget.activity?.id);
    if (mounted && saved) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(addPlannerActivityViewModelProvider);
    final editable = !state.isLoading;
    final draft = widget.activity?.draft;
    final initialStart = widget.initialStart;
    final initialArea = draft?.categoryKey;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(DateFormat.yMd(l10n.localeName).format(widget.date)),
          const SizedBox(height: VaslSpace.s16),
          TextFormField(
            key: const Key('activity-name'),
            initialValue: draft?.title ?? widget.quickDraft?.title,
            decoration: InputDecoration(labelText: l10n.activityName),
            enabled: editable,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? l10n.activityNameError : null,
            onSaved: (value) => _title = value!.trim(),
          ),
          const SizedBox(height: VaslSpace.s16),
          if (widget.allowPrayer) ...[
            Wrap(
              spacing: VaslSpace.s8,
              children: [
                ChoiceChip(
                  label: Text(l10n.plannerFixedTime),
                  selected: !_relative,
                  onSelected: editable
                      ? (_) => setState(() => _relative = false)
                      : null,
                ),
                ChoiceChip(
                  label: Text(l10n.plannerPrayerRelative),
                  selected: _relative,
                  onSelected: editable
                      ? (_) => setState(() => _relative = true)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: VaslSpace.s16),
          ],
          if (_relative) ...[
            DropdownButtonFormField<PrayerTime>(
              key: const Key('activity-prayer'),
              initialValue: _prayer,
              decoration: InputDecoration(
                labelText: l10n.plannerPrayerRelative,
              ),
              isExpanded: true,
              itemHeight: null,
              items: [
                for (final prayer in PrayerTime.values)
                  if (prayer != PrayerTime.sunrise)
                    DropdownMenuItem(
                      value: prayer,
                      child: Text(prayerName(l10n, prayer)),
                    ),
              ],
              onChanged: editable ? (value) => _prayer = value : null,
              validator: (value) =>
                  value == null ? l10n.plannerPrayerRequired : null,
            ),
            const SizedBox(height: VaslSpace.s16),
            TextFormField(
              key: const Key('activity-offset'),
              initialValue: initialStart is PlannerPrayerStart
                  ? '${initialStart.offset.inMinutes}'
                  : '0',
              decoration: InputDecoration(labelText: l10n.plannerPrayerOffset),
              enabled: editable,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              validator: (value) => _signedMinutes(value) == null
                  ? l10n.plannerOffsetError
                  : null,
              onSaved: (value) => _offset = _signedMinutes(value),
            ),
          ] else
            TextFormField(
              key: const Key('activity-time'),
              initialValue: initialStart is PlannerFixedStart
                  ? _clockText(initialStart.minuteOfDay)
                  : null,
              decoration: InputDecoration(labelText: l10n.activityTime),
              enabled: editable,
              keyboardType: TextInputType.datetime,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _minuteOfDay(value) == null ? l10n.activityTimeError : null,
              onSaved: (value) => _start = _minuteOfDay(value),
            ),
          const SizedBox(height: VaslSpace.s16),
          TextFormField(
            key: const Key('activity-duration'),
            initialValue: draft == null ? null : '${draft.duration.inMinutes}',
            decoration: InputDecoration(labelText: l10n.activityDuration),
            enabled: editable,
            keyboardType: TextInputType.number,
            validator: (value) => _positiveDuration(value) == null
                ? l10n.activityDurationError
                : null,
            onSaved: (value) => _duration = _positiveDuration(value),
          ),
          const SizedBox(height: VaslSpace.s16),
          DropdownButtonFormField<String>(
            key: const Key('activity-area'),
            initialValue: initialArea,
            decoration: InputDecoration(labelText: l10n.activityArea),
            isExpanded: true,
            itemHeight: null,
            items: [
              for (final area in HabitLifeArea.values)
                DropdownMenuItem(
                  value: area.name,
                  child: Text(area.label(l10n)),
                ),
              if (initialArea != null &&
                  !HabitLifeArea.values.any((area) => area.name == initialArea))
                DropdownMenuItem(
                  value: initialArea,
                  child: Text(
                    HabitLifeArea.fromCategory(initialArea)?.label(l10n) ??
                        l10n.plannerTimelineOtherArea,
                  ),
                ),
            ],
            onChanged: editable ? (value) => _area = value : null,
            validator: (value) => value == null ? l10n.activityAreaError : null,
          ),
          if (state.hasError) ...[
            const SizedBox(height: VaslSpace.s16),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.activitySaveError,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: VaslColors.of(context).error),
              ),
            ),
          ],
          const SizedBox(height: VaslSpace.s24),
          FilledButton(
            key: const Key('activity-save'),
            onPressed: editable ? _save : null,
            child: Text(state.isLoading ? l10n.activitySaving : l10n.save),
          ),
          const SizedBox(height: VaslSpace.s8),
          TextButton(
            onPressed: editable ? () => Navigator.of(context).pop() : null,
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}

String _clockText(int minute) {
  final hours = minute ~/ Duration.minutesPerHour;
  final minutes = minute % Duration.minutesPerHour;
  return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
}

Duration? _signedMinutes(String? value) {
  final minutes = int.tryParse(value?.trim() ?? '', radix: 10);
  if (minutes == null) return null;
  final duration = Duration(minutes: minutes);
  return duration.inMinutes == minutes ? duration : null;
}

final _timePattern = RegExp(r'^(\d{1,2}):(\d{2})$');

int? _minuteOfDay(String? value) {
  final time = _timePattern.firstMatch(value?.trim() ?? '');
  if (time == null) return null;
  final hour = int.parse(time[1]!);
  final minute = int.parse(time[2]!);
  if (hour >= Duration.hoursPerDay || minute >= Duration.minutesPerHour) {
    return null;
  }
  return hour * Duration.minutesPerHour + minute;
}

Duration? _positiveDuration(String? value) {
  final minutes = int.tryParse(value?.trim() ?? '', radix: 10);
  if (minutes == null || minutes <= 0) return null;
  final duration = Duration(minutes: minutes);
  return duration.inMinutes == minutes ? duration : null;
}
