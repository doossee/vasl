import '../../../data/repositories/planner_recurrence_repository.dart';
import '../../../domain/models/planner_recurrence.dart';

/// Recovers the repeat pattern in effect from [date][PlannerOccurrenceKey.date]
/// so a "this and future" edit can preserve it when the user changes only
/// other fields.
Future<PlannerRepeat> inferPlannerRepeat(
  PlannerRecurrenceRepository repository,
  int seriesId,
  DateTime date,
) async {
  final until = date.add(const Duration(days: 366));
  final occurrences = await repository.occurrences(date, until);
  final dates = occurrences
      .where((occurrence) => occurrence.key.seriesId == seriesId)
      .map((occurrence) => occurrence.key.date)
      .toSet()
      .toList();
  if (dates.isEmpty) return PlannerRepeat.daily;
  dates.sort();

  final windowEnd = date.add(const Duration(days: 34));
  final near = dates.where((day) => !day.isAfter(windowEnd)).toSet();
  final week = [
    for (var offset = 0; offset < 7; offset++) date.add(Duration(days: offset)),
  ];
  if (week.every(near.contains)) return PlannerRepeat.daily;
  final weekdays = week.where((day) => day.weekday <= DateTime.friday).toSet();
  if (weekdays.isNotEmpty &&
      weekdays.every(near.contains) &&
      !near.any((day) => day.weekday >= DateTime.saturday)) {
    return PlannerRepeat.weekdays;
  }
  if (dates.every(
    (day) =>
        day.weekday == date.weekday &&
        day.difference(date).inDays % DateTime.daysPerWeek == 0,
  )) {
    return PlannerRepeat.weekly;
  }
  if (dates.every((day) => day.day == date.day)) {
    return PlannerRepeat.monthly;
  }
  final selected = near.map((day) => day.weekday).toSet();
  if (selected.isNotEmpty) return PlannerRepeat.custom(selected);
  return PlannerRepeat.daily;
}
