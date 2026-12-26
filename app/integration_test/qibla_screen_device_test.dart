import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/services/compass/qibla.dart';
import 'package:vasl/domain/models/qibla.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

import '../test/data/repositories/prayer_location_repository_contract.dart'
    show tashkent;
import '../testing/fakes/fake_clock.dart';
import '../testing/fakes/fake_haptics.dart';
import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

class _DeviceQibla implements Qibla {
  StreamController<QiblaGuidance>? _controller;

  @override
  Future<double?> loadBearing() async => null;

  @override
  Stream<QiblaGuidance> watchGuidance() {
    final controller = StreamController<QiblaGuidance>();
    _controller = controller;
    controller.onCancel = () {
      if (identical(_controller, controller)) _controller = null;
    };
    return controller.stream;
  }

  void emit(QiblaGuidance guidance) {
    final controller = _controller;
    if (controller != null && !controller.isClosed) controller.add(guidance);
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('VASL_QIBLA_SCREENSHOTS');
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  testWidgets('Android shows offline qibla states and captures screenshots', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 7, 12);
    final location = FakePrayerLocationRepository(cities: [tashkent]);
    await location.selectCity(tashkent.id);
    final qibla = _DeviceQibla();

    Future<void> screenshot(String name) async {
      if (!capture) return;
      await tester.pump();
      await binding.takeScreenshot(name);
    }

    if (capture) await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(FakeClock(now).call),
          qiblaProvider.overrideWithValue(qibla),
          prayerLocationRepositoryProvider.overrideWithValue(location),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(
              const StoredSettings(localeTag: 'en', themeMode: 'light'),
            ),
          ),
          zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
          hapticsProvider.overrideWithValue(FakeHaptics()),
        ],
        child: const VaslApp(),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(VaslApp)),
    );
    await container.read(appSettingsProvider.notifier).loaded;
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-3')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Qibla')),
      findsOneWidget,
    );
    expect(find.text('Finding the qibla direction…'), findsOneWidget);

    qibla.emit(qiblaGuidance(89.82, heading: 80));
    await tester.pumpAndSettle();
    expect(find.text('89.82°'), findsOneWidget);
    expect(find.text('Turn 10° clockwise'), findsOneWidget);
    await screenshot('63-qibla-turning');

    qibla.emit(qiblaGuidance(89.82, heading: 87));
    await tester.pumpAndSettle();
    expect(find.text('You are facing the qibla.'), findsOneWidget);
    await screenshot('63-qibla-aligned');

    qibla.emit(qiblaGuidance(89.82, needsCalibration: true));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Calibrate the compass: move the phone in a figure-eight motion.',
      ),
      findsOneWidget,
    );
    await screenshot('63-qibla-calibration');

    qibla.emit(qiblaGuidance(89.82));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Compass unavailable. The numeric bearing still shows the qibla '
        'direction.',
      ),
      findsOneWidget,
    );
    await screenshot('63-qibla-heading-unavailable');

    await tester.tap(find.byKey(const Key('qibla-info')));
    await tester.pumpAndSettle();
    expect(find.text('Qibla tips'), findsOneWidget);
    await screenshot('63-qibla-tips');
    await tester.tap(find.byKey(const Key('qibla-info-close')));
    await tester.pumpAndSettle();

    qibla.emit(qiblaGuidance(null));
    await tester.pumpAndSettle();
    expect(
      find.text('Choose a city to calculate the qibla direction.'),
      findsOneWidget,
    );
    await screenshot('63-qibla-location-unavailable');

    await container
        .read(appSettingsProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    qibla.emit(qiblaGuidance(89.82, heading: 87));
    await tester.pumpAndSettle();
    expect(find.text('You are facing the qibla.'), findsOneWidget);
    await screenshot('63-qibla-aligned-dark');
  });
}
