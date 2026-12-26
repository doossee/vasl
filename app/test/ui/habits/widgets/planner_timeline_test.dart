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
import '../../../../testing/fakes/fake_planner_recurrence_day.dart';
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
  bool adjustedIsha = false,
  String locale = 'en',
  String themeMode = 'light',
}) async {
  final location = FakePrayerLocationRepository(cities: [tashkent]);
  await location.selectCity(tashkent.id);
  final prayers = FakePrayerRepository((date, _) {
    final civil = date ?? clock().add(const Duration(hours: 5));
    final day = civil.day;
    DateTime instant(int hour, int minute) =>
        DateTime.utc(civil.year, civil.month, day, hour - 5, minute);
    return PrayerTimetable(
      city: tashkent,
      date: DateTime.utc(civil.year, civil.month, day),
      entries: {
        if (day != missingMaghribDay)
          PrayerTime.maghrib: instant(17, day == 9 ? 1 : 0),
        PrayerTime.isha: adjustedIsha
            ? instant(23, 30).add(const Duration(minutes: 60))
            : instant(18, 20),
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
        prayerRepositoryProvider.overrideWithValue(prayers),
        plannerRepositoryProvider.overrideWithValue(activities),
        habitAnalyticsProvider.overrideWithValue(
          FakeHabitAnalytics(snapshots: {}),
        ),
        plannerTimelineProvider.overrideWithValue(
          timeline ?? LocalPlannerTimeline(activities, prayers, clock: clock),
        ),
        plannerRecurrenceDayProvider.overrideWithValue(
          FakePlannerRecurrenceDay(),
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
  int loads = 0;

  @override
  Future<List<PlannerActivity>> startingOnDates(
    DateTime fromInclusive,
    DateTime untilExclusive, {
    ({DateTime start, DateTime end})? completedWithin,
  }) async {
    loads++;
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

  for (final (prayer, offset, anchor, interval, time, adjustedIsha) in [
    (PrayerTime.isha, 15, 8, 'isha', '00:45', true),
    (PrayerTime.maghrib, -15, 9, 'asr', '16:46', true),
    // December 8 Isha minus 90 minutes falls before the opening Maghrib;
    // December 9 Isha minus 90 minutes falls before the closing Maghrib.
    (PrayerTime.isha, -90, 9, 'asr', '16:50', false),
  ]) {
    testWidgets(
      'browsed ${prayer.name} quick entry at offset $offset uses the timetable anchor',
      (tester) async {
        final activities = FakePlannerRepository();
        await _open(
          tester,
          activities,
          () => DateTime.utc(2026, 12, 7, 12),
          adjustedIsha: adjustedIsha,
        );
        final opening = DateTime.utc(2026, 12, 8);
        Finder key(String name) => find.byKey(Key(name));
        await _press(tester, find.byKey(_browse));
        await _press(
          tester,
          find.byKey(ValueKey(('planner-month-day', opening))),
        );
        await _press(tester, key('planner-quick-add-${prayer.name}'));
        await tester.enterText(key('planner-quick-title'), 'Reading');
        await _press(tester, key('planner-quick-details'));
        expect(find.text('Reading'), findsOneWidget);
        expect(
          tester
              .widget<DropdownButtonFormField<PrayerTime>>(
                key('activity-prayer'),
              )
              .initialValue,
          prayer,
        );
        for (final (field, value) in [
          ('activity-offset', '$offset'),
          ('activity-duration', '20'),
        ]) {
          await tester.ensureVisible(key(field));
          await tester.enterText(key(field), value);
          await tester.pumpAndSettle();
        }
        await _press(tester, key('activity-area'));
        await _press(tester, find.text('Educational').last);
        await _press(tester, key('activity-save'));
        final saved = (await activities.startingOnDates(
          opening,
          DateTime.utc(2026, 12, 10),
        )).single;
        final start = saved.draft.start as PlannerPrayerStart;
        expect(start.date, DateTime.utc(2026, 12, anchor));
        expect(start.prayer, prayer);
        expect(start.offset, Duration(minutes: offset));
        final row = key('planner-interval-$interval');
        await tester.scrollUntilVisible(row, 100);
        expect(
          find.descendant(of: row, matching: find.text('Reading')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row, matching: find.text(time)),
          findsOneWidget,
        );
      },
    );
  }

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

  for (final (name, openingDay, time, prayer, anchorDay, interval, intervalTime)
      in [
        ('Evening reading', 9, '17:15', null, 9, 'maghrib', '17:01'),
        ('Midnight reading', 9, '00:30', null, 10, 'isha', '18:20'),
        (
          'Morning reading',
          9,
          null,
          (PrayerTime.fajr, 'Fajr', 15, '06:25'),
          10,
          'fajr',
          '06:10',
        ),
        (
          'Adjusted Isha reading',
          8,
          null,
          (PrayerTime.isha, 'Isha', 15, '00:45'),
          8,
          'isha',
          '00:30',
        ),
        (
          'Before closing Maghrib',
          8,
          null,
          (PrayerTime.maghrib, 'Maghrib', -15, '16:46'),
          9,
          'asr',
          '15:10',
        ),
        (
          'At opening Maghrib',
          8,
          null,
          (PrayerTime.maghrib, 'Maghrib', 0, '17:00'),
          8,
          'maghrib',
          '17:00',
        ),
        ('Overlapping reading', 8, '17:00', null, 9, 'asr', '15:10'),
        ('Corrected gap reading', 9, '17:00', null, 9, 'maghrib', '17:01'),
      ]) {
    testWidgets('keeps $name in the browsed day', (tester) async {
      final activities = FakePlannerRepository();
      await _open(
        tester,
        activities,
        () => DateTime.utc(2026, 12, 7, 12),
        adjustedIsha: prayer?.$1 == PrayerTime.isha,
      );
      final opening = DateTime.utc(2026, 12, openingDay);
      Future<void> press(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Finder key(String value) => find.byKey(Key(value));
      await press(find.byKey(_browse));
      await press(find.byKey(ValueKey(('planner-month-day', opening))));
      await press(key('planner-add-activity'));
      if (prayer != null) {
        await press(find.text('Relative to prayer'));
        await press(key('activity-prayer'));
        await press(find.text(prayer.$2).last);
      }
      for (final (field, text) in [
        ('activity-name', name),
        if (time != null)
          ('activity-time', time)
        else
          ('activity-offset', prayer!.$3.toString()),
        ('activity-duration', '20'),
      ]) {
        await tester.ensureVisible(key(field));
        await tester.enterText(key(field), text);
        await tester.pumpAndSettle();
      }
      await press(key('activity-area'));
      await press(find.text('Educational').last);
      await press(key('activity-save'));
      if (time == '17:00' && openingDay == 9) {
        // 17:00 is before the December 9 opening and exactly at the excluded
        // December 10 closing. Neither date can be silently substituted.
        expect(
          find.text('Choose a start within this planner day.'),
          findsOneWidget,
        );
        expect(
          await activities.startingOnDates(
            DateTime.utc(2026, 12, 8),
            DateTime.utc(2026, 12, 11),
          ),
          isEmpty,
        );
        await tester.ensureVisible(key('activity-time'));
        await tester.enterText(key('activity-time'), '17:15');
        await tester.pumpAndSettle();
        await press(key('activity-save'));
      } else if (time == '17:00') {
        expect(find.text('Choose the activity date'), findsOneWidget);
        expect(
          await activities.startingOnDates(
            DateTime.utc(2026, 12, 8),
            DateTime.utc(2026, 12, 11),
          ),
          isEmpty,
        );
        await press(
          find.descendant(
            of: find.byType(SimpleDialog),
            matching: find.text('Wednesday, December 9, 2026'),
          ),
        );
      }

      expect(
        find.text('Choose a start within this planner day.'),
        findsNothing,
      );
      expect(find.text('Choose the activity date'), findsNothing);
      final saved = (await activities.startingOnDates(
        DateTime.utc(2026, 12, 8),
        DateTime.utc(2026, 12, 11),
      )).single;
      final start = saved.draft.start;
      expect(start.date, DateTime.utc(2026, 12, anchorDay));
      if (prayer != null) {
        final relative = start as PlannerPrayerStart;
        expect(relative.prayer, prayer.$1);
        expect(relative.offset, Duration(minutes: prayer.$3));
      } else {
        final fixed = start as PlannerFixedStart;
        expect(fixed.minuteOfDay, switch (time) {
          '17:15' => 17 * 60 + 15,
          '00:30' => 30,
          '17:00' => openingDay == 8 ? 17 * 60 : 17 * 60 + 15,
          _ => fail('Unexpected clock fixture: $time'),
        });
      }
      expect(find.byKey(_browse), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(_today), -150);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December $openingDay'),
      );
      final intervalRow = key('planner-interval-$interval');
      await tester.scrollUntilVisible(intervalRow, 150);
      expect(
        find.descendant(of: intervalRow, matching: find.text(intervalTime)),
        prayer?.$4 == intervalTime ? findsNWidgets(2) : findsOneWidget,
      );
      if (prayer != null && prayer.$4 != intervalTime) {
        expect(
          find.descendant(of: intervalRow, matching: find.text(prayer.$4)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: intervalRow, matching: find.text(name)),
        findsOneWidget,
      );
    });
  }

  testWidgets('can browse a valid day and return when Today is unavailable', (
    tester,
  ) async {
    // January 1 at 02:00 in Tashkent; no January 1 Maghrib.
    var now = DateTime.utc(2026, 12, 31, 21);
    await _open(
      tester,
      FakePlannerRepository(),
      () => now,
      missingMaghribDay: 1,
    );
    final maghrib = find.byKey(const Key('planner-interval-maghrib'));
    final unavailable = find.text(
      'Prayer times for this planner day are unavailable.',
    );
    expect(unavailable, findsOneWidget);
    expect(find.byKey(_today), findsNothing);
    expect(maghrib, findsNothing);
    expect(find.byKey(_browse), findsOneWidget);
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    await tester.tap(
      find.byKey(ValueKey(('planner-month-day', DateTime.utc(2027, 1, 2)))),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(_today)).data, contains('January 2'));
    expect(
      find.descendant(of: maghrib, matching: find.text('17:00')),
      findsOneWidget,
    );
    expect(unavailable, findsNothing);
    expect(find.byKey(_active), findsNothing);

    await tester.tap(find.byKey(_returnToday));
    await tester.pumpAndSettle();
    expect(unavailable, findsOneWidget);
    expect(find.byKey(_today), findsNothing);
    expect(maghrib, findsNothing);
    expect(find.byKey(_browse), findsOneWidget);

    now = DateTime.utc(2027, 1, 2, 12); // January 2 at opening Maghrib.
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(unavailable, findsNothing);
    expect(tester.widget<Text>(find.byKey(_today)).data, contains('January 2'));
    expect(
      find.descendant(of: maghrib, matching: find.byKey(_active)),
      findsOneWidget,
    );
  });

  testWidgets('keeps the browsed date across Maghrib until picker Today', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 12, 8, 12);
    final activities = _GatedPlannerRepository();
    await _open(tester, activities, () => now);
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey(('planner-month-day', DateTime.utc(2026, 12, 7)))),
    );
    await tester.pumpAndSettle();
    final pastLoads = activities.loads;
    now = DateTime.utc(2026, 12, 9, 12, 1);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(activities.loads, pastLoads);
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

  testWidgets('compact month days have 48 dp targets and 8 dp gaps', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _open(
      tester,
      FakePlannerRepository(),
      () => DateTime.utc(2026, 12, 8, 12),
    );
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    Finder day(int day) => find.byKey(
      ValueKey(('planner-month-day', DateTime.utc(2026, 12, day))),
    );
    final first = tester.getRect(day(1));
    final second = tester.getRect(day(2));
    expect(first.width, greaterThanOrEqualTo(48));
    expect(first.height, greaterThanOrEqualTo(48));
    expect(second.top - first.bottom, greaterThanOrEqualTo(8));
    expect(find.text('Tuesday, December 1, 2026'), findsOneWidget);
    await tester.scrollUntilVisible(day(31), 200);
    await tester.tap(day(31));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 31'),
    );
  });

  testWidgets('Uzbek Cyrillic month and weekday stay in Cyrillic', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(
      tester,
      FakePlannerRepository(),
      () => DateTime.utc(2026, 12, 8, 12),
      locale: 'uz_Cyrl',
    );
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    expect(find.text('2026 йил декабрь'), findsOneWidget);
    expect(find.text('Ч'), findsOneWidget);
    expect(
      find.bySemanticsLabel('чоршанба, 2026 йил 9 декабрь'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('чоршанба, 2026 йил 9 декабрь'));
    await tester.pumpAndSettle();
    expect(find.text('чоршанба, 2026 йил 9 декабрь'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an inconsistent Today does not trigger an endless reload', (
    tester,
  ) async {
    final old = DateTime.utc(2026, 12, 8);
    final stale = FakePlannerTimeline(
      todayDate: old,
      days: {
        old: (
          date: old,
          intervals: [
            (
              prayer: PrayerTime.maghrib,
              start: DateTime.utc(2026, 12, 8, 12),
              end: DateTime.utc(2026, 12, 9, 12, 1),
            ),
          ],
          activeInterval: null,
          activities: [],
          unresolved: [],
        ),
      },
    );
    await _open(
      tester,
      FakePlannerRepository(),
      () => DateTime.utc(2026, 12, 9, 12, 1),
      timeline: stale,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(_today), findsNothing);
    expect(find.byKey(const Key('planner-interval-maghrib')), findsNothing);
    expect(
      find.text('Prayer times for this planner day are unavailable.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('a delayed return to Today recomputes a crossed Maghrib', (
    tester,
  ) async {
    final activities = _GatedPlannerRepository();
    var now = DateTime.utc(2026, 12, 9, 12); // A minute before 17:01.
    await _open(tester, activities, () => now);
    await tester.tap(find.byKey(_browse));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey(('planner-month-day', DateTime.utc(2026, 12, 7)))),
    );
    await tester.pumpAndSettle();
    final browsedLoads = activities.loads;
    final gate = activities.loadGate = Completer<void>();
    await tester.tap(find.byKey(_returnToday));
    await tester.pumpAndSettle();
    expect(activities.loads, browsedLoads + 1);
    expect(find.byKey(_today), findsNothing);
    now = DateTime.utc(2026, 12, 9, 12, 1);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 9'),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('planner-interval-maghrib')),
        matching: find.byKey(_active),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
    expect(activities.loads, browsedLoads + 2);
  });

  testWidgets('retained Today rows expire during a pending refresh', (
    tester,
  ) async {
    final activities = _GatedPlannerRepository();
    var now = DateTime.utc(2026, 12, 8, 13, 19);
    await _open(tester, activities, () => now);
    final maghrib = find.byKey(const Key('planner-interval-maghrib'));
    final gate = activities.loadGate = Completer<void>();
    now = DateTime.utc(2026, 12, 8, 13, 20);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(maghrib, findsOneWidget);
    now = DateTime.utc(2026, 12, 9, 12, 1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(maghrib, findsNothing);
    expect(find.text('Loading the planner…'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(_today)).data,
      contains('December 9'),
    );
    expect(
      find.descendant(of: maghrib, matching: find.text('17:01')),
      findsOneWidget,
    );
  });

  testWidgets(
    'a refresh completing at closing cannot briefly restore yesterday',
    (tester) async {
      final activities = _GatedPlannerRepository();
      var now = DateTime.utc(2026, 12, 8, 13, 19);
      await _open(tester, activities, () => now);
      final gate = activities.loadGate = Completer<void>();
      now = DateTime.utc(2026, 12, 8, 13, 20);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December 8'),
      );
      now = DateTime.utc(2026, 12, 9, 12, 1);
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(_today)).data,
        contains('December 9'),
      );
      expect(find.byKey(_active), findsOneWidget);
    },
  );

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
    expect(find.byKey(const Key('planner-quick-add-maghrib')), findsNothing);
  });
}
