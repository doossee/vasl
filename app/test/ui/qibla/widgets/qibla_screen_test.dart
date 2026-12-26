import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/services/compass/qibla.dart';
import 'package:vasl/domain/models/qibla.dart';
import 'package:vasl/ui/prayer/view_models/prayer_location_view_model.dart';
import 'package:vasl/ui/prayer/widgets/prayer_city_picker_screen.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_haptics.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_qibla.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show samarkand, tashkent;

class _CompassSession {
  final controller = StreamController<QiblaGuidance>();
  bool canceled = false;

  _CompassSession() {
    controller.onCancel = () {
      canceled = true;
    };
  }

  void emit(QiblaGuidance guidance) => controller.add(guidance);
}

class _ControlledQibla implements Qibla {
  final sessions = <_CompassSession>[];

  _CompassSession get current => sessions.last;

  @override
  Future<double?> loadBearing() async => null;

  @override
  Stream<QiblaGuidance> watchGuidance() {
    final session = _CompassSession();
    sessions.add(session);
    return session.controller.stream;
  }
}

class _ScriptedQibla implements Qibla {
  _ScriptedQibla(this.streams);

  final List<Stream<QiblaGuidance> Function()> streams;
  int calls = 0;

  @override
  Future<double?> loadBearing() async => null;

  @override
  Stream<QiblaGuidance> watchGuidance() {
    final index = calls < streams.length ? calls : streams.length - 1;
    calls++;
    return streams[index]();
  }
}

Future<ProviderContainer> _openQibla(
  WidgetTester tester, {
  required Qibla qibla,
  FakePrayerLocationRepository? location,
  FakeHaptics? haptics,
  String locale = 'en',
  String theme = 'light',
  bool selectCity = true,
}) async {
  final repository =
      location ?? FakePrayerLocationRepository(cities: [tashkent, samarkand]);
  if (selectCity && await repository.loadSelectedCity() == null) {
    await repository.selectCity(tashkent.id);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FakeClock(DateTime(2026, 12, 7, 12)).call,
        ),
        qiblaProvider.overrideWithValue(qibla),
        prayerLocationRepositoryProvider.overrideWithValue(repository),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(
            StoredSettings(localeTag: locale, themeMode: theme),
          ),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
        hapticsProvider.overrideWithValue(haptics ?? FakeHaptics()),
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
  return container;
}

void main() {
  testWidgets('shows the offline bearing when the phone has no compass', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await _openQibla(tester, qibla: FakeQibla(bearing: 89.82));

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Qibla')),
        findsOneWidget,
      );
      expect(find.text('Qibla bearing'), findsOneWidget);
      expect(find.text('89.82°'), findsOneWidget);
      expect(
        find.text(
          'Compass unavailable. The numeric bearing still shows the qibla '
          'direction.',
        ),
        findsOneWidget,
      );

      final compass = tester
          .getSemantics(find.byKey(const Key('qibla-compass')))
          .getSemanticsData();
      expect(compass.label, 'Qibla compass');
      expect(
        compass.value,
        'Compass unavailable. The numeric bearing still shows the qibla '
        'direction.',
      );

      final bearing = tester
          .getSemantics(find.byKey(const Key('qibla-bearing')))
          .getSemanticsData();
      expect(bearing.label, 'Qibla bearing');
      expect(bearing.value, '89.82°');
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'turns clockwise and counterclockwise and vibrates once per alignment',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final qibla = _ControlledQibla();
        final haptics = FakeHaptics();
        await _openQibla(tester, qibla: qibla, haptics: haptics);

        expect(find.text('Finding the qibla direction…'), findsOneWidget);
        expect(qibla.sessions, hasLength(1));

        qibla.current.emit(qiblaGuidance(0, heading: 353));
        await tester.pumpAndSettle();
        expect(find.text('Turn 7° clockwise'), findsOneWidget);
        expect(
          tester
              .getSemantics(find.byKey(const Key('qibla-compass')))
              .getSemanticsData()
              .value,
          'Turn 7° clockwise',
        );
        expect(haptics.events, isEmpty);

        qibla.current.emit(qiblaGuidance(0, heading: 7));
        await tester.pumpAndSettle();
        expect(find.text('Turn 7° counterclockwise'), findsOneWidget);
        expect(haptics.events, isEmpty);

        qibla.current.emit(qiblaGuidance(0, heading: 5));
        await tester.pumpAndSettle();
        expect(find.text('You are facing the qibla.'), findsOneWidget);
        expect(haptics.events, hasLength(1));

        qibla.current.emit(qiblaGuidance(0, heading: 4));
        await tester.pumpAndSettle();
        expect(find.text('You are facing the qibla.'), findsOneWidget);
        expect(haptics.events, hasLength(1));

        qibla.current.emit(qiblaGuidance(0, heading: 350));
        await tester.pumpAndSettle();
        expect(find.text('Turn 10° clockwise'), findsOneWidget);

        qibla.current.emit(qiblaGuidance(0, heading: 5));
        await tester.pumpAndSettle();
        expect(haptics.events, hasLength(2));
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('calibration keeps the bearing and explains figure-eight', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await _openQibla(
        tester,
        qibla: FakeQibla(bearing: 0, needsCalibration: true),
      );

      expect(find.text('0.00°'), findsOneWidget);
      expect(
        find.text(
          'Calibrate the compass: move the phone in a figure-eight motion.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .getSemantics(find.byKey(const Key('qibla-compass')))
            .getSemanticsData()
            .value,
        'Calibrate the compass: move the phone in a figure-eight motion.',
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('location unavailable offers city selection', (tester) async {
    await _openQibla(tester, qibla: FakeQibla(), selectCity: false);

    expect(
      find.text('Choose a city to calculate the qibla direction.'),
      findsOneWidget,
    );
    expect(find.text('Qibla bearing'), findsNothing);
    expect(find.text('Choose a city'), findsOneWidget);

    await tester.tap(find.byKey(const Key('qibla-choose-city')));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerCityPickerScreen), findsOneWidget);
  });

  testWidgets(
    'reopens guidance on city change and resume and cancels on leaving',
    (tester) async {
      final qibla = _ControlledQibla();
      final location = FakePrayerLocationRepository(
        cities: [tashkent, samarkand],
      );
      await location.selectCity(tashkent.id);
      final container = await _openQibla(
        tester,
        qibla: qibla,
        location: location,
      );

      expect(qibla.sessions, hasLength(1));
      final first = qibla.current;
      first.emit(qiblaGuidance(89.82));
      await tester.pumpAndSettle();
      expect(find.text('89.82°'), findsOneWidget);

      await container
          .read(prayerLocationViewModelProvider.notifier)
          .select(samarkand);
      await tester.pumpAndSettle();
      expect(qibla.sessions, hasLength(2));
      expect(first.canceled, isTrue);
      qibla.current.emit(qiblaGuidance(120.5));
      await tester.pumpAndSettle();
      expect(find.text('120.50°'), findsOneWidget);
      expect(find.text('89.82°'), findsNothing);
      final second = qibla.current;

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(qibla.sessions, hasLength(3));
      expect(second.canceled, isTrue);
      final third = qibla.current;
      third.emit(qiblaGuidance(120.5));
      await tester.pumpAndSettle();
      expect(find.text('120.50°'), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-0')));
      await tester.pumpAndSettle();
      expect(third.canceled, isTrue);
    },
  );

  testWidgets('shows load errors with retry and handles an empty stream', (
    tester,
  ) async {
    final scripted = _ScriptedQibla([
      () => Stream<QiblaGuidance>.error(StateError('compass failed')),
      () => Stream.value(qiblaGuidance(89.82)),
    ]);
    await _openQibla(tester, qibla: scripted);

    expect(find.text('Could not load the qibla direction.'), findsOneWidget);
    expect(find.text('Qibla bearing'), findsNothing);
    await tester.tap(find.byKey(const Key('qibla-retry')));
    await tester.pumpAndSettle();
    expect(scripted.calls, 2);
    expect(find.text('89.82°'), findsOneWidget);
    expect(find.text('Could not load the qibla direction.'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final empty = _ScriptedQibla([
      () => const Stream<QiblaGuidance>.empty(),
      () => Stream.value(qiblaGuidance(89.82)),
    ]);
    await _openQibla(tester, qibla: empty);
    expect(find.text('Could not load the qibla direction.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('qibla-retry')));
    await tester.pumpAndSettle();
    expect(find.text('89.82°'), findsOneWidget);
  });

  testWidgets('info dialog explains flat phone and interference', (
    tester,
  ) async {
    await _openQibla(tester, qibla: FakeQibla(bearing: 89.82));

    await tester.tap(find.byKey(const Key('qibla-info')));
    await tester.pumpAndSettle();
    expect(find.text('Qibla tips'), findsOneWidget);
    expect(find.text('Hold the phone flat, screen up.'), findsOneWidget);
    expect(
      find.text('Refresh the confirmed city if you are travelling.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Move away from metal and electronics to avoid magnetic interference.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('qibla-info-close')));
    await tester.pumpAndSettle();
    expect(find.text('Qibla tips'), findsNothing);
  });

  for (final (locale, title, status, bearing) in const [
    ('en', 'Qibla', 'Turn 7° clockwise', '0.00°'),
    ('ru', 'Кибла', 'Поверните на 7° по часовой стрелке', '0,00°'),
    ('uz', 'Qibla', 'Soat yo‘nalishi bo‘yicha 7° buring', '0,00°'),
    ('uz_Cyrl', 'Қибла', 'Соат йўналиши бўйича 7° буринг', '0,00°'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme renders at 320 x 568 with 2x text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await _openQibla(
          tester,
          qibla: FakeQibla(bearing: 0, heading: 353),
          locale: locale,
          theme: theme,
        );

        expect(
          find.descendant(of: find.byType(AppBar), matching: find.text(title)),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(find.text(bearing), 120);
        await tester.scrollUntilVisible(find.text(status), 120);
        expect(find.text(bearing), findsOneWidget);
        expect(find.text(status), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$locale $theme');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      });
    }
  }
}
