import 'package:flutter_test/flutter_test.dart';

import '../../tool/import_prayer_cities.dart';

String _sourceRow({
  required int id,
  required String name,
  String feature = 'PPLA2',
  String country = 'UZ',
  String latitude = '41.26465',
  String timeZone = 'Asia/Tashkent',
}) => [
  '$id',
  name,
  name,
  'Toshkent,Тошкент',
  latitude,
  '69.21627',
  'P',
  feature,
  country,
  '',
  '13',
  '',
  '',
  '',
  '0',
  '',
  '',
  timeZone,
  '2026-12-06',
].join('\t');

void main() {
  test('supplements worldwide cities with eligible Uzbekistan seats by ID', () {
    final cities = importPrayerCities(
      world: [
        _sourceRow(
          id: 2,
          name: 'World city',
          country: 'US',
          timeZone: 'America/New_York',
        ),
      ],
      uzbekistan: [
        _sourceRow(id: 3, name: 'Tashkent', feature: 'PPLC'),
        _sourceRow(id: 1, name: 'District seat', feature: 'PPLA4'),
        _sourceRow(id: 2, name: 'Duplicate'),
        _sourceRow(id: 4, name: 'Ordinary settlement', feature: 'PPL'),
        _sourceRow(id: 5, name: 'Wrong country', country: 'US'),
      ],
      timeZones: {'Asia/Tashkent', 'America/New_York'},
    );

    expect(cities.map((city) => city['id']), [1, 2, 3]);
    expect(cities[1]['name'], 'World city');
    expect(cities[2]['names'], ['Tashkent', 'Toshkent', 'Тошкент']);
  });

  test('rejects invalid coordinates and unknown zones', () {
    final cities = importPrayerCities(
      world: [
        _sourceRow(id: 1, name: 'Bad latitude', latitude: '91'),
        _sourceRow(id: 2, name: 'Not a number', latitude: 'NaN'),
        _sourceRow(id: 3, name: 'Unknown zone', timeZone: 'Asia/Unknown'),
        _sourceRow(id: 4, name: 'Missing zone', timeZone: ''),
        _sourceRow(id: 5, name: 'Valid'),
      ],
      uzbekistan: [],
      timeZones: {'Asia/Tashkent'},
    );

    expect(cities.map((city) => city['id']), [5]);
  });
}
