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

import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('VASL_HABIT_SCREENSHOTS');
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!capture) return;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await binding.takeScreenshot(name);
  }

  testWidgets('Shows empty, populated and corrected habit consistency', (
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

    final planner = providers.read(plannerRecurrenceRepositoryProvider);
    await planner.create((
      activity: (
        title: 'Reading',
        categoryKey: 'spiritual',
        duration: const Duration(minutes: 14),
        start: PlannerFixedStart(
          date: DateTime.utc(2026, 12, 5),
          minuteOfDay: 540,
        ),
      ),
      repeat: PlannerRepeat.custom({DateTime.saturday}),
    ));

    if (capture) await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: providers, child: const VaslApp()),
    );
    await tester.pumpAndSettle();
    final entry = find.byKey(const Key('open-habits'));
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Longest streak, 0 days'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Completion, No scheduled days'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Active habits, 0'), findsOneWidget);
    expect(find.text('No habit history yet.'), findsOneWidget);
    expect(find.text('Reading'), findsNothing);
    expect(find.text('0%'), findsNothing);
    await screenshot(tester, 'habit-consistency-empty');

    await tester.pageBack();
    await tester.pumpAndSettle();
    final december1 = DateTime.utc(2026, 12, 1);
    final december3 = DateTime.utc(2026, 12, 3);
    final seriesId = await planner.create((
      activity: (
        title: 'Reflection',
        categoryKey: 'spiritual',
        duration: const Duration(minutes: 14),
        start: PlannerFixedStart(date: december1, minuteOfDay: 540),
      ),
      repeat: PlannerRepeat.custom({DateTime.tuesday, DateTime.thursday}),
    ));
    final analytics = providers.read(habitAnalyticsProvider);
    await analytics.setCompleted((seriesId: seriesId, date: december1), true);
    await analytics.setCompleted((seriesId: seriesId, date: december3), true);

    await tester.tap(entry);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Longest streak, 2 days'), findsOneWidget);
    expect(find.bySemanticsLabel('Completion, 100%'), findsOneWidget);
    expect(find.bySemanticsLabel('Active habits, 1'), findsOneWidget);
    expect(find.text('Reading'), findsNothing);
    expect(find.text('Last 60 closed days'), findsOneWidget);
    expect(find.text('90-day streak period'), findsOneWidget);
    expect(find.text('Sep 6, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label?.startsWith('Reflection, ') ?? false),
      ),
      findsNWidgets(60),
    );
    expect(
      find.bySemanticsLabel('Reflection, Tuesday, December 1, 2026, Completed'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Reflection, Wednesday, December 2, 2026, Unscheduled',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Reflection, Thursday, December 3, 2026, Completed',
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'habit-consistency-before');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await analytics.setCompleted((seriesId: seriesId, date: december3), false);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Longest streak, 1 day'), findsOneWidget);
    expect(find.bySemanticsLabel('Completion, 50%'), findsOneWidget);
    expect(find.bySemanticsLabel('Active habits, 1'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Reflection, Thursday, December 3, 2026, Missed'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Reflection, Tuesday, December 1, 2026, Completed'),
      findsOneWidget,
    );
    await screenshot(tester, 'habit-consistency-after');
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
