import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository_local.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/services/planner_recurrence_day.dart';
import 'package:vasl/data/services/planner_recurrence_day_local.dart';
import 'package:vasl/data/services/planner_timeline_local.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/planner_recurrence.dart';
import 'package:vasl/domain/models/planner_schedule.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_habit_analytics.dart';
import '../../../../testing/fakes/fake_planner_repository.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

class _MemoryStore implements PlannerScheduleStore {
  final _schedules = <int, PlannerSchedule>{};
  int _nextId = 1;

  @override
  Future<int> insert(PlannerSchedule schedule) async {
    final id = _nextId++;
    _schedules[id] = schedule;
    return id;
  }

  @override
  Future<Map<int, PlannerSchedule>> read() async =>
      Map.unmodifiable(_schedules);

  @override
  Future<void> change(
    int id,
    PlannerSchedule Function(PlannerSchedule) edit,
  ) async {
    final schedule = _schedules[id];
    if (schedule == null) throw StateError('Planner series $id does not exist');
    _schedules[id] = edit(schedule);
  }
}

class _FailOnceRecurrenceRepository implements PlannerRecurrenceRepository {
  _FailOnceRecurrenceRepository(this._delegate);

  final PlannerRecurrenceRepository _delegate;
  bool failed = false;
  bool failRepeat = false;
  bool failPreview = false;

  @override
  Future<int> create(PlannerSeriesDraft draft) async {
    if (!failed) {
      failed = true;
      throw StateError('Temporary recurrence failure');
    }
    return _delegate.create(draft);
  }

  @override
  Future<PlannerRepeat?> repeatFor(PlannerOccurrenceKey key) async {
    if (failRepeat) throw StateError('Temporary repeat failure');
    return _delegate.repeatFor(key);
  }

  @override
  Future<PlannerRecurrencePreview> preview(
    PlannerSeriesDraft draft,
    DateTime from,
    DateTime month,
  ) async {
    if (failPreview) throw StateError('Temporary preview failure');
    return _delegate.preview(draft, from, month);
  }

  @override
  Future<List<PlannerOccurrence>> occurrences(
    DateTime fromInclusive,
    DateTime untilExclusive,
  ) => _delegate.occurrences(fromInclusive, untilExclusive);

  @override
  Future<void> editOccurrence(
    PlannerOccurrenceKey key,
    PlannerActivityDraft draft,
  ) => _delegate.editOccurrence(key, draft);

  @override
  Future<void> editFrom(int id, PlannerSeriesDraft draft) =>
      _delegate.editFrom(id, draft);
}

class _FailsOnceDay implements PlannerRecurrenceDay {
  _FailsOnceDay(this._delegate);

  final PlannerRecurrenceDay _delegate;
  bool failed = false;

  @override
  Future<PlannerRecurringDay?> load(DateTime openingCivilDate) async {
    if (!failed) {
      failed = true;
      throw StateError('Temporary recurrence day failure');
    }
    return _delegate.load(openingCivilDate);
  }
}

class _Fixture {
  _Fixture(DateTime now) : clock = FakeClock(now);

  final FakeClock clock;
  final location = FakePrayerLocationRepository(cities: [tashkent]);
  final activities = FakePlannerRepository();
  final store = _MemoryStore();
  PlannerRecurrenceRepository? overrideRepository;
  PlannerRecurrenceDay? overrideDay;

  late final PlannerRecurrenceRepository repository =
      overrideRepository ?? LocalPlannerRecurrenceRepository(store);

  late final prayers = FakePrayerRepository((date, _) {
    final civil = date ?? clock().add(const Duration(hours: 5));
    final day = civil.day;
    DateTime instant(int hour, int minute) =>
        DateTime.utc(civil.year, civil.month, day, hour - 5, minute);
    return PrayerTimetable(
      city: tashkent,
      date: DateTime.utc(civil.year, civil.month, civil.day),
      entries: {
        PrayerTime.maghrib: instant(17, day == 9 ? 1 : 0),
        PrayerTime.isha: instant(18, 20),
        PrayerTime.fajr: instant(6, 10),
        PrayerTime.sunrise: instant(7, 30),
        PrayerTime.dhuhr: instant(12, 20),
        PrayerTime.asr: instant(15, 10),
      },
    );
  });

  late final timeline = LocalPlannerTimeline(
    activities,
    prayers,
    clock: clock.call,
  );
  late final recurrenceDay = LocalPlannerRecurrenceDay(store, timeline);

  Future<void> open(
    WidgetTester tester, {
    String locale = 'en',
    String theme = 'light',
  }) async {
    await location.selectCity(tashkent.id);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock.call),
          prayerLocationRepositoryProvider.overrideWithValue(location),
          prayerRepositoryProvider.overrideWithValue(prayers),
          plannerRepositoryProvider.overrideWithValue(activities),
          plannerRecurrenceRepositoryProvider.overrideWithValue(repository),
          plannerRecurrenceDayProvider.overrideWithValue(
            overrideDay ?? recurrenceDay,
          ),
          plannerTimelineProvider.overrideWithValue(timeline),
          habitAnalyticsProvider.overrideWithValue(
            FakeHabitAnalytics(snapshots: {}),
          ),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(
              StoredSettings(localeTag: locale, themeMode: theme),
            ),
          ),
          zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
        ],
        child: const VaslApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-habits')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-planner-timeline')));
    await tester.pumpAndSettle();
  }
}

Future<void> _press(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String key, String value) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _addActivity(
  WidgetTester tester, {
  String? repeatKey,
  String name = 'Reading',
  String time = '09:00',
  String duration = '20',
}) async {
  await _press(tester, find.byKey(const Key('planner-add-activity')));
  await _fill(tester, 'activity-name', name);
  await _fill(tester, 'activity-time', time);
  await _fill(tester, 'activity-duration', duration);
  await _press(tester, find.byKey(const Key('activity-area')));
  await _press(tester, find.text('Educational').last);
  if (repeatKey != null) {
    await _press(tester, find.byKey(Key(repeatKey)));
  }
  await _press(tester, find.byKey(const Key('activity-save')));
}

PlannerSeriesDraft _dailyReading() => (
  activity: (
    title: 'Reading',
    categoryKey: 'learning',
    duration: const Duration(minutes: 20),
    start: PlannerFixedStart(
      date: DateTime.utc(2026, 12, 7),
      minuteOfDay: 9 * 60,
    ),
  ),
  repeat: PlannerRepeat.daily,
);

void main() {
  for (final (repeatKey, label, expectedDays) in const [
    ('activity-repeat-daily', 'Daily', [7, 8, 9, 10, 11, 12, 13]),
    ('activity-repeat-weekdays', 'Weekdays (Mon–Fri)', [7, 8, 9, 10, 11]),
    ('activity-repeat-weekly', 'Weekly on Monday', [7]),
  ]) {
    testWidgets('creates a $label recurring habit from the repeat control', (
      tester,
    ) async {
      final fixture = _Fixture(DateTime.utc(2026, 12, 7, 13));
      await fixture.open(tester);

      await _addActivity(tester, repeatKey: repeatKey);

      expect(find.text(label), findsNothing);
      final occurrences = await fixture.repository.occurrences(
        DateTime.utc(2026, 12, 7),
        DateTime.utc(2026, 12, 14),
      );
      expect(occurrences.map((item) => item.key.date.day), expectedDays);
      expect(
        await fixture.activities.startingOnDates(
          DateTime.utc(2026, 12, 7),
          DateTime.utc(2026, 12, 14),
        ),
        isEmpty,
      );
    });
  }

  testWidgets('shows a recurring occurrence and edits only that occurrence', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    await fixture.repository.create(_dailyReading());
    await fixture.open(tester);

    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('20 min'), findsOneWidget);
    await _press(tester, find.text('Reading'));
    expect(find.text('Edit recurring activity'), findsOneWidget);
    expect(
      find.text(
        'Choose what to change. Earlier occurrences stay as they were.',
      ),
      findsOneWidget,
    );
    await _press(tester, find.byKey(const Key('planner-edit-occurrence-only')));
    expect(find.byKey(const Key('activity-repeat-daily')), findsNothing);

    await _fill(tester, 'activity-duration', '30');
    await _press(tester, find.byKey(const Key('activity-save')));

    final occurrences = await fixture.repository.occurrences(
      DateTime.utc(2026, 12, 7),
      DateTime.utc(2026, 12, 11),
    );
    expect(occurrences.map((item) => item.key.date.day), [7, 8, 9, 10]);
    expect(occurrences.map((item) => item.draft.duration.inMinutes), [
      20,
      30,
      20,
      20,
    ]);
    expect(
      occurrences.map(
        (item) => (item.draft.start as PlannerFixedStart).minuteOfDay,
      ),
      [540, 540, 540, 540],
    );
  });

  testWidgets('edits this and future occurrences while preserving history', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    await fixture.repository.create(_dailyReading());
    await fixture.open(tester);

    await _press(tester, find.text('Reading'));
    await _press(
      tester,
      find.byKey(const Key('planner-edit-occurrence-future')),
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('activity-repeat-daily')))
          .selected,
      isTrue,
    );
    await _fill(tester, 'activity-time', '10:00');
    await _fill(tester, 'activity-duration', '45');
    await _press(tester, find.byKey(const Key('activity-save')));

    final occurrences = await fixture.repository.occurrences(
      DateTime.utc(2026, 12, 7),
      DateTime.utc(2026, 12, 11),
    );
    expect(occurrences.map((item) => item.key.date.day), [7, 8, 9, 10]);
    expect(occurrences.map((item) => item.draft.duration.inMinutes), [
      20,
      45,
      45,
      45,
    ]);
    expect(
      occurrences.map(
        (item) => (item.draft.start as PlannerFixedStart).minuteOfDay,
      ),
      [540, 600, 600, 600],
    );
  });

  testWidgets('future edit uses the repeat rule of the effective segment', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 7, 10));
    final local = LocalPlannerRecurrenceRepository(fixture.store);
    final base = _dailyReading();
    final id = await local.create((
      activity: base.activity,
      repeat: PlannerRepeat.weekly,
    ));
    await local.editFrom(id, (
      activity: (
        title: base.activity.title,
        categoryKey: base.activity.categoryKey,
        duration: base.activity.duration,
        start: PlannerFixedStart(
          date: DateTime.utc(2026, 12, 14),
          minuteOfDay: 9 * 60,
        ),
      ),
      repeat: PlannerRepeat.daily,
    ));
    await fixture.open(tester);

    await _press(tester, find.text('Reading'));
    await _press(
      tester,
      find.byKey(const Key('planner-edit-occurrence-future')),
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('activity-repeat-daily')))
          .selected,
      isFalse,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('activity-repeat-weekly')))
          .selected,
      isTrue,
    );
    await _fill(tester, 'activity-name', 'Evening reading');
    await _press(tester, find.byKey(const Key('activity-save')));

    final occurrences = await local.occurrences(
      DateTime.utc(2026, 12, 7),
      DateTime.utc(2026, 12, 15),
    );
    expect(occurrences.map((item) => item.key.date.day), [7, 14]);
    expect(
      occurrences.every((item) => item.draft.title == 'Evening reading'),
      isTrue,
    );
  });

  testWidgets('future edit preserves a custom weekday repeat rule', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    final local = LocalPlannerRecurrenceRepository(fixture.store);
    await local.create((
      activity: (
        title: 'Reading',
        categoryKey: 'learning',
        duration: const Duration(minutes: 20),
        start: PlannerFixedStart(
          date: DateTime.utc(2026, 12, 8),
          minuteOfDay: 9 * 60,
        ),
      ),
      repeat: PlannerRepeat.custom({DateTime.tuesday, DateTime.thursday}),
    ));
    await fixture.open(tester);

    await _press(tester, find.text('Reading'));
    await _press(
      tester,
      find.byKey(const Key('planner-edit-occurrence-future')),
    );
    await _fill(tester, 'activity-name', 'Study');
    await _press(tester, find.byKey(const Key('activity-save')));

    final occurrences = await local.occurrences(
      DateTime.utc(2026, 12, 8),
      DateTime.utc(2026, 12, 16),
    );
    expect(occurrences.map((item) => item.key.date.day), [8, 10, 15]);
    expect(occurrences.every((item) => item.draft.title == 'Study'), isTrue);
  });

  testWidgets('a repeat-rule load failure is retryable in the editor', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    final failing = _FailOnceRecurrenceRepository(
      LocalPlannerRecurrenceRepository(fixture.store),
    )..failRepeat = true;
    fixture.overrideRepository = failing;
    await LocalPlannerRecurrenceRepository(fixture.store)
        .create(_dailyReading());
    await fixture.open(tester);

    await _press(tester, find.text('Reading'));
    await _press(
      tester,
      find.byKey(const Key('planner-edit-occurrence-future')),
    );
    expect(find.text('Could not load the repeat rule.'), findsOneWidget);
    expect(find.byKey(const Key('activity-repeat-daily')), findsNothing);

    failing.failRepeat = false;
    await _press(tester, find.byKey(const Key('planner-repeat-retry')));
    expect(find.text('Could not load the repeat rule.'), findsNothing);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('activity-repeat-daily')))
          .selected,
      isTrue,
    );
  });

  testWidgets('weekly label uses the resolved activity date', (tester) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    await fixture.open(tester);

    await _press(tester, find.byKey(const Key('planner-browse-dates')));
    await _press(
      tester,
      find.byKey(ValueKey(('planner-month-day', DateTime.utc(2026, 12, 7)))),
    );
    await _press(tester, find.byKey(const Key('planner-add-activity')));
    await _fill(tester, 'activity-name', 'Reading');
    await _fill(tester, 'activity-time', '09:00');

    expect(find.text('Weekly on Tuesday'), findsOneWidget);
    expect(find.text('Weekly on Monday'), findsNothing);
  });

  testWidgets('a recurrence day load failure is retryable', (tester) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    fixture.overrideDay = _FailsOnceDay(fixture.recurrenceDay);
    await fixture.open(tester);

    expect(find.text('Could not load the planner.'), findsOneWidget);
    await _press(tester, find.text('Retry'));
    expect(find.text('No activities planned for this day.'), findsOneWidget);
  });

  testWidgets('cancelling the edit scope leaves the series unchanged', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
    await fixture.repository.create(_dailyReading());
    await fixture.open(tester);

    await _press(tester, find.text('Reading'));
    await _press(tester, find.text('Cancel'));

    expect(find.byKey(const Key('activity-save')), findsNothing);
    final occurrences = await fixture.repository.occurrences(
      DateTime.utc(2026, 12, 7),
      DateTime.utc(2026, 12, 11),
    );
    expect(occurrences.map((item) => item.draft.duration.inMinutes), [
      20,
      20,
      20,
      20,
    ]);
  });

  testWidgets('failed recurrence save keeps the form and retries', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 7, 13));
    final failing = _FailOnceRecurrenceRepository(
      LocalPlannerRecurrenceRepository(fixture.store),
    );
    fixture.overrideRepository = failing;
    await fixture.open(tester);

    await _addActivity(tester, repeatKey: 'activity-repeat-daily');

    expect(
      find.text('Could not save the activity. Try again.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('activity-save')), findsOneWidget);
    expect(
      await fixture.repository.occurrences(
        DateTime.utc(2026, 12, 7),
        DateTime.utc(2026, 12, 14),
      ),
      isEmpty,
    );
    await _press(tester, find.byKey(const Key('activity-save')));
    expect(find.byKey(const Key('activity-save')), findsNothing);
    expect(
      (await fixture.repository.occurrences(
        DateTime.utc(2026, 12, 7),
        DateTime.utc(2026, 12, 14),
      )).length,
      7,
    );
  });

  testWidgets('creates a monthly habit with a schedule preview', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 31, 13));
    await fixture.open(tester);

    await _press(tester, find.byKey(const Key('planner-add-activity')));
    await _fill(tester, 'activity-name', 'Reading');
    await _fill(tester, 'activity-time', '09:00');
    await _fill(tester, 'activity-duration', '20');
    await _press(tester, find.byKey(const Key('activity-area')));
    await _press(tester, find.text('Educational').last);
    await _press(tester, find.byKey(const Key('activity-repeat-monthly')));

    await tester.ensureVisible(find.text('Schedule preview'));
    await tester.pumpAndSettle();
    expect(
      find.text('Next occurrence: Thursday, December 31, 2026'),
      findsOneWidget,
    );
    expect(find.text('1 occurrence this month'), findsOneWidget);
    expect(find.text('20 minutes each'), findsOneWidget);

    await _press(tester, find.byKey(const Key('activity-save')));
    final occurrences = await fixture.repository.occurrences(
      DateTime.utc(2026, 12, 31),
      DateTime.utc(2027, 2, 1),
    );
    expect(occurrences.map((item) => item.key.date), [
      DateTime.utc(2026, 12, 31),
      DateTime.utc(2027, 1, 31),
    ]);
  });

  testWidgets('requires and previews custom weekdays', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      final fixture = _Fixture(DateTime.utc(2026, 12, 7, 13));
      await fixture.open(tester);

      await _press(tester, find.byKey(const Key('planner-add-activity')));
      await _fill(tester, 'activity-name', 'Reading');
      await _fill(tester, 'activity-time', '09:00');
      await _fill(tester, 'activity-duration', '20');
      await _press(tester, find.byKey(const Key('activity-area')));
      await _press(tester, find.text('Educational').last);
      await _press(tester, find.byKey(const Key('activity-repeat-custom')));
      await _press(tester, find.byKey(const Key('activity-save')));
      expect(find.text('Choose at least one weekday.'), findsOneWidget);
      expect(
        await fixture.repository.occurrences(
          DateTime.utc(2026, 12, 7),
          DateTime.utc(2026, 12, 14),
        ),
        isEmpty,
      );

      await _press(tester, find.byKey(const Key('activity-weekday-2')));
      await _press(tester, find.byKey(const Key('activity-weekday-4')));
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('activity-weekday-2')))
            .selected,
        isTrue,
      );
      expect(
        tester
            .getSemantics(find.byKey(const Key('activity-weekday-2')))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
      expect(find.text('Choose at least one weekday.'), findsNothing);

      await tester.ensureVisible(find.text('Schedule preview'));
      await tester.pumpAndSettle();
      expect(
        find.text('Next occurrence: Tuesday, December 8, 2026'),
        findsOneWidget,
      );
      expect(find.text('8 occurrences this month'), findsOneWidget);
      expect(find.text('20 minutes each'), findsOneWidget);

      await _press(tester, find.byKey(const Key('activity-save')));
      final occurrences = await fixture.repository.occurrences(
        DateTime.utc(2026, 12, 7),
        DateTime.utc(2026, 12, 14),
      );
      expect(occurrences.map((item) => item.key.date.day), [8, 10]);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('monthly preview skips short months with zero this month', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2027, 2, 1, 10));
    await LocalPlannerRecurrenceRepository(fixture.store).create((
      activity: (
        title: 'Reading',
        categoryKey: 'learning',
        duration: const Duration(minutes: 20),
        start: PlannerFixedStart(
          date: DateTime.utc(2027, 1, 31),
          minuteOfDay: 18 * 60,
        ),
      ),
      repeat: PlannerRepeat.monthly,
    ));
    await fixture.open(tester);

    await _press(tester, find.text('Reading'));
    await _press(
      tester,
      find.byKey(const Key('planner-edit-occurrence-future')),
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('activity-repeat-monthly')))
          .selected,
      isTrue,
    );
    await tester.ensureVisible(find.text('Schedule preview'));
    await tester.pumpAndSettle();
    expect(
      find.text('Next occurrence: Wednesday, March 31, 2027'),
      findsOneWidget,
    );
    expect(find.text('No occurrences this month'), findsOneWidget);
    expect(find.text('20 minutes each'), findsOneWidget);
  });

  testWidgets('preview waits for a complete draft and retries failure', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 7, 13));
    final failing = _FailOnceRecurrenceRepository(
      LocalPlannerRecurrenceRepository(fixture.store),
    )..failPreview = true;
    fixture.overrideRepository = failing;
    await fixture.open(tester);

    await _press(tester, find.byKey(const Key('planner-add-activity')));
    await _press(tester, find.byKey(const Key('activity-repeat-daily')));
    expect(
      find.text('Complete the activity to see its preview.'),
      findsOneWidget,
    );

    await _fill(tester, 'activity-name', 'Reading');
    await _fill(tester, 'activity-time', '09:00');
    await _fill(tester, 'activity-duration', '20');
    await _press(tester, find.byKey(const Key('activity-area')));
    await _press(tester, find.text('Educational').last);
    expect(find.text('Could not load the preview.'), findsOneWidget);

    failing.failPreview = false;
    await _press(tester, find.byKey(const Key('planner-preview-retry')));
    expect(find.text('Could not load the preview.'), findsNothing);
    expect(find.text('20 minutes each'), findsOneWidget);
  });

  for (final (locale, repeatLabel, dailyLabel) in const [
    ('en', 'Repeat', 'Daily'),
    ('ru', 'Повтор', 'Ежедневно'),
    ('uz', 'Takrorlash', 'Har kuni'),
    ('uz_Cyrl', 'Такрорлаш', 'Ҳар куни'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme repeat controls fit 320 x 568 at 2x text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final fixture = _Fixture(DateTime.utc(2026, 12, 8, 10));
        await fixture.repository.create(_dailyReading());
        await fixture.open(tester, locale: locale, theme: theme);

        await tester.scrollUntilVisible(
          find.text('Reading'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await _press(tester, find.text('Reading'));
        await _press(
          tester,
          find.byKey(const Key('planner-edit-occurrence-future')),
        );
        await tester.ensureVisible(find.text(repeatLabel));
        await tester.pumpAndSettle();
        expect(find.text(repeatLabel), findsOneWidget);
        await tester.ensureVisible(find.text(dailyLabel));
        await tester.pumpAndSettle();
        expect(find.text(dailyLabel), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      });
    }
  }

  for (final (locale, monthly, custom, previewTitle) in const [
    ('en', 'Monthly', 'Custom weekdays', 'Schedule preview'),
    ('ru', 'Ежемесячно', 'Дни недели', 'Предпросмотр расписания'),
    ('uz', 'Har oy', 'Tanlangan hafta kunlari', 'Jadval ko‘rinishi'),
    ('uz_Cyrl', 'Ҳар ой', 'Танланган ҳафта кунлари', 'Жадвал кўриниши'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme monthly and custom preview fit 320 x 568', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final fixture = _Fixture(DateTime.utc(2026, 12, 7, 13));
        await fixture.open(tester, locale: locale, theme: theme);
        await tester.scrollUntilVisible(
          find.byKey(const Key('planner-add-activity')),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await _press(tester, find.byKey(const Key('planner-add-activity')));
        await _press(tester, find.byKey(const Key('activity-repeat-monthly')));

        await tester.ensureVisible(find.text(monthly));
        await tester.pumpAndSettle();
        expect(find.text(monthly), findsOneWidget);
        expect(find.text(custom), findsOneWidget);
        await tester.ensureVisible(find.text(previewTitle));
        await tester.pumpAndSettle();
        expect(find.text(previewTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      });
    }
  }

  testWidgets('Russian plural forms keep 31 occurrences and 21 minutes', (
    tester,
  ) async {
    final fixture = _Fixture(DateTime.utc(2026, 12, 1, 13));
    await fixture.open(tester, locale: 'ru');

    await _press(tester, find.byKey(const Key('planner-add-activity')));
    await _fill(tester, 'activity-name', 'Reading');
    await _fill(tester, 'activity-time', '09:00');
    await _fill(tester, 'activity-duration', '21');
    await _press(tester, find.byKey(const Key('activity-area')));
    await _press(tester, find.text('Образовательная').last);
    await _press(tester, find.byKey(const Key('activity-repeat-daily')));

    await tester.ensureVisible(find.text('Предпросмотр расписания'));
    await tester.pumpAndSettle();
    expect(find.text('31 повторение в этом месяце'), findsOneWidget);
    expect(find.text('21 минута каждое'), findsOneWidget);
  });
}
