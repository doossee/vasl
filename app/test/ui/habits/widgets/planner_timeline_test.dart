import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/services/planner_timeline_local.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../../testing/fakes/fake_habit_analytics.dart';
import '../../../../testing/fakes/fake_planner_repository.dart';
import '../../../../testing/fakes/fake_planner_timeline.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

const _entry = Key('open-planner-timeline');
const _today = Key('planner-opening-date');
const _browse = Key('planner-browse-dates');
const _returnToday = Key('planner-return-today');
const _active = Key('planner-active-interval');

Future<void> _open(
  WidgetTester tester,
  FakePlannerRepository activities,
  DateTime Function() clock, {
  FakePlannerTimeline? timeline,
  int? missingMaghribDay,
  String locale = 'en',
  String themeMode = 'light',
}) async {
  final location = FakePrayerLocationRepository(cities: [tashkent]);
  await location.selectCity(tashkent.id);
  final prayers = FakePrayerRepository((date, _) {
    final day = (date ?? clock().add(const Duration(hours: 5))).day;
    DateTime instant(int hour, int minute) =>
        DateTime.utc(2026, 12, day, hour - 5, minute);
    return PrayerTimetable(
      city: tashkent,
      date: DateTime.utc(2026, 12, day),
      entries: {
        if (day != missingMaghribDay)
          PrayerTime.maghrib: instant(17, day == 9 ? 1 : 0),
        PrayerTime.isha: instant(18, 20),
        PrayerTime.fajr: instant(6, 10),
        PrayerTime.sunrise: instant(7, 30),
        PrayerTime.dhuhr: instant(12, 20),
        PrayerTime.asr: instant(15, 10),
      },
    );
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prayerLocationRepositoryProvider.overrideWithValue(location),
        plannerRepositoryProvider.overrideWithValue(activities),
        habitAnalyticsProvider.overrideWithValue(
          FakeHabitAnalytics(snapshots: {}),
        ),
        plannerTimelineProvider.overrideWithValue(
          timeline ?? LocalPlannerTimeline(activities, prayers, clock: clock),
        ),
        clockProvider.overrideWithValue(clock),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(
            StoredSettings(localeTag: locale, themeMode: themeMode),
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
  await tester.tap(find.byKey(_entry));
  await tester.pumpAndSettle();
}

class _FailsOnce extends FakePlannerTimeline {
  bool _failed = false;

  @override
  Future<DateTime?> today() async {
    if (!_failed) {
      _failed = true;
      throw StateError('Temporary timetable error');
    }
    return super.today();
  }
}

class _GatedPlannerRepository extends FakePlannerRepository {
  Completer<void>? loadGate;

  @override
  Future<List<PlannerActivity>> startingOnDates(
    DateTime fromInclusive,
    DateTime untilExclusive, {
    ({DateTime start, DateTime end})? completedWithin,
  }) async {
    await loadGate?.future;
    return super.startingOnDates(
      fromInclusive,
      untilExclusive,
      completedWithin: completedWithin,
    );
  }
}

class _FailFirstRemoval extends FakePlannerRepository {
  bool _failed = false;

  @override
  Future<void> remove(int id) async {
    if (!_failed) {
      _failed = true;
      throw StateError('Temporary storage failure');
    }
    await super.remove(id);
  }
}

void main() {
  testWidgets(
    'adds a prayer-relative start and cancels edits without writing',
    (tester) async {
      final activities = FakePlannerRepository();
      final date = DateTime.utc(2026, 12, 8);
      await _open(tester, activities, () => DateTime.utc(2026, 12, 8, 9));
      Future<void> press(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Finder key(String value) => find.byKey(Key(value));
      Future<void> fill(String field, String value) async {
        await tester.ensureVisible(key(field));
        await tester.enterText(key(field), value);
      }

      await press(key('planner-add-activity'));
      await fill('activity-name', 'Reading');
      await press(find.text('Relative to prayer'));
      await press(key('activity-prayer'));
      await press(find.text('Dhuhr').last);
      await fill('activity-offset', '15');
      await fill('activity-duration', '20');
      await press(key('activity-area'));
      await press(find.text('Educational').last);
      await press(key('activity-save'));
      final reading = (await activities.startingOnDates(
        date,
        DateTime.utc(2026, 12, 9),
      )).single;
      final start = reading.draft.start as PlannerPrayerStart;
      expect(start.prayer, PrayerTime.dhuhr);
      expect(start.offset, const Duration(minutes: 15));

      await press(find.text('Reading'));
      expect(find.text('12:35'), findsOneWidget);
      await press(key('planner-edit-activity'));
      expect(find.text('15'), findsOneWidget);
      await fill('activity-offset', '-15');
      await press(find.text('Cancel'));
      expect(await activities.find(reading.id), reading);
      expect(find.text('12:35'), findsOneWidget);
    },
  );

  testWidgets('adds, edits, completes, reopens and removes Reading', (
    tester,
  ) async {
    final activities = _FailFirstRemoval();
    final date = DateTime.utc(2026, 12, 8);
    await _open(tester, activities, () => DateTime.utc(2026, 12, 8, 9));

    Future<void> press(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Finder key(String value) => find.byKey(Key(value));
    Future<void> fill(String field, String value) async {
      await tester.ensureVisible(key(field));
      await tester.enterText(key(field), value);
    }

    await press(key('planner-add-activity'));
    await fill('activity-name', 'Reading');
    await fill('activity-time', '09:00');
    await fill('activity-duration', '20');
    await press(key('activity-area'));
    await press(find.text('Educational').last);
    await press(key('activity-save'));
    final reading = (await activities.startingOnDates(
      date,
      DateTime.utc(2026, 12, 9),
    )).single;
    expect(reading.draft.duration, const Duration(minutes: 20));
    expect(reading.completedStart, isNull);

    await press(find.text('Reading'));
    await press(key('planner-edit-activity'));
    await fill('activity-duration', '30');
    await press(key('activity-save'));
    expect(
      (await activities.find(reading.id))?.draft.duration,
      const Duration(minutes: 30),
    );

    await press(key('planner-complete-activity'));
    expect(
      (await activities.find(reading.id))?.completedStart,
      DateTime.utc(2026, 12, 8, 4),
    );
    await press(key('planner-reopen-activity'));
    expect((await activities.find(reading.id))?.completedStart, isNull);

    await press(key('planner-remove-activity'));
    await press(find.text('Cancel'));
    expect(await activities.find(reading.id), isNotNull);
    await press(key('planner-remove-activity'));
    await press(key('planner-confirm-remove'));
    expect(
      find.text('Could not change the activity. Try again.'),
      findsOneWidget,
    );
    expect(await activities.find(reading.id), isNotNull);
    await press(key('planner-remove-activity'));
    await press(key('planner-confirm-remove'));
    expect(await activities.find(reading.id), isNull);
    expect(find.text('No activities planned for this day.'), findsOneWidget);
  });

  for (final (locale, title, active, edit) in [
    ('en', 'Day planner', 'Current interval', 'Edit activity'),
    ('ru', 'План дня', 'Текущий период', 'Изменить занятие'),
    ('uz', 'Kun rejasi', 'Joriy oraliq', 'Mashg‘ulotni tahrirlash'),
    ('uz_Cyrl', 'Кун режаси', 'Жорий оралиқ', 'Машғулотни таҳрирлаш'),
  ]) {
    testWidgets('$locale exposes the interval at 2× text on a small screen', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final activities = FakePlannerRepository();
      await activities.create((
        title: 'Reading',
        categoryKey: 'learning',
        duration: const Duration(minutes: 20),
        start: PlannerFixedStart(
          date: DateTime.utc(2026, 12, 8),
          minuteOfDay: 17 * 60,
        ),
      ));
      await _open(
        tester,
        activities,
        () => DateTime.utc(2026, 12, 8, 12),
        locale: locale,
      );
      expect(find.text(title), findsOneWidget);
      await tester.scrollUntilVisible(find.text(active), 100);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(active), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Reading'), 100);
      await tester.tap(find.text('Reading'));
      await tester.pumpAndSettle();
      final editButton = find.byKey(const Key('planner-edit-activity'));
      await tester.scrollUntilVisible(editButton, 100);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(edit), findsOneWidget);
      await tester.tap(editButton);
      await tester.pumpAndSettle();
      expect(find.text(edit), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('today rolls at Maghrib but not at civil midnight', (
    tester,
  ) async {
    final activities = FakePlannerRepository();
    for (final (instant, openingDay, prayer) in [
      (DateTime.utc(2026, 12, 8, 11, 59), 7, 'Asr'),
      (DateTime.utc(2026, 12, 8, 12), 8, 'Maghrib'),
      (DateTime.utc(2026, 12, 8, 19), 8, 'Isha'),
      (DateTime.utc(2026, 12, 9, 12, 1), 9, 'Maghrib'),
    ]) {
      await _open(tester, activities, () => instant);
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December $openingDay'),
      );
      expect(
        find.descendant(of: find.byKey(_active), matching: find.text(prayer)),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('browses opening dates in the month grid and returns to Today', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    final activities = _GatedPlannerRepository();
    await _open(tester, activities, () => DateTime.utc(2026, 12, 8, 12));
    final maghrib = find.byKey(const Key('planner-interval-maghrib'));
    void expectOpening(String date, String time) {
      expect(tester.widget<Text>(find.byKey(_today)).data, contains(date));
      expect(
        find.descendant(of: maghrib, matching: find.text(time)),
        findsOneWidget,
      );
    }

    expectOpening('December 8', '17:00');
    expect(find.byKey(_active), findsOneWidget);
    expect(find.bySemanticsLabel('Browse planner dates'), findsOneWidget);
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    final selectionGate = activities.loadGate = Completer<void>();
    await tester.tap(find.bySemanticsLabel('Wednesday, December 9, 2026'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 9'),
    );
    expect(maghrib, findsNothing);
    selectionGate.complete();
    await tester.pumpAndSettle();

    expectOpening('December 9', '17:01');
    expect(find.byKey(_active), findsNothing);
    expect(find.text('No activities planned for this day.'), findsOneWidget);
    final todayGate = activities.loadGate = Completer<void>();
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.byKey(_today), findsNothing);
    expect(maghrib, findsNothing);
    todayGate.complete();
    await tester.pumpAndSettle();
    expectOpening('December 8', '17:00');
    expect(find.byKey(_active), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('keeps the browsed date across Maghrib until picker Today', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 12, 8, 12);
    await _open(tester, FakePlannerRepository(), () => now);
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey(('planner-month-day', DateTime.utc(2026, 12, 7)))),
    );
    await tester.pumpAndSettle();
    now = DateTime.utc(2026, 12, 9, 12, 1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 7'),
    );
    expect(find.byKey(_active), findsNothing);

    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_returnToday));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 9'),
    );
    expect(find.byKey(_active), findsOneWidget);
  });

  testWidgets(
    'keeps navigation available when a selected day has no closing Maghrib',
    (tester) async {
      await _open(
        tester,
        FakePlannerRepository(),
        () => DateTime.utc(2026, 12, 8, 12),
        missingMaghribDay: 10,
      );
      await tester.tap(find.byKey(_browse));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ValueKey(('planner-month-day', DateTime.utc(2026, 12, 9)))),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December 9'),
      );
      expect(
        find.text('Prayer times for this planner day are unavailable.'),
        findsOneWidget,
      );
      expect(find.text('No activities planned for this day.'), findsNothing);
      expect(find.byKey(const Key('planner-interval-maghrib')), findsNothing);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December 9'),
      );
      await tester.tap(find.byKey(_returnToday));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December 8'),
      );
      expect(find.byKey(const Key('planner-interval-maghrib')), findsOneWidget);
    },
  );

  for (final (locale, theme, browse, today) in [
    ('en', 'light', 'Browse planner dates', 'Today'),
    ('ru', 'dark', 'Выбрать дату плана', 'Сегодня'),
    ('uz', 'light', 'Reja sanasini tanlash', 'Bugun'),
    ('uz_Cyrl', 'dark', 'Режа санасини танлаш', 'Бугун'),
  ]) {
    testWidgets(
      '$locale $theme month grid works at 2× text on a small screen',
      (tester) async {
        final semantics = tester.ensureSemantics();

        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _open(
          tester,
          FakePlannerRepository(),
          () => DateTime.utc(2026, 12, 8, 12),
          locale: locale,
          themeMode: theme,
        );
        expect(find.bySemanticsLabel(browse), findsOneWidget);
        await tester.tap(find.byKey(_browse));
        await tester.pumpAndSettle();
        expect(find.text(browse), findsOneWidget);
        final todayButton = find.byKey(_returnToday);
        expect(find.bySemanticsLabel(today), findsOneWidget);
        await tester.tap(todayButton);
        await tester.pumpAndSettle();
        expect(find.byKey(_today), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );
  }

  testWidgets('same-date prayer refresh keeps rows and scroll position', (
    tester,
  ) async {
    final activities = _GatedPlannerRepository();
    var now = DateTime.utc(2026, 12, 8, 13, 19); // 18:19 in Tashkent.
    for (var i = 0; i < 20; i++) {
      await activities.create((
        title: 'Reading $i',
        categoryKey: 'learning',
        duration: const Duration(minutes: 20),
        start: PlannerFixedStart(
          date: DateTime.utc(2026, 12, 8),
          minuteOfDay: 18 * 60 + 20,
        ),
      ));
    }
    await _open(tester, activities, () => now);
    final lastActivity = find.text('Reading 19');
    await tester.scrollUntilVisible(lastActivity, 250);
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    final scrolled = position.pixels;
    expect(scrolled, greaterThan(0));
    expect(lastActivity.hitTestable(), findsOneWidget);

    final gate = activities.loadGate = Completer<void>();
    now = DateTime.utc(2026, 12, 8, 13, 20); // Isha, same opening date.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(lastActivity.hitTestable(), findsOneWidget);
    expect(position.pixels, scrolled);
    gate.complete();
    await tester.pumpAndSettle();
    expect(position.pixels, scrolled);
    final isha = find.byKey(const Key('planner-interval-isha'));
    expect(
      find.descendant(of: isha, matching: find.byKey(_active)),
      findsOneWidget,
    );

    final sunsetGate = activities.loadGate = Completer<void>();
    now = DateTime.utc(2026, 12, 9, 12, 1); // 17:01, next opening Maghrib.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(lastActivity, findsNothing);
    expect(find.text('Loading the planner…'), findsOneWidget);
    sunsetGate.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 9'),
    );
    expect(lastActivity, findsNothing);
  });

  testWidgets('updates an open timeline at Maghrib', (tester) async {
    var now = DateTime.utc(2026, 12, 8, 11, 59);
    await _open(tester, FakePlannerRepository(), () => now);
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 7'),
    );
    now = DateTime.utc(2026, 12, 8, 12);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 8'),
    );
    expect(
      find.descendant(of: find.byKey(_active), matching: find.text('Maghrib')),
      findsOneWidget,
    );
  });

  testWidgets('groups the 08:00 activity under Fajr, not sunrise', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final activities = FakePlannerRepository();
    await activities.create((
      title: 'Reading',
      categoryKey: 'learning',
      duration: const Duration(minutes: 20),
      start: PlannerFixedStart(
        date: DateTime.utc(2026, 12, 9),
        minuteOfDay: 480,
      ),
    ));
    await _open(tester, activities, () => DateTime.utc(2026, 12, 9, 3));
    final reading = find.text('Reading');
    await tester.ensureVisible(reading);
    final fajr = find.byKey(const Key('planner-interval-fajr'));
    expect(find.descendant(of: fajr, matching: reading), findsOneWidget);
    for (final label in ['08:00', '20 min', 'Educational']) {
      expect(
        find.descendant(of: fajr, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.byKey(const Key('planner-interval-sunrise')), findsNothing);
    expect(find.bySemanticsLabel('Current interval'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('shows empty day, then a recoverable load error separately', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 8, 12);
    await _open(tester, FakePlannerRepository(), () => now);
    expect(find.text('No activities planned for this day.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await _open(
      tester,
      FakePlannerRepository(),
      () => now,
      timeline: _FailsOnce(),
    );
    expect(find.text('Could not load the planner.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(
      find.text('Prayer times for this planner day are unavailable.'),
      findsOneWidget,
    );
    expect(find.text('No activities planned for this day.'), findsNothing);
  });
}
