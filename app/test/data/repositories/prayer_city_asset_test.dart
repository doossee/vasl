import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/prayer_city_asset.dart';
import 'package:vasl/domain/catalog/prayer_city_catalog.dart';

import 'prayer_location_repository_contract.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled Tashkent and its aliases are available without a service',
    () async {
      final catalog = await loadPrayerCityCatalog(rootBundle);

      expect(catalog.search('  TASH '), contains(tashkent));
      expect(catalog.search('Ташкент'), contains(tashkent));
      expect(catalog.search('Toshkent'), contains(tashkent));
      expect(catalog.search('самарканд'), contains(samarkand));
    },
  );

  test('catalog lists Uzbekistan cities before other countries', () {
    const foreign = (
      id: 3,
      name: 'A Coruña',
      countryCode: 'ES',
      administrativeCode: '58',
      latitude: 43.37,
      longitude: -8.4,
      timeZoneId: 'Europe/Madrid',
    );
    const bukhara = (
      id: 4,
      name: 'Bukhara',
      countryCode: 'UZ',
      administrativeCode: '02',
      latitude: 39.77,
      longitude: 64.42,
      timeZoneId: 'Asia/Samarkand',
    );
    final catalog = PrayerCityCatalog([foreign, tashkent, bukhara]);

    expect(catalog.cities, [bukhara, tashkent, foreign]);
  });

  test(
    'city search normalizes apostrophes and orders otherwise equal cities',
    () {
      final first = (
        id: 1,
        name: "Qo'qon",
        countryCode: 'UZ',
        administrativeCode: '02',
        latitude: 1.0,
        longitude: 0.0,
        timeZoneId: 'Asia/Tashkent',
      );
      final second = (
        id: 2,
        name: "Qo'qon",
        countryCode: 'UZ',
        administrativeCode: '02',
        latitude: -1.0,
        longitude: 0.0,
        timeZoneId: 'Asia/Tashkent',
      );
      final catalog = PrayerCityCatalog([second, first]);

      expect(catalog.search(' QOʻ '), [first, second]);
      expect(catalog.nearest(latitude: 0, longitude: 0), first);
      expect(catalog.search('   '), isEmpty);
    },
  );
}
