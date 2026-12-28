import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/data/repositories/prayer_location_repository_local.dart';
import 'package:vasl/data/services/location/foreground_location.dart';
import 'package:vasl/domain/catalog/prayer_city_catalog.dart';

import 'prayer_location_repository_contract.dart';

void main() {
  final catalog = PrayerCityCatalog([tashkent, samarkand]);

  runPrayerLocationRepositoryContract(({required access, deviceAt}) async {
    return LocalPrayerLocationRepository(
      loadCatalog: () async => catalog,
      preferences: _TestPreferences({}),
      location: _TestLocation(
        access,
        deviceAt == null
            ? null
            : (latitude: deviceAt.latitude, longitude: deviceAt.longitude),
      ),
    );
  });

  test(
    'cancelling survives reopening and confirming stores only the city ID',
    () async {
      final storage = <String, int>{};
      final location = _TestLocation(PrayerLocationAccess.available, (
        latitude: samarkand.latitude,
        longitude: samarkand.longitude,
      ));
      LocalPrayerLocationRepository open() => LocalPrayerLocationRepository(
        loadCatalog: () async => catalog,
        preferences: _TestPreferences(storage),
        location: location,
      );
      final initial = open();
      await initial.selectCity(tashkent.id);

      expect((await initial.checkForTravel()).suggestedCity, samarkand);
      final afterCancel = open();
      expect(await afterCancel.loadSelectedCity(), tashkent);
      expect(storage, {'settings.prayerCityId': 1512569});
      await afterCancel.selectCity(samarkand.id);

      expect(await open().loadSelectedCity(), samarkand);
      expect(storage, {'settings.prayerCityId': 1216265});
    },
  );

  test('opening with denied access does not prompt or read a fix', () async {
    final location = _TestLocation(PrayerLocationAccess.denied, null);
    final repository = LocalPrayerLocationRepository(
      loadCatalog: () async => catalog,
      preferences: _TestPreferences({}),
      location: location,
    );

    expect(
      (await repository.checkForTravel()).access,
      PrayerLocationAccess.denied,
    );
    expect(location.positionReads, 0);
    expect(location.requests, 0);

    await repository.requestForegroundPermission();
    expect(location.requests, 1);
  });

  test(
    'opening location settings is delegated to the device adapter',
    () async {
      final location = _TestLocation(PrayerLocationAccess.disabled, null);
      final repository = LocalPrayerLocationRepository(
        loadCatalog: () async => catalog,
        preferences: _TestPreferences({}),
        location: location,
      );

      await repository.openLocationSettings();

      expect(location.settingsOpens, 1);
    },
  );

  test(
    'a failed selection write surfaces and retains the previous ID',
    () async {
      final preferences = _TestPreferences({
        'settings.prayerCityId': tashkent.id,
      }, failWrites: true);
      final repository = LocalPrayerLocationRepository(
        loadCatalog: () async => catalog,
        preferences: preferences,
        location: _TestLocation(PrayerLocationAccess.denied, null),
      );

      await expectLater(repository.selectCity(samarkand.id), throwsStateError);

      expect(await repository.loadSelectedCity(), tashkent);
    },
  );

  test('a retired city is exposed as no selection', () async {
    final repository = LocalPrayerLocationRepository(
      loadCatalog: () async => catalog,
      preferences: _TestPreferences({'settings.prayerCityId': -1}),
      location: _TestLocation(PrayerLocationAccess.denied, null),
    );

    expect(await repository.loadSelectedCity(), isNull);
  });
}

class _TestPreferences implements SharedPreferencesAsync {
  _TestPreferences(this.values, {this.failWrites = false});

  final Map<String, int> values;
  final bool failWrites;

  @override
  Future<int?> getInt(String key) async => values[key];

  @override
  Future<void> setInt(String key, int value) async {
    if (failWrites) throw StateError('Preferences write failed');
    values[key] = value;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestLocation implements ForegroundLocation {
  _TestLocation(this.access, this.fix);

  final PrayerLocationAccess access;
  final DevicePosition? fix;
  int positionReads = 0;
  int requests = 0;
  int settingsOpens = 0;

  @override
  Future<PrayerLocationAccess> checkAccess() async => access;

  @override
  Future<PrayerLocationAccess> requestPermission() async {
    requests++;
    return access;
  }

  @override
  Future<DevicePosition?> currentPosition() async {
    positionReads++;
    return fix;
  }

  @override
  Future<void> openLocationSettings() async {
    settingsOpens++;
  }
}
