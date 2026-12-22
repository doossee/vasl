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

void main() {
  for (final (locale, title, active) in [
    ('en', 'Day planner', 'Current interval'),
    ('ru', 'План дня', 'Текущий период'),
    ('uz', 'Kun rejasi', 'Joriy oraliq'),
    ('uz_Cyrl', 'Кун режаси', 'Жорий оралиқ'),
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

      await _open(
        tester,
        FakePlannerRepository(),
        () => DateTime.utc(2026, 12, 8, 12),
        locale: locale,
      );
      expect(find.text(title), findsOneWidget);
      await tester.scrollUntilVisible(find.text(active), 100);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(active), findsOneWidget);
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
