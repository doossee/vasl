import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/ui/history/widgets/history_screen.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_haptics.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

Future<FakeZikrRepository> _pumpApp(
  WidgetTester tester,
  FakeClock clock, {
  int taps = 0,
  StoredSettings stored = const StoredSettings(),
}) async {
  final repository = FakeZikrRepository();
  final round = await repository.startSession(zikrCatalog.first, clock.now);
  for (var i = 0; i < taps; i++) {
    await repository.addTap(round.id, clock.now, ZikrSource.screen);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(stored),
        ),
        zikrRepositoryProvider.overrideWithValue(repository),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        prayerLocationRepositoryProvider.overrideWithValue(
          FakePrayerLocationRepository(cities: []),
        ),
        prayerRepositoryProvider.overrideWithValue(
          FakePrayerRepository((_, _) => null),
        ),
        clockProvider.overrideWithValue(clock.call),
      ],
      child: const VaslApp(),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets("Home shows today's total and follows new touches", (
    tester,
  ) async {
    final clock = FakeClock(DateTime(2026, 11, 30, 12));
    final repository = await _pumpApp(tester, clock, taps: 5);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('zikr today'), findsOneWidget);

    final round = (await repository.openSession())!;
    await repository.addTap(round.id, clock.now, ZikrSource.screen);
    await tester.pumpAndSettle();

    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('with no touches Home shows 0', (tester) async {
    await _pumpApp(tester, FakeClock(DateTime(2026, 11, 30, 12)));

    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Home starts again from 0 at midnight without a restart', (
    tester,
  ) async {
    final clock = FakeClock(DateTime(2026, 11, 30, 23, 59, 59));
    await _pumpApp(tester, clock, taps: 5);
    expect(find.text('5'), findsOneWidget);

    clock.now = DateTime(2026, 12, 1, 0, 0, 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('the ring line reads "ring not connected"', (tester) async {
    await _pumpApp(tester, FakeClock(DateTime(2026, 11, 30, 12)));

    expect(find.text('ring not connected'), findsOneWidget);
  });

  testWidgets('History opens from Home', (tester) async {
    await _pumpApp(tester, FakeClock(DateTime(2026, 11, 30, 12)));

    await tester.tap(find.byKey(const Key('open-history')));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  for (final tag in ['uz', 'uz_Cyrl', 'ru', 'en']) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$tag, $theme: 320×568 at text scale 2.0 does not overflow', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(640, 1136);
        addTearDown(tester.view.reset);

        await _pumpApp(
          tester,
          FakeClock(DateTime(2026, 11, 30, 12)),
          taps: 99,
          stored: StoredSettings(themeMode: theme, localeTag: tag),
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('open-history')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
