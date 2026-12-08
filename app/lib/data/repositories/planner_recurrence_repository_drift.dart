import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/planner_activity.dart';
import '../../domain/models/planner_recurrence.dart';
import '../../domain/models/planner_schedule.dart';
import '../../domain/models/prayer_timetable.dart';
import '../database/app_database.dart';
import 'planner_recurrence_repository_local.dart';

class DriftPlannerScheduleStore implements PlannerScheduleStore {
  DriftPlannerScheduleStore(this._database);

  final AppDatabase _database;

  @override
  Future<int> insert(PlannerSchedule schedule) => _database
      .into(_database.plannerSeries)
      .insert(PlannerSeriesCompanion.insert(scheduleJson: _encode(schedule)));

  @override
  Future<Map<int, PlannerSchedule>> read() async => {
    for (final row in await _database.select(_database.plannerSeries).get())
      row.id: _decode(row.scheduleJson),
  };

  @override
  Future<void> change(int id, PlannerSchedule Function(PlannerSchedule) edit) =>
      _database.transaction(() async {
        final row = await (_database.select(
          _database.plannerSeries,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (row == null) throw StateError('Planner series $id does not exist');
        final next = _encode(edit(_decode(row.scheduleJson)));
        await (_database.update(_database.plannerSeries)
              ..where((row) => row.id.equals(id)))
            .write(PlannerSeriesCompanion(scheduleJson: Value(next)));
      });
}

String _encode(PlannerSchedule schedule) => jsonEncode({
  'segments': [
    for (final segment in schedule.segments)
      {
        'activity': _writeDraft(segment.activity),
        'repeat': segment.repeat.kind.name,
        if (segment.repeat.kind == PlannerRepeatKind.custom)
          'weekdays': segment.repeat.weekdaysSelected.toList()..sort(),
      },
  ],
  'overrides': schedule.overrides.values.map(_writeDraft).toList(),
  'completedDates': [
    for (final date in schedule.completedDates) date.millisecondsSinceEpoch,
  ]..sort(),
});

Map<String, Object?> _writeDraft(PlannerActivityDraft draft) => {
  'title': draft.title,
  'category': draft.categoryKey,
  'durationUs': draft.duration.inMicroseconds,
  'dateMs': draft.start.date.millisecondsSinceEpoch,
  ...switch (draft.start) {
    PlannerFixedStart(:final minuteOfDay) => {'minute': minuteOfDay},
    PlannerPrayerStart(:final prayer, :final offset) => {
      'prayer': prayer.name,
      'offsetUs': offset.inMicroseconds,
    },
  },
};

PlannerSchedule _decode(String payload) {
  final data = jsonDecode(payload) as Map<String, dynamic>;
  final overrides = (data['overrides'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map(_readDraft);
  return PlannerSchedule(
    segments: (data['segments'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(
          (segment) => (
            activity: _readDraft(segment['activity'] as Map<String, dynamic>),
            repeat: switch (PlannerRepeatKind.values.byName(
              segment['repeat'] as String,
            )) {
              PlannerRepeatKind.daily => PlannerRepeat.daily,
              PlannerRepeatKind.weekdays => PlannerRepeat.weekdays,
              PlannerRepeatKind.weekly => PlannerRepeat.weekly,
              PlannerRepeatKind.monthly => PlannerRepeat.monthly,
              PlannerRepeatKind.custom => PlannerRepeat.custom(
                (segment['weekdays'] as List<dynamic>).cast<int>().toSet(),
              ),
            },
          ),
        ),
    overrides: {for (final draft in overrides) draft.start.date: draft},
    completedDates: {
      for (final date in (data['completedDates'] as List<dynamic>? ?? const []))
        DateTime.fromMillisecondsSinceEpoch(date as int, isUtc: true),
    },
  );
}

PlannerActivityDraft _readDraft(Map<String, dynamic> data) {
  final date = DateTime.fromMillisecondsSinceEpoch(
    data['dateMs'] as int,
    isUtc: true,
  );
  return (
    title: data['title'] as String,
    categoryKey: data['category'] as String,
    duration: Duration(microseconds: data['durationUs'] as int),
    start: switch (data['minute']) {
      final int minute => PlannerFixedStart(date: date, minuteOfDay: minute),
      _ => PlannerPrayerStart(
        date: date,
        prayer: PrayerTime.values.byName(data['prayer'] as String),
        offset: Duration(microseconds: data['offsetUs'] as int),
      ),
    },
  );
}
