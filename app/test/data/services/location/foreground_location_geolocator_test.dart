import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/data/services/location/foreground_location_geolocator.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUp(
    () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
  );

  test(
    'normalizes OS statuses and prompts only through the explicit call',
    () async {
      var enabled = true;
      var permission = LocationPermission.denied;
      var requests = 0;
      final adapter = GeolocatorForegroundLocation(
        isServiceEnabled: () async => enabled,
        checkPermission: () async => permission,
        requestPermission: () async {
          requests++;
          return LocationPermission.deniedForever;
        },
      );

      expect(await adapter.checkAccess(), PrayerLocationAccess.denied);
      expect(requests, 0);
      expect(
        await adapter.requestPermission(),
        PrayerLocationAccess.deniedPermanently,
      );
      expect(
        await adapter.checkAccess(),
        PrayerLocationAccess.deniedPermanently,
      );
      expect(
        await adapter.requestPermission(),
        PrayerLocationAccess.deniedPermanently,
      );
      expect(requests, 1);

      permission = LocationPermission.whileInUse;
      expect(await adapter.checkAccess(), PrayerLocationAccess.available);

      enabled = false;
      expect(await adapter.checkAccess(), PrayerLocationAccess.disabled);
      expect(await adapter.requestPermission(), PrayerLocationAccess.disabled);
      expect(requests, 1);
    },
  );

  test(
    'returns a current fix and does not start a read in background',
    () async {
      var reads = 0;
      final adapter = GeolocatorForegroundLocation(
        getPosition: () async {
          reads++;
          return _position();
        },
      );

      expect(await adapter.currentPosition(), (
        latitude: 41.26465,
        longitude: 69.21627,
      ));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(await adapter.currentPosition(), isNull);
      expect(reads, 1);
    },
  );

  test(
    'discards a fix if the app paused and resumed during the read',
    () async {
      final fix = Completer<Position>();
      final adapter = GeolocatorForegroundLocation(
        getPosition: () => fix.future,
      );

      final result = adapter.currentPosition();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      fix.complete(_position());

      expect(await result, isNull);
    },
  );

  test('opens device location settings through the platform call', () async {
    var opens = 0;
    final adapter = GeolocatorForegroundLocation(
      openLocationSettings: () async {
        opens++;
        return true;
      },
    );

    await adapter.openLocationSettings();

    expect(opens, 1);
  });

  test(
    'a timeout is an unavailable fix and unexpected errors surface',
    () async {
      final timedOut = GeolocatorForegroundLocation(
        getPosition: () async => throw TimeoutException('No fix'),
      );
      final unexpected = GeolocatorForegroundLocation(
        getPosition: () async => throw StateError('Platform failure'),
      );

      expect(await timedOut.currentPosition(), isNull);
      await expectLater(unexpected.currentPosition(), throwsStateError);
    },
  );
}

Position _position() => Position(
  longitude: 69.21627,
  latitude: 41.26465,
  timestamp: DateTime.utc(2026, 12, 7),
  accuracy: 10,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);
