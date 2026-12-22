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
const _active = Key('planner-active-interval');

Future<void> _open(
  WidgetTester tester,
  FakePlannerRepository activities,
  DateTime Function() clock, {
  FakePlannerTimeline? timeline,
  String locale = 'en',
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
          FakeSettingsRepository(StoredSettings(localeTag: locale)),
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

Future<void> _press(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _FailFirstActivityCreate extends FakePlannerRepository {
  bool _failed = false;

  @override
  Future<PlannerActivity> create(PlannerActivityDraft draft) async {
    if (!_failed) {
      _failed = true;
      throw StateError('Temporary storage failure');
    }
    return super.create(draft);
  }
}

void main() {
  testWidgets('cancels the Reading draft started from Maghrib on December 8', (
    tester,
  ) async {
    final activities = FakePlannerRepository();
    final date = DateTime.utc(2026, 12, 8);
    final nextDate = DateTime.utc(2026, 12, 9);
    await activities.create((
      title: 'Walk',
      categoryKey: 'physical',
      duration: const Duration(minutes: 20),
      start: PlannerFixedStart(date: date, minuteOfDay: 17 * 60),
    ));
    final before = await activities.startingOnDates(date, nextDate);
    await _open(tester, activities, () => DateTime.utc(2026, 12, 9, 3));

    await _press(tester, find.byKey(const Key('planner-quick-add-maghrib')));
    await tester.enterText(
      find.byKey(const Key('planner-quick-title')),
      'Reading',
    );
    await _press(tester, find.byKey(const Key('planner-quick-details')));

    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('12/8/2026'), findsOneWidget);
    final prayer = tester.widget<DropdownButtonFormField<PrayerTime>>(
      find.byKey(const Key('activity-prayer')),
    );
    expect(prayer.initialValue, PrayerTime.maghrib);
    expect(await activities.startingOnDates(date, nextDate), before);

    await _press(tester, find.text('Cancel'));
    expect(find.byKey(const Key('planner-quick-add-maghrib')), findsOneWidget);
    expect(find.text('Walk'), findsOneWidget);
    expect(find.text('Reading'), findsNothing);
    expect(await activities.startingOnDates(date, nextDate), before);
  });

  for (final fixed in [false, true]) {
    testWidgets(
      'saves Fajr quick entry with a ${fixed ? 'fixed' : 'prayer'} start',
      (tester) async {
        final activities = _FailFirstActivityCreate();
        final opening = DateTime.utc(2026, 12, 8);
        final anchor = DateTime.utc(2026, 12, 9);
        final end = DateTime.utc(2026, 12, 10);
        await _open(tester, activities, () => DateTime.utc(2026, 12, 8, 12));
        expect(
          find.text('No activities planned for this day.'),
          findsOneWidget,
        );
        Finder key(String value) => find.byKey(Key(value));
        Future<void> fill(String field, String value) async {
          await tester.ensureVisible(key(field));
          await tester.pumpAndSettle();
          await tester.enterText(key(field), value);
        }

        await _press(tester, key('planner-quick-add-fajr'));
        await fill('planner-quick-title', 'Reading');
        await _press(tester, key('planner-quick-details'));
        expect(find.text('12/9/2026'), findsOneWidget);
        if (fixed) {
          await _press(tester, find.text('Fixed time'));
          await fill('activity-time', '08:00');
        } else {
          final prayer = tester.widget<DropdownButtonFormField<PrayerTime>>(
            key('activity-prayer'),
          );
          expect(prayer.initialValue, PrayerTime.fajr);
          expect(find.text('0'), findsOneWidget);
          await fill('activity-offset', '15');
        }
        await fill('activity-duration', '20');
        await _press(tester, key('activity-area'));
        await _press(tester, find.text('Educational').last);
        await _press(tester, key('activity-save'));
        expect(
          find.text('Could not save the activity. Try again.'),
          findsOneWidget,
        );
        expect(await activities.startingOnDates(opening, end), isEmpty);
        await _press(tester, key('activity-save'));

        expect(await activities.startingOnDates(opening, anchor), isEmpty);
        final stored = (await activities.startingOnDates(
          anchor,
          end,
        )).single.draft;
        expect(stored.title, 'Reading');
        expect(stored.duration, const Duration(minutes: 20));
        expect(stored.categoryKey, 'educational');
        expect(stored.start.date, anchor);
        if (fixed) {
          expect((stored.start as PlannerFixedStart).minuteOfDay, 8 * 60);
        } else {
          final start = stored.start as PlannerPrayerStart;
          expect(start.prayer, PrayerTime.fajr);
          expect(start.offset, const Duration(minutes: 15));
        }
        expect(
          find.descendant(
            of: key('planner-interval-fajr'),
            matching: find.text('Reading'),
          ),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets(
    'adds a prayer-relative start and cancels edits without writing',
    (tester) async {
      final activities = FakePlannerRepository();
      final date = DateTime.utc(2026, 12, 8);
      await _open(tester, activities, () => DateTime.utc(2026, 12, 8, 9));
      Future<void> press(Finder finder) => _press(tester, finder);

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

    Future<void> press(Finder finder) => _press(tester, finder);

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
    final empty = find.text('No activities planned for this day.');
    await tester.scrollUntilVisible(empty, -100);
    expect(empty, findsOneWidget);
  });

  for (final (locale, title, active, edit, quickLabel) in [
    (
      'en',
      'Day planner',
      'Current interval',
      'Edit activity',
      'Add activity: Maghrib',
    ),
    (
      'ru',
      'План дня',
      'Текущий период',
      'Изменить занятие',
      'Добавить занятие: Магриб',
    ),
    (
      'uz',
      'Kun rejasi',
      'Joriy oraliq',
      'Mashg‘ulotni tahrirlash',
      'Mashg‘ulot qo‘shish: Shom',
    ),
    (
      'uz_Cyrl',
      'Кун режаси',
      'Жорий оралиқ',
      'Машғулотни таҳрирлаш',
      'Машғулот қўшиш: Шом',
    ),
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
      await tester.scrollUntilVisible(find.text(quickLabel), 100);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(quickLabel), findsOneWidget);
      await _press(tester, find.text(quickLabel));
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.bySemanticsLabel(quickLabel),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('planner-quick-title')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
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
      final activePrayer = find.descendant(
        of: find.byKey(_active),
        matching: find.text(prayer),
      );
      await tester.scrollUntilVisible(activePrayer, 100);
      expect(activePrayer, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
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
    expect(find.byKey(const Key('planner-quick-add-maghrib')), findsNothing);
  });
}
