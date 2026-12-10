import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/compass/qibla_local.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/qibla.dart';

import 'qibla_contract.dart';

PrayerCity _city(double latitude, double longitude) => (
  id: 1,
  name: 'Fixture',
  countryCode: 'SA',
  administrativeCode: '',
  latitude: latitude,
  longitude: longitude,
  timeZoneId: 'Asia/Riyadh',
);

void main() {
  qiblaContract(
    (origin, {heading, needsCalibration = false}) => LocalQibla(
      loadCity: () async => switch (origin) {
        QiblaOrigin.absent => null,
        QiblaOrigin.westOfKaaba => _city(21.42250, 38.82618),
        QiblaOrigin.southOfKaaba => _city(20, 39.82618),
      },
      watchHeading: (_) =>
          Stream.value((heading: heading, needsCalibration: needsCalibration)),
    ),
  );

  test('bearing never starts sensors and reloads the confirmed city', () async {
    var city = _city(20, 39.82618);
    final qibla = LocalQibla(
      loadCity: () async => city,
      watchHeading: (_) => throw StateError('Bearing should not start sensors'),
    );
    expect(await qibla.loadBearing(), 0);
    city = _city(21.42250, 38.82618);
    expect((await qibla.loadBearing())?.toStringAsFixed(2), '89.82');
  });

  test('coincident and antipodal origins have no initial bearing', () async {
    var city = _city(21.42250, 39.82618);
    final qibla = LocalQibla(
      loadCity: () async => city,
      watchHeading: (_) => throw StateError('No bearing exists'),
    );
    expect(await qibla.loadBearing(), isNull);
    city = _city(-21.42250, -140.17382);
    expect(await qibla.watchGuidance().single, qiblaGuidance(null));
  });

  test('a new compass session uses the latest confirmed city', () async {
    var city = _city(20, 39.82618);
    final qibla = LocalQibla(
      loadCity: () async => city,
      watchHeading: (origin) =>
          Stream.value((heading: origin.latitude, needsCalibration: false)),
    );
    expect((await qibla.watchGuidance().last).turn, -20);
    city = _city(21.42250, 38.82618);
    expect(
      (await qibla.watchGuidance().last).bearing?.toStringAsFixed(2),
      '89.82',
    );
  });
}
