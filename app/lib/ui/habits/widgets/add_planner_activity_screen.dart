import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/planner_activity.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/add_planner_activity_view_model.dart';
import 'habit_life_area.dart';

class AddPlannerActivityScreen extends ConsumerWidget {
  const AddPlannerActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final date = ref.watch(activityEntryDateProvider);
    final saving = ref.watch(addPlannerActivityViewModelProvider).isLoading;
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.activityAdd, maxLines: 2),
          toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
          automaticallyImplyLeading: !saving,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            children: date.when(
              data: (date) => [_ActivityForm(date: date)],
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
  const _ActivityForm({required this.date});

  final DateTime date;

  @override
  ConsumerState<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends ConsumerState<_ActivityForm> {
  final _form = GlobalKey<FormState>();
  String _title = '';
  int? _start;
  Duration? _duration;
  HabitLifeArea? _area;

  Future<void> _save() async {
    final form = _form.currentState!;
    if (!form.validate()) return;
    form.save();
    FocusScope.of(context).unfocus();
    final saved = await ref
        .read(addPlannerActivityViewModelProvider.notifier)
        .save((
          title: _title,
          categoryKey: _area!.name,
          duration: _duration!,
          start: PlannerFixedStart(date: widget.date, minuteOfDay: _start!),
        ));
    if (mounted && saved) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(addPlannerActivityViewModelProvider);
    final editable = !state.isLoading;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(DateFormat.yMd(l10n.localeName).format(widget.date)),
          const SizedBox(height: VaslSpace.s16),
          TextFormField(
            key: const Key('activity-name'),
            decoration: InputDecoration(labelText: l10n.activityName),
            enabled: editable,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? l10n.activityNameError : null,
            onSaved: (value) => _title = value!.trim(),
          ),
          const SizedBox(height: VaslSpace.s16),
          TextFormField(
            key: const Key('activity-time'),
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
            decoration: InputDecoration(labelText: l10n.activityDuration),
            enabled: editable,
            keyboardType: TextInputType.number,
            validator: (value) => _positiveDuration(value) == null
                ? l10n.activityDurationError
                : null,
            onSaved: (value) => _duration = _positiveDuration(value),
          ),
          const SizedBox(height: VaslSpace.s16),
          DropdownButtonFormField<HabitLifeArea>(
            key: const Key('activity-area'),
            decoration: InputDecoration(labelText: l10n.activityArea),
            isExpanded: true,
            itemHeight: null,
            items: [
              for (final area in HabitLifeArea.values)
                DropdownMenuItem(value: area, child: Text(area.label(l10n))),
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
