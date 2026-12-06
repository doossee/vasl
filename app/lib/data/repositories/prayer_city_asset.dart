import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/catalog/prayer_city_catalog.dart';
import '../../domain/models/prayer_city.dart';

Future<PrayerCityCatalog> loadPrayerCityCatalog(AssetBundle bundle) async {
  final content = await bundle.loadString('assets/cities/prayer_cities.json');
  return compute(_decodeCatalog, content);
}

PrayerCityCatalog _decodeCatalog(String content) {
  final records = jsonDecode(content) as List<Object?>;
  final cities = <PrayerCity>[];
  final aliases = <int, List<String>>{};
  for (final record in records) {
    final row = record as Map<String, Object?>;
    final id = row['id'] as int;
    cities.add((
      id: id,
      name: row['name'] as String,
      countryCode: row['countryCode'] as String,
      administrativeCode: row['administrativeCode'] as String,
      latitude: (row['latitude'] as num).toDouble(),
      longitude: (row['longitude'] as num).toDouble(),
      timeZoneId: row['timeZoneId'] as String,
    ));
    aliases[id] = (row['names'] as List<Object?>).cast<String>();
  }
  return PrayerCityCatalog(cities, aliases: aliases);
}
