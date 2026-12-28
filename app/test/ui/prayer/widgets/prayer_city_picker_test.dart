import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_city.dart';

import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show samarkand, tashkent;

final _settingsTab = find.byKey(const Key('tab-4'));
final _citySetting = find.byKey(const Key('prayer-city-setting'));
final _search = find.byType(TextField);
final _useLocation = find.text('Use my location');
final _confirm = find.text('Use this city');
final _suggestion = find.byType(AlertDialog);

class _LocationRepository extends FakePrayerLocationRepository {
  _LocationRepository({
    super.access,
    super.accessAfterRequest,
    PrayerCity? deviceAt,
    super.cities = const [tashkent, samarkand],
  }) : super(
         devicePosition: deviceAt == null
             ? null
             : (latitude: deviceAt.latitude, longitude: deviceAt.longitude),
       );

  int permissionRequests = 0;
  int checks = 0;
  Completer<PrayerLocationCheck>? nextCheck;
  bool failSearch = false;
  bool failSave = false;

  @override
  Future<PrayerLocationAccess> requestForegroundPermission() {
    permissionRequests++;
    return super.requestForegroundPermission();
  }

  @override
  Future<PrayerLocationCheck> checkForTravel() {
    checks++;
    final pending = nextCheck;
    nextCheck = null;
    return pending?.future ?? super.checkForTravel();
  }

  @override
  Future<List<PrayerCity>> searchCities(String query) async {
    if (failSearch) throw StateError('Search unavailable');
    return super.searchCities(query);
  }

  @override
  Future<void> selectCity(int cityId) async {
    if (failSave) throw StateError('Save unavailable');
    await super.selectCity(cityId);
  }
}

Future<void> _openApp(
  WidgetTester tester,
  _LocationRepository repository, {
  StoredSettings settings = const StoredSettings(localeTag: 'en'),
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prayerLocationRepositoryProvider.overrideWithValue(repository),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(settings),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
      ],
      child: const VaslApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(_settingsTab);
  await tester.pumpAndSettle();
}

Future<void> _openPicker(WidgetTester tester) async {
  await _openSettings(tester);
  await tester.ensureVisible(_citySetting);
  await tester.tap(_citySetting);
  await tester.pumpAndSettle();
}

Future<void> _searchFor(WidgetTester tester, String query) async {
  await tester.enterText(_search, query);
  await tester.pumpAndSettle();
}

List<PrayerCity> _manyCities(int count) => [
  for (var index = 0; index < count; index++)
    (
      id: index + 1,
      name: 'City ${index.toString().padLeft(4, '0')}',
      countryCode: 'UZ',
      administrativeCode: '13',
      latitude: 41.0,
      longitude: 69.0,
      timeZoneId: 'Asia/Tashkent',
    ),
];

int _listedCityCount(WidgetTester tester) => tester
    .widget<SliverList>(find.byType(SliverList))
    .delegate
    .estimatedChildCount!;

void main() {
  testWidgets('opening the picker auto-loads the full city list', (
    tester,
  ) async {
    final repository = _LocationRepository();

    await _openApp(tester, repository);
    await _openPicker(tester);

    expect(find.text('Tashkent'), findsOneWidget);
    expect(find.text('Samarkand'), findsOneWidget);
    expect(find.text('No cities found.'), findsNothing);
  });

  testWidgets('Uzbekistan cities appear before other countries', (
    tester,
  ) async {
    const foreign = (
      id: 3,
      name: 'A Coruña',
      countryCode: 'ES',
      administrativeCode: '58',
      latitude: 43.37,
      longitude: -8.4,
      timeZoneId: 'Europe/Madrid',
    );
    final repository = _LocationRepository(cities: [foreign, tashkent]);

    await _openApp(tester, repository);
    await _openPicker(tester);

    expect(
      tester.getTopLeft(find.text('Tashkent')).dy,
      lessThan(tester.getTopLeft(find.text('A Coruña')).dy),
    );
  });

  testWidgets('the city list loads in pages of 500 while scrolling', (
    tester,
  ) async {
    final repository = _LocationRepository(cities: _manyCities(1001));

    await _openApp(tester, repository);
    await _openPicker(tester);
    expect(_listedCityCount(tester), 500);

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(_listedCityCount(tester), 1000);

    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(_listedCityCount(tester), 1001);
  });

  testWidgets('opening the picker automatically requests location access', (
    tester,
  ) async {
    final repository = _LocationRepository(
      accessAfterRequest: PrayerLocationAccess.available,
      deviceAt: tashkent,
    );
    await _openApp(tester, repository);
    expect(repository.permissionRequests, 0);

    await _openPicker(tester);

    expect(repository.permissionRequests, 1);
    expect(find.text('Use Tashkent for prayer times?'), findsOneWidget);
    await tester.tap(_confirm);
    await tester.pumpAndSettle();
    expect(await repository.loadSelectedCity(), tashkent);
  });

  testWidgets(
    'a permission request queued behind startup still opens device settings',
    (tester) async {
      final repository = _LocationRepository(
        access: PrayerLocationAccess.disabled,
        deviceAt: tashkent,
      );
      final pendingStartup = Completer<PrayerLocationCheck>();
      repository.nextCheck = pendingStartup;

      await _openApp(tester, repository);
      expect(repository.checks, 1);
      await _openSettings(tester);
      await tester.ensureVisible(_citySetting);
      await tester.tap(_citySetting);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Prayer city'), findsOneWidget);
      expect(repository.permissionRequests, 0);
      expect(repository.settingsOpens, 0);

      pendingStartup.complete((
        access: PrayerLocationAccess.disabled,
        suggestedCity: null,
      ));
      await tester.pumpAndSettle();

      expect(repository.permissionRequests, 1);
      expect(repository.settingsOpens, 1);
    },
  );

  testWidgets('matching city names and time zones show different regions', (
    tester,
  ) async {
    const PrayerCity illinois = (
      id: 4250542,
      name: 'Springfield',
      countryCode: 'US',
      administrativeCode: 'IL',
      latitude: 39.80172,
      longitude: -89.64371,
      timeZoneId: 'America/Chicago',
    );
    const PrayerCity missouri = (
      id: 4409896,
      name: 'Springfield',
      countryCode: 'US',
      administrativeCode: 'MO',
      latitude: 37.21533,
      longitude: -93.29824,
      timeZoneId: 'America/Chicago',
    );
    final repository = _LocationRepository(cities: [illinois, missouri]);

    await _openApp(tester, repository);
    await _openPicker(tester);
    await _searchFor(tester, 'Springfield');

    expect(find.widgetWithText(ListTile, 'Springfield'), findsNWidgets(2));
    expect(find.text('US-IL · America/Chicago'), findsOneWidget);
    await tester.tap(find.text('US-MO · America/Chicago'));
    await tester.pumpAndSettle();
    expect(await repository.loadSelectedCity(), missouri);
  });

  testWidgets(
    'resuming during an explicit location fix rechecks after it ends',
    (tester) async {
      final repository = _LocationRepository(
        accessAfterRequest: PrayerLocationAccess.available,
        deviceAt: samarkand,
      );
      await repository.selectCity(tashkent.id);
      await _openApp(tester, repository);
      await _openPicker(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      final pendingFix = Completer<PrayerLocationCheck>();
      repository.nextCheck = pendingFix;
      await tester.tap(_useLocation);
      await tester.pump();
      expect(repository.checks, 3);

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      pendingFix.complete((
        access: PrayerLocationAccess.available,
        suggestedCity: null,
      ));
      await tester.pumpAndSettle();

      expect(repository.permissionRequests, 2);
      expect(repository.checks, 4);
      expect(find.text('Use Samarkand for prayer times?'), findsOneWidget);
      expect(await repository.loadSelectedCity(), tashkent);
    },
  );
  testWidgets(
    'denied on startup still allows offline tash search and restore',
    (tester) async {
      final repository = _LocationRepository();
      await _openApp(tester, repository);
      expect(repository.checks, 1);
      expect(repository.permissionRequests, 0);
      await _openPicker(tester);
      expect(repository.permissionRequests, 1);
      expect(
        find.text('Location access is off. You can search by city.'),
        findsOneWidget,
      );

      await _searchFor(tester, 'tash');
      await tester.tap(find.text('Tashkent'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: _citySetting, matching: find.text('Tashkent')),
        findsOneWidget,
      );
      expect(
        (await repository.loadSelectedCity())?.timeZoneId,
        'Asia/Tashkent',
      );

      await _openApp(tester, repository);
      await _openSettings(tester);
      expect(
        find.descendant(of: _citySetting, matching: find.text('Tashkent')),
        findsOneWidget,
      );
      expect(repository.permissionRequests, 1);
    },
  );

  for (final (access, message) in [
    (
      PrayerLocationAccess.disabled,
      'Turn on device location or search by city.',
    ),
    (
      PrayerLocationAccess.deniedPermanently,
      'Allow location in system settings or search by city.',
    ),
  ]) {
    testWidgets('${access.name} keeps manual city search available', (
      tester,
    ) async {
      final repository = _LocationRepository(
        access: access,
        deviceAt: tashkent,
      );
      await _openApp(tester, repository);
      expect(_suggestion, findsNothing);
      await _openPicker(tester);
      expect(repository.permissionRequests, 1);
      expect(
        repository.settingsOpens,
        access == PrayerLocationAccess.disabled ? 1 : 0,
      );
      expect(find.text(message), findsOneWidget);
      await _searchFor(tester, 'tash');
      expect(find.text('Tashkent'), findsOneWidget);
    });
  }

  testWidgets(
    'returning from device location settings requests permission again',
    (tester) async {
      final repository = _LocationRepository(
        access: PrayerLocationAccess.disabled,
        accessAfterRequest: PrayerLocationAccess.available,
        deviceAt: tashkent,
      );
      await _openApp(tester, repository);
      await _openPicker(tester);
      expect(repository.permissionRequests, 1);
      expect(repository.settingsOpens, 1);

      repository.access = PrayerLocationAccess.denied;
      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(repository.permissionRequests, 2);
      expect(repository.settingsOpens, 1);
      expect(find.text('Use Tashkent for prayer times?'), findsOneWidget);
    },
  );

  testWidgets('the location action retries after automatic permission denial', (
    tester,
  ) async {
    final repository = _LocationRepository(deviceAt: tashkent);
    await _openApp(tester, repository);
    await _openPicker(tester);
    expect(repository.permissionRequests, 1);
    expect(find.text('Use Tashkent for prayer times?'), findsNothing);

    repository.accessAfterRequest = PrayerLocationAccess.available;
    await tester.tap(_useLocation);
    await tester.pumpAndSettle();

    expect(repository.permissionRequests, 2);
    expect(find.text('Use Tashkent for prayer times?'), findsOneWidget);
    expect(await repository.loadSelectedCity(), isNull);
    await tester.tap(_confirm);
    await tester.pumpAndSettle();
    expect(await repository.loadSelectedCity(), tashkent);
  });

  testWidgets(
    'the location action rechecks permission after returning from settings',
    (tester) async {
      final repository = _LocationRepository(
        access: PrayerLocationAccess.disabled,
        accessAfterRequest: PrayerLocationAccess.available,
        deviceAt: tashkent,
      );
      await _openApp(tester, repository);
      await _openPicker(tester);
      expect(repository.permissionRequests, 1);
      expect(repository.settingsOpens, 1);

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(repository.permissionRequests, 2);
      expect(repository.settingsOpens, 1);

      await tester.tap(_useLocation);
      await tester.pumpAndSettle();
      expect(repository.permissionRequests, 3);
      expect(repository.settingsOpens, 2);

      repository.access = PrayerLocationAccess.denied;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(repository.permissionRequests, 4);
      expect(repository.settingsOpens, 2);
      expect(find.text('Use Tashkent for prayer times?'), findsOneWidget);
    },
  );

  for (final confirm in [false, true]) {
    testWidgets(
      'foreground Samarkand suggestion can be ${confirm ? 'confirmed' : 'cancelled'}',
      (tester) async {
        final repository = _LocationRepository(
          access: PrayerLocationAccess.available,
          deviceAt: tashkent,
        );
        await repository.selectCity(tashkent.id);
        await _openApp(tester, repository);
        expect(_suggestion, findsNothing);

        repository.devicePosition = (
          latitude: samarkand.latitude,
          longitude: samarkand.longitude,
        );
        final binding = tester.binding;
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(find.text('Use Samarkand for prayer times?'), findsOneWidget);
        expect(await repository.loadSelectedCity(), tashkent);
        await tester.tap(confirm ? _confirm : find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(_suggestion, findsNothing);
        expect(
          await repository.loadSelectedCity(),
          confirm ? samarkand : tashkent,
        );

        repository.devicePosition = null;
        await _openApp(tester, repository);
        await _openSettings(tester);
        expect(_suggestion, findsNothing);
        expect(
          find.descendant(
            of: _citySetting,
            matching: find.text(confirm ? 'Samarkand' : 'Tashkent'),
          ),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('startup offers Tashkent without selecting it', (tester) async {
    final repository = _LocationRepository(
      access: PrayerLocationAccess.available,
      deviceAt: tashkent,
    );
    await _openApp(tester, repository);
    expect(find.text('Use Tashkent for prayer times?'), findsOneWidget);
    expect(await repository.loadSelectedCity(), isNull);
  });

  testWidgets('Samarkand is not suggested when Samarkand is saved', (
    tester,
  ) async {
    final repository = _LocationRepository(
      access: PrayerLocationAccess.available,
      deviceAt: samarkand,
    );
    await repository.selectCity(samarkand.id);
    await _openApp(tester, repository);
    expect(repository.checks, 1);
    expect(_suggestion, findsNothing);
  });

  testWidgets('empty and failed searches stay editable', (tester) async {
    final repository = _LocationRepository();
    await _openApp(tester, repository);
    await _openPicker(tester);
    await _searchFor(tester, 'no-match');
    expect(find.text('No cities found.'), findsOneWidget);

    repository.failSearch = true;
    await _searchFor(tester, 'tash');
    expect(find.text('Could not search for cities.'), findsOneWidget);

    repository.failSearch = false;
    await _searchFor(tester, 'tashk');
    expect(find.text('Tashkent'), findsOneWidget);
  });

  testWidgets('a failed confirmation keeps Tashkent and allows retry', (
    tester,
  ) async {
    final repository = _LocationRepository(
      access: PrayerLocationAccess.available,
      deviceAt: samarkand,
    );
    await repository.selectCity(tashkent.id);
    repository.failSave = true;
    await _openApp(tester, repository);

    await tester.tap(_confirm);
    await tester.pumpAndSettle();
    expect(find.text('Could not save the prayer city.'), findsOneWidget);
    expect(await repository.loadSelectedCity(), tashkent);

    repository.failSave = false;
    await tester.tap(_confirm);
    await tester.pumpAndSettle();
    expect(_suggestion, findsNothing);
    expect(await repository.loadSelectedCity(), samarkand);
  });

  for (final (tag, searchLabel) in [
    ('en', 'Search cities'),
    ('ru', 'Поиск города'),
    ('uz', 'Shahar qidirish'),
    ('uz_Cyrl', 'Шаҳар қидириш'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets(
        '$tag $theme keeps search labeled at 320×568, text scale 2.0',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(320, 568);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          final semantics = tester.ensureSemantics();

          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await _openApp(
            tester,
            _LocationRepository(),
            settings: StoredSettings(localeTag: tag, themeMode: theme),
          );
          await _openPicker(tester);
          expect(find.bySemanticsLabel(searchLabel), findsOneWidget);
          await _searchFor(tester, 'tash');
          await tester.scrollUntilVisible(
            find.text('Tashkent'),
            100,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.bySemanticsLabel(RegExp('Tashkent')), findsWidgets);
          semantics.dispose();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
