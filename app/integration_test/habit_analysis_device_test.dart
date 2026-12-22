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

  testWidgets('shows empty, first and comparable periods from SQLite', (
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

    Future<void> complete(
      String title,
      String category,
      int minutes, {
      DateTime? on,
    }) async {
      final day = on ?? date;
      final activity = await planner.create((
        title: title,
        categoryKey: category,
        duration: Duration(minutes: minutes),
        start: PlannerFixedStart(date: day, minuteOfDay: 540),
      ));
      await planner.setCompletedStart(
        activity.id,
        day.add(const Duration(hours: 9)),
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
    final addActivity = find.byKey(const Key('analytics-add-activity'));
    await tester.ensureVisible(addActivity);
    expect(
      find.bySemanticsLabel(RegExp('^Example only: A scheduled habit')),
      findsOneWidget,
    );
    await screenshot('habit-calendar-example');
    await openAnalysis();
    expect(find.text('Nov 28, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(
      find.text('No completed activity in these five areas.'),
      findsOneWidget,
    );
    expect(find.text('0 min'), findsNWidgets(5));
    await screenshot('habit-analysis-empty');

    await tester.ensureVisible(addActivity);
    await tester.tap(addActivity);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('activity-name')),
      'Reflection',
    );
    await tester.enterText(find.byKey(const Key('activity-time')), '09:00');
    await tester.enterText(find.byKey(const Key('activity-duration')), '14');
    final area = find.byKey(const Key('activity-area'));
    await tester.ensureVisible(area);
    await tester.tap(area);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spiritual').last);
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('activity-save'));
    await tester.ensureVisible(save);
    await screenshot('habit-add-activity');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Analysis'), findsOneWidget);
    final saved = (await planner.startingOnDates(
      DateTime.utc(2026, 12, 5),
      DateTime.utc(2026, 12, 6),
    )).single;
    expect(saved.draft.title, 'Reflection');
    expect(saved.draft.categoryKey, 'spiritual');
    expect(saved.draft.duration, const Duration(minutes: 14));
    expect((saved.draft.start as PlannerFixedStart).minuteOfDay, 540);
    expect(saved.completedStart, isNull);
    ScaffoldMessenger.of(tester.element(find.text('Analysis')))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    await complete('Reflection', 'spiritual', 14);
    await openAnalysis();
    expect(find.text('Completed activities: 1'), findsOneWidget);
    expect(find.text('Daily average: 2 min'), findsOneWidget);
    expect(find.text('No records in the previous period.'), findsOneWidget);
    await screenshot('habit-period-first-week');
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

    await tester.pageBack();
    await tester.pumpAndSettle();
    final previousDay = DateTime.utc(2026, 11, 26);
    await complete('Earlier reflection', 'spiritual', 7, on: previousDay);
    await complete('Earlier walk', 'physical', 60, on: previousDay);
    await openAnalysis();
    expect(find.text('Total duration: 99 min'), findsOneWidget);
    expect(find.text('Nov 21, 2026 – Nov 27, 2026'), findsOneWidget);
    expect(find.text('Total duration: 67 min'), findsOneWidget);
    await screenshot('habit-period-comparison');
    await tester.scrollUntilVisible(find.text('Physical'), 160);
    expect(find.text('Change: +7 min'), findsOneWidget);
    expect(find.text('Change: -30 min'), findsOneWidget);
    await screenshot('habit-period-area-changes');

    await tester.scrollUntilVisible(find.text('30 days'), -160);
    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(find.text('Nov 5, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(find.text('Total duration: 166 min'), findsOneWidget);
    await tester.tap(find.text('90 days'));
    await tester.pumpAndSettle();
    expect(find.text('Sep 6, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(find.text('Daily average: 1.84 min'), findsOneWidget);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
