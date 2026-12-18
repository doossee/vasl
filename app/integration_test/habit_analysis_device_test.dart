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

import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('VASL_HABIT_SCREENSHOTS');
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  testWidgets('shows the empty week and recorded life-area durations', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final providers = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 5, 12)),
        prayerLocationRepositoryProvider.overrideWithValue(
          FakePrayerLocationRepository(cities: []),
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
    final semantics = tester.ensureSemantics();

    final planner = providers.read(plannerRepositoryProvider);
    final date = DateTime.utc(2026, 12, 4);

    Future<void> complete(String title, String category, int minutes) async {
      final activity = await planner.create((
        title: title,
        categoryKey: category,
        duration: Duration(minutes: minutes),
        start: PlannerFixedStart(date: date, minuteOfDay: 540),
      ));
      await planner.setCompletedStart(
        activity.id,
        DateTime.utc(2026, 12, 4, 9),
      );
    }

    Future<void> openAnalysis() async {
      await tester.tap(find.byKey(const Key('open-habit-analysis')));
      await tester.pumpAndSettle();
    }

    Future<void> screenshot(String name) async {
      if (!capture) return;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await binding.takeScreenshot(name);
    }

    if (capture) await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: providers, child: const VaslApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-habits')));
    await tester.pumpAndSettle();
    await openAnalysis();
    expect(find.text('Nov 28, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(
      find.text('No completed activity in these five areas.'),
      findsOneWidget,
    );
    expect(find.text('0 min'), findsNWidgets(5));
    await screenshot('habit-analysis-empty');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await complete('Reflection', 'spiritual', 14);
    await openAnalysis();
    expect(find.bySemanticsLabel('Spiritual, 14 min'), findsOneWidget);
    expect(find.text('0 min'), findsNWidgets(4));

    await tester.pageBack();
    await tester.pumpAndSettle();
    await complete('Walk', 'physical', 30);
    await complete('Visit', 'social', 20);
    await complete('Budget', 'financial', 10);
    await complete('Reading', 'learning', 25);
    await openAnalysis();

    for (final value in [
      'Physical, 30 min',
      'Social, 20 min',
      'Financial, 10 min',
      'Educational, 25 min',
      'Spiritual, 14 min',
    ]) {
      expect(find.bySemanticsLabel(value), findsOneWidget);
    }
    expect(
      find.text('No completed activity in these five areas.'),
      findsNothing,
    );
    await screenshot('habit-analysis-populated');
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
