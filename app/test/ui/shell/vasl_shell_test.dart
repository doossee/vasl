import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';
import 'package:vasl/ui/prayer/widgets/prayer_timetable_screen.dart';
import 'package:vasl/ui/settings/widgets/settings_screen.dart';
import 'package:vasl/ui/shell/vasl_shell.dart';
import 'package:vasl/ui/shell/vasl_tab_bar.dart';
import 'package:vasl/ui/zikr/widgets/zikr_row.dart';
import 'package:vasl/ui/zikr/widgets/zikr_tab.dart';

import '../../../testing/fakes/fake_clock.dart';
import '../../../testing/fakes/fake_haptics.dart';
import '../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../testing/fakes/fake_prayer_repository.dart';
import '../../../testing/fakes/fake_prayer_widget_launch.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fake_zikr_repository.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  FakePrayerWidgetLaunches? launches,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        prayerLocationRepositoryProvider.overrideWithValue(
          FakePrayerLocationRepository(cities: []),
        ),
        prayerRepositoryProvider.overrideWithValue(
          FakePrayerRepository((_, _) => null),
        ),
        if (launches != null)
          prayerWidgetLaunchesProvider.overrideWithValue(launches),
        clockProvider.overrideWithValue(
          FakeClock(DateTime(2026, 11, 30, 12)).call,
        ),
      ],
      child: const VaslApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the five available tabs', (tester) async {
    await _pumpApp(tester);

    final labels = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(VaslTabBar),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data);

    expect(labels, ['Home', 'Zikr', 'Prayer', 'Qibla', 'Settings']);
  });

  testWidgets('tabs are at least 48 high and the selected one is announced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('tab-1')));
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      final tab = find.byKey(Key('tab-$i'));
      expect(tester.getSize(tab).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(tab).flagsCollection.isSelected.toBoolOrNull(),
        i == 1,
      );
    }
    semantics.dispose();
  });

  testWidgets('each tab opens its screen', (tester) async {
    await _pumpApp(tester);
    expect(find.text('vasl'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ZikrTab), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-4')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('a normal build lists the approved sequences', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('tab-1')));
    await tester.pumpAndSettle();

    for (final sequence in zikrCatalog) {
      final row = find.byKey(Key('zikr-${sequence.id}'));
      await tester.scrollUntilVisible(row, 100);
      expect(row, findsOneWidget);
    }
    await tester.scrollUntilVisible(find.byKey(const Key('zikr-new')), 100);
    expect(find.byKey(const Key('zikr-new')), findsOneWidget);
    expect(find.byType(ZikrRow), findsNWidgets(3));
  });

  testWidgets('a widget tap opens the Prayer tab in the running app', (
    tester,
  ) async {
    final launches = FakePrayerWidgetLaunches();
    addTearDown(launches.dispose);
    await _pumpApp(tester, launches: launches);
    await tester.tap(find.byKey(const Key('tab-4')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    launches.emit(PrayerWidgetDestination.timetable);
    await tester.pumpAndSettle();

    expect(find.byType(PrayerTimetableScreen), findsOneWidget);
    expect(tester.widget<VaslTabBar>(find.byType(VaslTabBar)).selectedIndex, 2);
  });

  testWidgets('a widget launch opens the Prayer tab on start', (tester) async {
    final launches = FakePrayerWidgetLaunches(
      initial: PrayerWidgetDestination.timetable,
    );
    addTearDown(launches.dispose);
    await _pumpApp(tester, launches: launches);

    expect(find.byType(PrayerTimetableScreen), findsOneWidget);
    expect(tester.widget<VaslTabBar>(find.byType(VaslTabBar)).selectedIndex, 2);
  });

  testWidgets('a widget tap closes a pushed screen before opening Prayer', (
    tester,
  ) async {
    final launches = FakePrayerWidgetLaunches();
    addTearDown(launches.dispose);
    await _pumpApp(tester, launches: launches);
    unawaited(
      Navigator.of(tester.element(find.byType(VaslShell))).push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('pushed'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);

    launches.emit(PrayerWidgetDestination.timetable);
    await tester.pumpAndSettle();

    expect(find.text('pushed'), findsNothing);
    expect(find.byType(PrayerTimetableScreen), findsOneWidget);
    expect(tester.widget<VaslTabBar>(find.byType(VaslTabBar)).selectedIndex, 2);
  });
}
