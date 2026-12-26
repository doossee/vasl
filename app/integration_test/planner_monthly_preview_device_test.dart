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
import 'package:vasl/domain/models/planner_recurrence.dart';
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

  testWidgets('Android previews monthly and custom repeat schedules', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 8, 10);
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

    await providers.read(plannerRecurrenceRepositoryProvider).create((
      activity: (
        title: 'Reading',
        categoryKey: 'learning',
        duration: const Duration(minutes: 20),
        start: PlannerFixedStart(
          date: DateTime.utc(2026, 12, 8),
          minuteOfDay: 9 * 60,
        ),
      ),
      repeat: PlannerRepeat.monthly,
    ));

    Future<void> screenshot(String name) async {
      if (!capture) return;
      await tester.pump();
      await binding.takeScreenshot(name);
    }

    Future<void> press(Finder finder) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    if (capture) await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: providers, child: const VaslApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-habits')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-planner-timeline')));
    await tester.pumpAndSettle();

    await press(find.text('Reading'));
    await press(find.byKey(const Key('planner-edit-occurrence-future')));
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('activity-repeat-monthly')))
          .selected,
      isTrue,
    );
    await tester.ensureVisible(find.text('Schedule preview'));
    await tester.pumpAndSettle();
    expect(
      find.text('Next occurrence: Tuesday, December 8, 2026'),
      findsOneWidget,
    );
    expect(find.text('1 occurrence this month'), findsOneWidget);
    expect(find.text('20 minutes each'), findsOneWidget);
    await screenshot('61-monthly-preview');

    await press(find.byKey(const Key('activity-repeat-custom')));
    await press(find.byKey(const Key('activity-weekday-2')));
    await press(find.byKey(const Key('activity-weekday-4')));
    await tester.ensureVisible(find.text('Schedule preview'));
    await tester.pumpAndSettle();
    expect(
      find.text('Next occurrence: Tuesday, December 8, 2026'),
      findsOneWidget,
    );
    expect(find.text('8 occurrences this month'), findsOneWidget);
    expect(find.text('20 minutes each'), findsOneWidget);
    await screenshot('61-custom-preview');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
