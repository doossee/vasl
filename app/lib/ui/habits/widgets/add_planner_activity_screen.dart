import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/planner_activity.dart';
import '../../../domain/models/planner_recurrence.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../prayer/widgets/prayer_time_labels.dart';
import '../view_models/add_planner_activity_view_model.dart';
import '../view_models/browsed_planner_activity_dates.dart';
import '../view_models/planner_occurrence_repeat.dart';
import 'habit_life_area.dart';
import 'planner_calendar_labels.dart';

class AddPlannerActivityScreen extends ConsumerWidget {
  const AddPlannerActivityScreen({
    super.key,
    this.activity,
    this.occurrence,
    this.editScope,
    this.allowPrayer = false,
    this.initialDate,
    this.browsedDay,
    this.quickDraft,
  }) : assert(activity == null || quickDraft == null),
       assert(activity == null || occurrence == null),
       assert(occurrence == null || editScope != null),
       assert(occurrence == null || quickDraft == null);

  final PlannerActivity? activity;
  final PlannerOccurrence? occurrence;
  final PlannerRecurringEditScope? editScope;
  final bool allowPrayer;
  final DateTime? initialDate;
  final BrowsedPlannerDay? browsedDay;
  final ({String title, PrayerTime prayer})? quickDraft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draftDate =
        activity?.draft.start.date ??
        occurrence?.draft.start.date ??
        initialDate;
    final browsed = activity == null && occurrence == null ? browsedDay : null;
    final anchors = browsed == null
        ? null
        : ref.watch(browsedActivityDatesProvider(browsed));
    final date = browsed != null
        ? anchors!.whenData((_) => browsed.day.date)
        : draftDate == null
        ? ref.watch(activityEntryDateProvider)
        : AsyncData(draftDate);
    final saving = ref.watch(addPlannerActivityViewModelProvider).isLoading;
    final occurrenceKey =
        occurrence != null && editScope == PlannerRecurringEditScope.future
        ? occurrence!.key
        : null;
    final repeat = occurrenceKey == null
        ? null
        : ref.watch(plannerOccurrenceRepeatProvider(occurrenceKey));
    List<Widget> dateChildren(PlannerRepeat? initialRepeat) => date.when(
      data: (date) => [
        _ActivityForm(
          date: date,
          activity: activity,
          occurrence: occurrence,
          editScope: editScope,
          initialRepeat: initialRepeat,
          allowPrayer:
              allowPrayer ||
              activity != null ||
              occurrence != null ||
              quickDraft != null,
          browsedDates: anchors?.value,
          quickDraft: quickDraft,
        ),
      ],
      loading: () => [
        Semantics(liveRegion: true, child: Text(l10n.activityLoadingDate)),
      ],
      error: (_, _) => [
        Semantics(liveRegion: true, child: Text(l10n.activityDateError)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () {
              if (browsed == null) {
                ref.invalidate(activityEntryDateProvider);
              } else {
                ref.invalidate(browsedActivityDatesProvider(browsed));
              }
            },
            child: Text(l10n.habitCalendarRetry),
          ),
        ),
      ],
    );
    final children = repeat == null
        ? dateChildren(null)
        : repeat.when(
            data: dateChildren,
            loading: () => [
              Semantics(
                liveRegion: true,
                child: Text(l10n.plannerRepeatLoading),
              ),
            ],
            error: (_, _) => [
              Semantics(
                liveRegion: true,
                child: Text(l10n.plannerRepeatLoadError),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('planner-repeat-retry'),
                  onPressed: () => ref.invalidate(
                    plannerOccurrenceRepeatProvider(occurrenceKey!),
                  ),
                  child: Text(l10n.habitCalendarRetry),
                ),
              ),
            ],
          );
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            activity == null && occurrence == null
                ? l10n.activityAdd
                : l10n.plannerEditActivity,
            maxLines: 2,
          ),
          toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
          automaticallyImplyLeading: !saving,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            children: children,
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
    required this.occurrence,
    required this.editScope,
    required this.initialRepeat,
    required this.allowPrayer,
    required this.browsedDates,
    required this.quickDraft,
  });

  final DateTime date;
  final PlannerActivity? activity;
  final PlannerOccurrence? occurrence;
  final PlannerRecurringEditScope? editScope;
  final PlannerRepeat? initialRepeat;
  final bool allowPrayer;
  final BrowsedPlannerActivityDates? browsedDates;
  final ({String title, PrayerTime prayer})? quickDraft;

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
  Duration? _offset = Duration.zero;
  bool _relative = false;
  bool _outsideDay = false;
  PlannerRepeatKind? _repeatKind;

  @override
  void initState() {
    super.initState();
    final draft = widget.activity?.draft ?? widget.occurrence?.draft;
    _area = draft?.categoryKey;
    _prayer = switch (draft?.start) {
      PlannerPrayerStart(:final prayer) => prayer,
      _ => widget.quickDraft?.prayer,
    };
    _relative = _prayer != null;
    _repeatKind =
        widget.occurrence != null &&
            widget.editScope != PlannerRecurringEditScope.future
        ? null
        : widget.initialRepeat?.kind;
  }

  List<DateTime> _candidateDates() {
    final browsed = widget.browsedDates;
    if (browsed == null) return [widget.date];
    if (_relative) {
      final prayer = _prayer;
      final offset = _offset;
      return prayer == null || offset == null
          ? []
          : browsed.relative(prayer, offset);
    }
    final minute = _start;
    return minute == null ? [] : browsed.fixed(minute);
  }

  Future<void> _save() async {
    final form = _form.currentState!;
    if (!form.validate()) return;
    form.save();
    FocusScope.of(context).unfocus();
    final candidates = _candidateDates();
    if (candidates.isEmpty) {
      setState(() => _outsideDay = true);
      return;
    }
    final date = candidates.length == 1
        ? candidates.single
        : await showDialog<DateTime>(
            context: context,
            builder: (context) => SimpleDialog(
              title: Text(AppLocalizations.of(context).plannerChooseCivilDate),
              children: [
                for (final date in candidates)
                  SimpleDialogOption(
                    onPressed: () => Navigator.of(context).pop(date),
                    child: Text(plannerFullDateLabel(context, date)),
                  ),
              ],
            ),
          );
    if (!mounted || date == null) return;
    final draft = (
      title: _title,
      categoryKey: _area!,
      duration: _duration!,
      start: _relative
          ? PlannerPrayerStart(date: date, prayer: _prayer!, offset: _offset!)
          : PlannerFixedStart(date: date, minuteOfDay: _start!),
    );
    final viewModel = ref.read(addPlannerActivityViewModelProvider.notifier);
    final occurrence = widget.occurrence;
    final repeat = _repeat();
    final bool saved;
    if (occurrence != null) {
      final scope = widget.editScope;
      saved = scope == PlannerRecurringEditScope.future
          ? await viewModel.editFrom(occurrence.key.seriesId, (
              activity: draft,
              repeat: repeat ?? PlannerRepeat.daily,
            ))
          : await viewModel.editOccurrence(occurrence.key, draft);
    } else if (widget.activity != null) {
      saved = await viewModel.save(draft, id: widget.activity!.id);
    } else if (repeat == null) {
      saved = await viewModel.save(draft);
    } else {
      saved = await viewModel.saveSeries((activity: draft, repeat: repeat));
    }
    if (mounted && saved) Navigator.of(context).pop(true);
  }

  PlannerRepeat? _repeat() => switch (_repeatKind) {
    null => null,
    PlannerRepeatKind.daily => PlannerRepeat.daily,
    PlannerRepeatKind.weekdays => PlannerRepeat.weekdays,
    PlannerRepeatKind.weekly => PlannerRepeat.weekly,
    PlannerRepeatKind.monthly => PlannerRepeat.monthly,
    PlannerRepeatKind.custom => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(addPlannerActivityViewModelProvider);
    final editable = !state.isLoading;
    final draft = widget.activity?.draft ?? widget.occurrence?.draft;
    final initialStart = draft?.start;
    final initialArea = draft?.categoryKey;
    final browsed = widget.browsedDates;
    final candidates = _candidateDates();
    final showRepeat =
        (widget.activity == null && widget.occurrence == null) ||
        (widget.occurrence != null &&
            widget.editScope == PlannerRecurringEditScope.future);
    final weeklyAnchor = candidates.length == 1 ? candidates.single : null;
    final weeklyLabel = weeklyAnchor == null
        ? l10n.plannerRepeatWeekly
        : l10n.plannerRepeatWeeklyOn(
            l10n.plannerWeekdayName('d${weeklyAnchor.weekday}'),
          );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final date in candidates.isEmpty ? [widget.date] : candidates)
            Text(
              browsed == null || widget.quickDraft != null
                  ? DateFormat.yMd(l10n.localeName).format(date)
                  : plannerFullDateLabel(context, date),
            ),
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
                  if (prayer != PrayerTime.sunrise &&
                      (browsed == null || browsed.prayers.contains(prayer)))
                    DropdownMenuItem(
                      value: prayer,
                      child: Text(prayerName(l10n, prayer)),
                    ),
              ],
              onChanged: editable
                  ? (value) => setState(() => _prayer = value)
                  : null,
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
              onChanged: browsed == null
                  ? null
                  : (value) => setState(() => _offset = _signedMinutes(value)),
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
              onChanged: browsed == null
                  ? null
                  : (value) => setState(() => _start = _minuteOfDay(value)),
            ),
          if (_outsideDay && candidates.isEmpty)
            Semantics(
              liveRegion: true,
              child: Text(l10n.plannerStartOutsideDay),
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
          if (showRepeat) ...[
            const SizedBox(height: VaslSpace.s16),
            Text(
              l10n.plannerRepeat,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: VaslSpace.s8),
            Wrap(
              spacing: VaslSpace.s8,
              runSpacing: VaslSpace.s8,
              children: [
                if (widget.occurrence == null)
                  ChoiceChip(
                    key: const Key('activity-repeat-once'),
                    label: Text(l10n.plannerRepeatOnce),
                    selected: _repeatKind == null,
                    onSelected: editable
                        ? (_) => setState(() => _repeatKind = null)
                        : null,
                  ),
                ChoiceChip(
                  key: const Key('activity-repeat-daily'),
                  label: Text(l10n.plannerRepeatDaily),
                  selected: _repeatKind == PlannerRepeatKind.daily,
                  onSelected: editable
                      ? (_) => setState(
                          () => _repeatKind = PlannerRepeatKind.daily,
                        )
                      : null,
                ),
                ChoiceChip(
                  key: const Key('activity-repeat-weekdays'),
                  label: Text(l10n.plannerRepeatWeekdays),
                  selected: _repeatKind == PlannerRepeatKind.weekdays,
                  onSelected: editable
                      ? (_) => setState(
                          () => _repeatKind = PlannerRepeatKind.weekdays,
                        )
                      : null,
                ),
                ChoiceChip(
                  key: const Key('activity-repeat-weekly'),
                  label: Text(weeklyLabel),
                  selected: _repeatKind == PlannerRepeatKind.weekly,
                  onSelected: editable
                      ? (_) => setState(
                          () => _repeatKind = PlannerRepeatKind.weekly,
                        )
                      : null,
                ),
              ],
            ),
          ],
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
