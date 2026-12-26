import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/services/planner_timeline_local.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/ui/habits/widgets/planner_activity_detail_screen.dart';
import 'package:vasl/ui/prayer/widgets/prayer_journal_screen.dart';
import 'package:vasl/ui/prayer/widgets/prayer_timetable_screen.dart';
import 'package:vasl/ui/shell/vasl_tab_bar.dart';
import 'package:vasl/ui/zikr/widgets/zikr_tab.dart';

import '../../../testing/fakes/fake_clock.dart';
import '../../../testing/fakes/fake_habit_analytics.dart';
import '../../../testing/fakes/fake_planner_recurrence_day.dart';
import '../../../testing/fakes/fake_planner_repository.dart';
import '../../../testing/fakes/fake_prayer_journal_repository.dart';
import '../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../testing/fakes/fake_prayer_repository.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fake_zikr_repository.dart';
import '../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

PrayerTimetable _timetable(DateTime date) => PrayerTimetable(
  city: tashkent,
  date: date,
  entries: {
    PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10),
    PrayerTime.sunrise: DateTime.utc(2026, 12, 7, 2, 29),
    PrayerTime.dhuhr: DateTime.utc(2026, 12, 7, 7, 19),
    PrayerTime.asr: DateTime.utc(2026, 12, 7, 10, 12),
    PrayerTime.maghrib: DateTime.utc(2026, 12, 7, 11, 57),
    PrayerTime.isha: DateTime.utc(2026, 12, 7, 13, 12),
  },
  nextPrayer: (prayer: PrayerTime.isha, at: DateTime.utc(2026, 12, 7, 13, 12)),
);

class _FlakyPrayerRepository extends FakePrayerRepository {
  _FlakyPrayerRepository() : super((date, _) => _timetable(date!));

  bool fail = true;

  @override
  Future<PrayerTimetable?> load({DateTime? date}) async {
    if (fail) throw StateError('timetable unavailable');
    return super.load(date: date ?? DateTime.utc(2026, 12, 7));
  }
}

class _FlakyLocationRepository extends FakePrayerLocationRepository {
  _FlakyLocationRepository() : super(cities: [tashkent]);

  bool fail = false;

  @override
  Future<PrayerCity?> loadSelectedCity() async {
    if (fail) throw StateError('city lookup failed');
    return super.loadSelectedCity();
  }
}

class _GatedLocationRepository extends FakePrayerLocationRepository {
  _GatedLocationRepository() : super(cities: [tashkent]);

  final gate = Completer<void>();

  @override
  Future<PrayerCity?> loadSelectedCity() async {
    await gate.future;
    return super.loadSelectedCity();
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required DateTime Function() clock,
  FakePrayerLocationRepository? location,
  FakePrayerRepository? prayers,
  FakePrayerJournalRepository? journal,
  FakePlannerRepository? planner,
  LocalPlannerTimeline? timeline,
  String locale = 'en',
  String theme = 'light',
  Size size = const Size(360, 800),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final city = location ?? FakePrayerLocationRepository(cities: [tashkent]);
  if (location == null) await city.selectCity(tashkent.id);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock),
        prayerLocationRepositoryProvider.overrideWithValue(city),
        prayerRepositoryProvider.overrideWithValue(
          prayers ??
              FakePrayerRepository(
                (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
              ),
        ),
        if (journal != null)
          prayerJournalRepositoryProvider.overrideWithValue(journal),
        if (planner != null)
          plannerRepositoryProvider.overrideWithValue(planner),
        if (timeline != null)
          plannerTimelineProvider.overrideWithValue(timeline),
        habitAnalyticsProvider.overrideWithValue(
          FakeHabitAnalytics(snapshots: {}),
        ),
        plannerRecurrenceDayProvider.overrideWithValue(
          FakePlannerRecurrenceDay(),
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
}

void main() {
  testWidgets('Home shows the next prayer and opens the Prayer tab', (
    tester,
  ) async {
    await _pump(tester, clock: () => DateTime.utc(2026, 12, 7, 12));

    expect(find.text('Next prayer'), findsOneWidget);
    expect(find.text('Isha'), findsOneWidget);
    expect(find.text('18:12'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-next-prayer')));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerTimetableScreen), findsOneWidget);
    expect(tester.widget<VaslTabBar>(find.byType(VaslTabBar)).selectedIndex, 2);

    await tester.tap(find.byKey(const Key('tab-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ZikrTab), findsOneWidget);
    expect(tester.widget<VaslTabBar>(find.byType(VaslTabBar)).selectedIndex, 1);
  });

  testWidgets('Home next prayer opens today after browsing another date', (
    tester,
  ) async {
    await _pump(tester, clock: () => DateTime.utc(2026, 12, 7, 12));
    await tester.tap(find.byKey(const Key('tab-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prayer-next-date')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('prayer-countdown')), findsNothing);

    await tester.tap(find.byKey(const Key('tab-0')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('home-next-prayer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-next-prayer')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('prayer-countdown')), findsOneWidget);
  });

  testWidgets('Home next prayer shows no city and opens Prayer', (
    tester,
  ) async {
    await _pump(
      tester,
      clock: () => DateTime.utc(2026, 12, 7, 12),
      location: FakePrayerLocationRepository(cities: []),
      prayers: FakePrayerRepository((_, _) => null),
    );

    expect(find.text('Choose a city to see prayer times.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-next-prayer')));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerTimetableScreen), findsOneWidget);
  });

  testWidgets('Home next prayer retries a failed load', (tester) async {
    final prayers = _FlakyPrayerRepository();
    await _pump(
      tester,
      clock: () => DateTime.utc(2026, 12, 7, 12),
      prayers: prayers,
    );

    expect(find.text('Could not load the prayer timetable.'), findsOneWidget);
    prayers.fail = false;
    await tester.tap(find.byKey(const Key('home-next-prayer-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Isha'), findsOneWidget);
    expect(find.text('18:12'), findsOneWidget);
  });

  testWidgets('Home next prayer retries a failed city lookup', (tester) async {
    final location = _FlakyLocationRepository();
    await location.selectCity(tashkent.id);
    location.fail = true;
    await _pump(
      tester,
      clock: () => DateTime.utc(2026, 12, 7, 12),
      location: location,
    );

    expect(find.text('Could not load the prayer timetable.'), findsOneWidget);
    location.fail = false;
    await tester.tap(find.byKey(const Key('home-next-prayer-retry')));
    await tester.pumpAndSettle();

    expect(find.text('Isha'), findsOneWidget);
    expect(find.text('18:12'), findsOneWidget);
  });

  testWidgets('Home next prayer shows loading text', (tester) async {
    final location = _GatedLocationRepository();
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(720, 1600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(
            FakeClock(DateTime.utc(2026, 12, 7, 12)).call,
          ),
          prayerLocationRepositoryProvider.overrideWithValue(location),
          prayerRepositoryProvider.overrideWithValue(
            FakePrayerRepository(
              (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
            ),
          ),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
        ],
        child: const VaslApp(),
      ),
    );
    await tester.pump();
    expect(find.text('Loading prayer times…'), findsOneWidget);
    location.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Isha'), findsOneWidget);
  });

  testWidgets('tracker opens correction for yesterday', (tester) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 7, 14));
    final journal = FakePrayerJournalRepository(
      clock: clock.call,
      timetable: FakePrayerRepository(
        (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
      ),
    );
    final city = FakePrayerLocationRepository(cities: [tashkent]);
    await city.selectCity(tashkent.id);
    await _pump(tester, clock: clock.call, journal: journal, location: city);
    await tester.tap(find.byKey(const Key('tab-2')));
    await tester.pumpAndSettle();

    final entry = find.byKey(const Key('prayer-journal'));
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(PrayerJournalScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('prayer-journal-previous-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prayer-journal-fajr')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Missed'));
    await tester.pumpAndSettle();

    final day = await journal.loadDay(DateTime.utc(2026, 12, 6));
    expect(day.marks[PrayerTime.fajr], PrayerMark.missed);
  });

  testWidgets('planner timeline opens activity details', (tester) async {
    final activities = FakePlannerRepository();
    final activity = await activities.create((
      title: 'Walk',
      categoryKey: 'physical',
      duration: const Duration(minutes: 20),
      start: PlannerFixedStart(
        date: DateTime.utc(2026, 12, 8),
        minuteOfDay: 17 * 60,
      ),
    ));
    DateTime clock() => DateTime.utc(2026, 12, 9, 3);
    final prayers = FakePrayerRepository((date, _) {
      final civil = date ?? clock().add(const Duration(hours: 5));
      final day = civil.day;
      DateTime instant(int hour, int minute) =>
          DateTime.utc(civil.year, civil.month, day, hour - 5, minute);
      return PrayerTimetable(
        city: tashkent,
        date: DateTime.utc(civil.year, civil.month, day),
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
    await _pump(
      tester,
      clock: clock,
      prayers: prayers,
      planner: activities,
      timeline: LocalPlannerTimeline(activities, prayers, clock: clock),
    );

    await tester.tap(find.byKey(const Key('open-habits')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-planner-timeline')));
    await tester.pumpAndSettle();
    expect(find.text('Walk'), findsOneWidget);

    final row = find.byKey(Key('planner-row-activity-${activity.id}'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(find.byType(PlannerActivityDetailScreen), findsOneWidget);
    expect(find.text('Activity details'), findsOneWidget);
  });

  testWidgets('next-prayer card is an accessible button', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, clock: () => DateTime.utc(2026, 12, 7, 12));

    final node = tester.getSemantics(find.byKey(const Key('home-next-prayer')));
    final data = node.getSemanticsData();
    expect(data.label, contains('Next prayer'));
    expect(data.label, contains('Isha'));
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  final labels = {
    'en': 'Next prayer',
    'ru': 'Следующий намаз',
    'uz': 'Keyingi namoz',
    'uz_Cyrl': 'Кейинги намоз',
  };
  for (final locale in labels.keys) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme journeys at 320x568 text scale 2.0', (
        tester,
      ) async {
        await _pump(
          tester,
          clock: () => DateTime.utc(2026, 12, 7, 12),
          locale: locale,
          theme: theme,
          size: const Size(320, 568),
          textScale: 2,
        );
        expect(find.text(labels[locale]!), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(const Key('home-next-prayer')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('home-next-prayer')));
        await tester.pumpAndSettle();
        expect(find.byType(PrayerTimetableScreen), findsOneWidget);
        await tester.tap(find.byKey(const Key('tab-1')));
        await tester.pumpAndSettle();
        expect(find.byType(ZikrTab), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
