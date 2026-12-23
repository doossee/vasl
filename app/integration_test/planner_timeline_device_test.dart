import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../test/data/repositories/prayer_location_repository_contract.dart'
    show tashkent;
import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_prayer_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('VASL_PLANNER_SCREENSHOTS');
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  testWidgets('Android renders an empty and populated planner day', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 9, 3);
    final location = FakePrayerLocationRepository(cities: [tashkent]);
    await location.selectCity(tashkent.id);
    final database = AppDatabase(NativeDatabase.memory());
    final providers = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(() => now),
        prayerLocationRepositoryProvider.overrideWithValue(location),
        prayerRepositoryProvider.overrideWithValue(
          FakePrayerRepository((date, _) {
            final day = (date ?? now).day;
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
          }),
        ),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(
            const StoredSettings(localeTag: 'en', themeMode: 'light'),
          ),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
      ],
    );
    addTearDown(() async {
      providers.dispose();
      await database.close();
    });

    Future<void> openPlanner() async {
      await tester.tap(find.byKey(const Key('open-planner-timeline')));
      await tester.pumpAndSettle();
    }

    Future<void> screenshot(String name) async {
      if (!capture) return;
      await tester.pump();
      await binding.takeScreenshot(name);
    }

    if (capture) await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: providers, child: const VaslApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-habits')));
    await tester.pumpAndSettle();
    await openPlanner();
    expect(find.text('No activities planned for this day.'), findsOneWidget);
    await screenshot('56-planner-empty');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await providers.read(plannerRepositoryProvider).create((
      title: 'Reading',
      categoryKey: 'learning',
      duration: const Duration(minutes: 20),
      start: PlannerFixedStart(
        date: DateTime.utc(2026, 12, 9),
        minuteOfDay: 480,
      ),
    ));
    await openPlanner();
    final reading = find.text('Reading');
    await tester.ensureVisible(reading);
    await tester.pumpAndSettle();
    final fajr = find.byKey(const Key('planner-interval-fajr'));
    for (final label in [
      'Reading',
      '08:00',
      '20 min',
      'Educational',
      'Current interval',
    ]) {
      expect(
        find.descendant(of: fajr, matching: find.text(label)),
        findsOneWidget,
      );
    }
    await screenshot('56-planner-populated');

    Future<void> press(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Finder key(String value) => find.byKey(Key(value));
    await press(reading);
    expect(find.text('08:00'), findsOneWidget);
    await screenshot('57-activity-details');
    await press(key('planner-edit-activity'));
    await screenshot('57-activity-editor');
    await tester.ensureVisible(key('activity-duration'));
    await tester.enterText(key('activity-duration'), '30');
    await press(key('activity-save'));
    expect(find.text('30 min'), findsOneWidget);
    await press(key('planner-complete-activity'));
    expect(find.text('Completed'), findsOneWidget);
    await press(key('planner-reopen-activity'));
    expect(find.text('Not completed'), findsOneWidget);
    await press(key('planner-remove-activity'));
    await press(key('planner-confirm-remove'));
    final empty = find.text('No activities planned for this day.');
    await tester.scrollUntilVisible(empty, -100);
    expect(empty, findsOneWidget);

    await press(key('planner-browse-dates'));
    expect(key('planner-month-grid'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    await screenshot('62-planner-month-grid');
    await press(
      find.byKey(ValueKey(('planner-month-day', DateTime.utc(2026, 12, 9)))),
    );
    final openingDate = key('planner-opening-date');
    expect(tester.widget<Text>(openingDate).data, contains('December 9'));
    final maghrib = key('planner-interval-maghrib');
    expect(
      find.descendant(of: maghrib, matching: find.text('17:01')),
      findsOneWidget,
    );
    expect(key('planner-active-interval'), findsNothing);
    await screenshot('62-planner-selected-day');
    await press(key('planner-return-today'));
    // The timeline keeps its scroll offset, so the header above Today may
    // not be built on a compact device until it is scrolled into view.
    await tester.scrollUntilVisible(openingDate, -100);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(openingDate).data, contains('December 8'));
    expect(
      find.descendant(of: maghrib, matching: find.text('17:00')),
      findsOneWidget,
    );

    await press(key('planner-quick-add-maghrib'));
    final quickTitle = key('planner-quick-title');
    await tester.enterText(quickTitle, 'Reading');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await screenshot('60-prayer-quick-entry-sheet');
    await press(key('planner-quick-details'));
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('12/8/2026'), findsOneWidget);
    expect(
      tester
          .widget<DropdownButtonFormField<PrayerTime>>(key('activity-prayer'))
          .initialValue,
      PrayerTime.maghrib,
    );
    await screenshot('60-prayer-quick-entry-editor');
    await press(find.text('Cancel'));
    await tester.scrollUntilVisible(empty, -100);
    expect(empty, findsOneWidget);
    final saved = await providers
        .read(plannerRepositoryProvider)
        .startingOnDates(DateTime.utc(2026, 12, 8), DateTime.utc(2026, 12, 10));
    expect(saved, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
