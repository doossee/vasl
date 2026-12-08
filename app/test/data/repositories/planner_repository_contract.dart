import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/planner_repository.dart';
import 'package:vasl/domain/models/planner_activity.dart';

void plannerRepositoryContract(PlannerRepository Function() repository) {
  final date = DateTime.utc(2026, 12, 8);
  final tomorrow = DateTime.utc(2026, 12, 9);
  final start = PlannerFixedStart(date: date, minuteOfDay: 9 * 60);
  final draft = (
    title: 'Reading',
    categoryKey: 'learning',
    duration: const Duration(minutes: 20),
    start: start,
  );

  test('edit, complete, reopen and cancel Reading', () async {
    final planner = repository();
    final reading = await planner.create(draft);
    final edited = await planner.update(reading.id, (
      title: draft.title,
      categoryKey: draft.categoryKey,
      duration: const Duration(minutes: 30),
      start: draft.start,
    ));
    final completedAt = DateTime.utc(2026, 12, 8, 4);
    await planner.setCompletedStart(reading.id, completedAt);
    await planner.setCompletedStart(reading.id, DateTime.utc(2026, 12, 8, 5));

    final stored = (await planner.startingOnDates(date, tomorrow)).single;
    expect(stored.id, edited.id);
    expect(stored.draft.title, 'Reading');
    expect(stored.draft.duration, const Duration(minutes: 30));
    expect(stored.draft.categoryKey, 'learning');
    expect(stored.completedStart, completedAt);

    final reopened = await planner.setCompletedStart(reading.id, null);
    expect(reopened.completedStart, isNull);
    await planner.remove(reading.id);
    expect(await planner.find(reading.id), isNull);
    expect(await planner.startingOnDates(date, tomorrow), isEmpty);
  });

  test('civil dates and completed instants use half-open bounds', () async {
    final planner = repository();
    final reading = await planner.create(draft);
    final next = await planner.create((
      title: 'Walk',
      categoryKey: 'health',
      duration: draft.duration,
      start: PlannerFixedStart(date: tomorrow, minuteOfDay: 7 * 60),
    ));
    final instant = DateTime.utc(2026, 12, 9, 2);
    await planner.setCompletedStart(next.id, instant);
    final until = instant.add(const Duration(hours: 1));

    expect(
      (await planner.startingOnDates(date, tomorrow)).map((row) => row.id),
      [reading.id],
    );
    expect(
      (await planner.startingOnDates(
        date,
        tomorrow,
        completedWithin: (start: instant, end: until),
      )).map((row) => row.id),
      unorderedEquals([reading.id, next.id]),
    );
    expect(
      (await planner.startingOnDates(
        date,
        tomorrow,
        completedWithin: (
          start: instant.subtract(const Duration(hours: 1)),
          end: instant,
        ),
      )).map((row) => row.id),
      [reading.id],
    );
  });

  test('zero duration is rejected before modifying saved activities', () async {
    final planner = repository();
    await expectLater(
      planner.create((
        title: draft.title,
        categoryKey: draft.categoryKey,
        duration: Duration.zero,
        start: draft.start,
      )),
      throwsArgumentError,
    );
    expect(await planner.startingOnDates(date, tomorrow), isEmpty);
  });
}
