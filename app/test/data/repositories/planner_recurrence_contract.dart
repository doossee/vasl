import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';

DateTime december(int day) => DateTime.utc(2026, 12, day);

PlannerActivityDraft reading(DateTime date, {int minute = 540}) => (
  title: 'Reading',
  categoryKey: 'learning',
  duration: const Duration(minutes: 20),
  start: PlannerFixedStart(date: date, minuteOfDay: minute),
);

PlannerSeriesDraft schedule(
  DateTime date,
  PlannerRepeat repeat, {
  int minute = 540,
}) => (activity: reading(date, minute: minute), repeat: repeat);

void plannerRecurrenceContract(
  Future<PlannerRecurrenceRepository> Function() open,
  Future<PlannerRecurrenceRepository> Function(PlannerRecurrenceRepository)
  reopen,
) {
  late PlannerRecurrenceRepository repository;
  setUp(() async => repository = await open());

  test(
    'daily, weekday, weekly and custom schedules expand the first week',
    () async {
      final daily = await repository.create(
        schedule(december(7), PlannerRepeat.daily),
      );
      final weekdays = await repository.create(
        schedule(december(7), PlannerRepeat.weekdays),
      );
      final weekly = await repository.create(
        schedule(december(7), PlannerRepeat.weekly),
      );
      final custom = await repository.create(
        schedule(december(7), PlannerRepeat.custom({2, 4})),
      );
      final results = await repository.occurrences(december(7), december(14));
      Iterable<int> days(int id) => results
          .where((item) => item.key.seriesId == id)
          .map((item) => item.key.date.day);

      expect(days(daily), [7, 8, 9, 10, 11, 12, 13]);
      expect(days(weekdays), [7, 8, 9, 10, 11]);
      expect(days(weekly), [7]);
      expect(days(custom), [8, 10]);
    },
  );

  test('short months skip the 31st and the original date resumes', () async {
    final draft = schedule(DateTime.utc(2027, 1, 31), PlannerRepeat.monthly);
    await repository.create(draft);
    final occurrences = await repository.occurrences(
      DateTime.utc(2027, 1),
      DateTime.utc(2027, 6),
    );
    final preview = await repository.preview(
      draft,
      DateTime.utc(2027, 2),
      DateTime.utc(2027, 2),
    );

    expect(occurrences.map((item) => item.key.date), [
      DateTime.utc(2027, 1, 31),
      DateTime.utc(2027, 3, 31),
      DateTime.utc(2027, 5, 31),
    ]);
    expect(preview.next.date, DateTime.utc(2027, 3, 31));
    expect(preview.countInMonth, 0);
  });

  test('a monthly February 29 occurrence is present in a leap year', () async {
    final draft = schedule(DateTime.utc(2027, 1, 29), PlannerRepeat.monthly);
    final ordinary = await repository.preview(
      draft,
      DateTime.utc(2027, 2),
      DateTime.utc(2027, 2),
    );
    final leap = await repository.preview(
      draft,
      DateTime.utc(2028, 2),
      DateTime.utc(2028, 2),
    );
    expect(ordinary.next.date, DateTime.utc(2027, 3, 29));
    expect(leap.next.date, DateTime.utc(2028, 2, 29));
    expect(leap.countInMonth, 1);
  });

  test('weekly preview returns its next date, month count and duration without saving', () async {
    final preview = await repository.preview(
      schedule(december(7), PlannerRepeat.weekly),
      december(8),
      december(1),
    );

    final next = preview.next as PlannerFixedStart;
    expect(next.date, december(14));
    expect(next.minuteOfDay, 540);
    expect(preview.countInMonth, 4);
    expect(preview.duration, const Duration(minutes: 20));
    expect(
      await repository.occurrences(december(1), DateTime.utc(2027)),
      isEmpty,
    );
  });

  test(
    'future series edit preserves earlier times and IDs after reopening',
    () async {
      final id = await repository.create(
        schedule(december(7), PlannerRepeat.daily),
      );
      await repository.editFrom(
        id,
        schedule(december(9), PlannerRepeat.daily, minute: 600),
      );
      repository = await reopen(repository);
      final updated = await repository.occurrences(december(7), december(11));

      expect(updated.map((item) => item.key), [
        for (var day = 7; day <= 10; day++) (seriesId: id, date: december(day)),
      ]);
      expect(
        updated.map(
          (item) => (item.draft.start as PlannerFixedStart).minuteOfDay,
        ),
        [540, 540, 600, 600],
      );
    },
  );

  test(
    'single occurrence edit survives reopening and leaves its neighbors intact',
    () async {
      final id = await repository.create(
        schedule(december(7), PlannerRepeat.daily),
      );
      await repository.editOccurrence((
        seriesId: id,
        date: december(9),
      ), reading(december(9), minute: 600));
      repository = await reopen(repository);
      final updated = await repository.occurrences(december(8), december(11));
      expect(
        updated.map(
          (item) => (item.draft.start as PlannerFixedStart).minuteOfDay,
        ),
        [540, 600, 540],
      );
    },
  );

  test(
    'editing a date outside the schedule fails without changing the series',
    () async {
      final id = await repository.create(
        schedule(december(7), PlannerRepeat.weekly),
      );
      await expectLater(
        repository.editOccurrence((
          seriesId: id,
          date: december(8),
        ), reading(december(8), minute: 600)),
        throwsStateError,
      );
      final items = await repository.occurrences(december(7), december(14));
      expect(items.single.key.date, december(7));
      expect((items.single.draft.start as PlannerFixedStart).minuteOfDay, 540);
    },
  );

  test('repeatFor returns the rule of the effective segment', () async {
    final id = await repository.create(
      schedule(december(7), PlannerRepeat.weekly),
    );
    await repository.editFrom(id, schedule(december(14), PlannerRepeat.daily));

    expect(
      (await repository.repeatFor((seriesId: id, date: december(7))))?.kind,
      PlannerRepeatKind.weekly,
    );
    expect(
      (await repository.repeatFor((seriesId: id, date: december(14))))?.kind,
      PlannerRepeatKind.daily,
    );
    expect(
      await repository.repeatFor((seriesId: 999, date: december(7))),
      isNull,
    );
  });
}
