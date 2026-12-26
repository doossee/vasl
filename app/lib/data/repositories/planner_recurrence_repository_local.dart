import '../../domain/models/planner_activity.dart';
import '../../domain/models/planner_recurrence.dart';
import '../../domain/models/planner_schedule.dart';
import 'planner_recurrence_repository.dart';

abstract interface class PlannerScheduleStore {
  Future<int> insert(PlannerSchedule schedule);
  Future<Map<int, PlannerSchedule>> read();
  Future<void> change(int id, PlannerSchedule Function(PlannerSchedule) edit);
}

class LocalPlannerRecurrenceRepository implements PlannerRecurrenceRepository {
  LocalPlannerRecurrenceRepository(this.store);

  final PlannerScheduleStore store;

  @override
  Future<PlannerRecurrencePreview> preview(
    PlannerSeriesDraft draft,
    DateTime from,
    DateTime month,
  ) async => previewSchedule(draft, from, month);

  @override
  Future<int> create(PlannerSeriesDraft draft) async {
    validatePlannerDraft(draft.activity);
    return store.insert(PlannerSchedule(segments: [draft]));
  }

  @override
  Future<List<PlannerOccurrence>> occurrences(
    DateTime fromInclusive,
    DateTime untilExclusive,
  ) async {
    requireRecurrenceDate(fromInclusive);
    requireRecurrenceDate(untilExclusive);
    if (untilExclusive.isBefore(fromInclusive)) {
      throw ArgumentError.value(
        untilExclusive,
        'untilExclusive',
        'Range ends before it starts',
      );
    }
    final schedules = await store.read();
    final result =
        [
          for (final entry in schedules.entries)
            ...entry.value.occurrences(
              entry.key,
              fromInclusive,
              untilExclusive,
            ),
        ]..sort((first, second) {
          final byDate = first.key.date.compareTo(second.key.date);
          return byDate != 0
              ? byDate
              : first.key.seriesId.compareTo(second.key.seriesId);
        });
    return List.unmodifiable(result);
  }

  @override
  Future<void> editOccurrence(
    PlannerOccurrenceKey key,
    PlannerActivityDraft draft,
  ) async {
    validatePlannerDraft(draft);
    if (key.date != draft.start.date) {
      throw ArgumentError.value(
        draft.start.date,
        'date',
        'Keep the nominal occurrence date',
      );
    }
    await store.change(
      key.seriesId,
      (series) => series.editOccurrence(key.date, draft),
    );
  }

  @override
  Future<void> editFrom(int id, PlannerSeriesDraft draft) async {
    validatePlannerDraft(draft.activity);
    await store.change(id, (series) => series.editFrom(draft));
  }

  @override
  Future<PlannerRepeat?> repeatFor(PlannerOccurrenceKey key) async {
    requireRecurrenceDate(key.date);
    final schedule = (await store.read())[key.seriesId];
    if (schedule == null) return null;
    final segment = schedule.segments
        .where((segment) => !segment.activity.start.date.isAfter(key.date))
        .lastOrNull;
    if (segment == null || !repeatsOn(segment, key.date)) return null;
    return segment.repeat;
  }
}
