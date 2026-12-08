import 'package:drift/drift.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'planner_repository.dart';

class DriftPlannerRepository implements PlannerRepository {
  DriftPlannerRepository(this._database);

  final AppDatabase _database;

  @override
  Future<PlannerActivity> create(PlannerActivityDraft draft) async {
    validatePlannerDraft(draft);
    final row = await _database
        .into(_database.plannerActivities)
        .insertReturning(_writeDraft(draft));
    return _readPlannerActivity(row);
  }

  @override
  Future<PlannerActivity?> find(int id) async {
    final row = await (_database.select(
      _database.plannerActivities,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : _readPlannerActivity(row);
  }

  @override
  Future<PlannerActivity> update(int id, PlannerActivityDraft draft) async {
    validatePlannerDraft(draft);
    return _write(id, _writeDraft(draft));
  }

  @override
  Future<PlannerActivity> setCompletedStart(int id, DateTime? start) =>
      _database.transaction(() async {
        final current = await find(id);
        if (current == null) {
          throw StateError('Planner activity $id does not exist');
        }
        final completion = start == null
            ? null
            : current.completedStart ?? start;
        return _write(
          id,
          PlannerActivitiesCompanion(
            completedStartUs: Value(completion?.microsecondsSinceEpoch),
          ),
        );
      });

  @override
  Future<void> remove(int id) async {
    await (_database.delete(
      _database.plannerActivities,
    )..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<List<PlannerActivity>> startingOnDates(
    DateTime fromInclusive,
    DateTime untilExclusive, {
    ({DateTime start, DateTime end})? completedWithin,
  }) async {
    final query = _database.select(_database.plannerActivities)
      ..where((row) {
        final dates =
            row.localDateMs.isBiggerOrEqualValue(
              fromInclusive.millisecondsSinceEpoch,
            ) &
            row.localDateMs.isSmallerThanValue(
              untilExclusive.millisecondsSinceEpoch,
            );
        if (completedWithin == null) return dates;
        return dates |
            (row.completedStartUs.isBiggerOrEqualValue(
                  completedWithin.start.microsecondsSinceEpoch,
                ) &
                row.completedStartUs.isSmallerThanValue(
                  completedWithin.end.microsecondsSinceEpoch,
                ));
      })
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return (await query.get())
        .map(_readPlannerActivity)
        .toList(growable: false);
  }

  Future<PlannerActivity> _write(
    int id,
    PlannerActivitiesCompanion values,
  ) async {
    final rows = await (_database.update(
      _database.plannerActivities,
    )..where((row) => row.id.equals(id))).writeReturning(values);
    if (rows.isEmpty) throw StateError('Planner activity $id does not exist');
    return _readPlannerActivity(rows.single);
  }
}

PlannerActivitiesCompanion _writeDraft(PlannerActivityDraft draft) {
  final start = draft.start;
  return PlannerActivitiesCompanion.insert(
    title: draft.title,
    categoryKey: draft.categoryKey,
    durationUs: draft.duration.inMicroseconds,
    localDateMs: start.date.millisecondsSinceEpoch,
    startMinute: Value(start is PlannerFixedStart ? start.minuteOfDay : null),
    prayer: Value(start is PlannerPrayerStart ? start.prayer.name : null),
    offsetUs: Value(
      start is PlannerPrayerStart ? start.offset.inMicroseconds : null,
    ),
  );
}

PlannerActivity _readPlannerActivity(PlannerActivityRecord row) {
  final date = DateTime.fromMillisecondsSinceEpoch(
    row.localDateMs,
    isUtc: true,
  );
  final completed = row.completedStartUs;
  final minuteOfDay = row.startMinute;
  return (
    id: row.id,
    draft: (
      title: row.title,
      categoryKey: row.categoryKey,
      duration: Duration(microseconds: row.durationUs),
      start: minuteOfDay != null
          ? PlannerFixedStart(date: date, minuteOfDay: minuteOfDay)
          : PlannerPrayerStart(
              date: date,
              prayer: PrayerTime.values.byName(row.prayer!),
              offset: Duration(microseconds: row.offsetUs!),
            ),
    ),
    completedStart: completed == null
        ? null
        : DateTime.fromMicrosecondsSinceEpoch(completed, isUtc: true),
  );
}
