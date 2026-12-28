import 'dart:math' as math;

import '../models/prayer_city.dart';

class PrayerCityCatalog {
  PrayerCityCatalog(
    Iterable<PrayerCity> cities, {
    Map<int, List<String>> aliases = const {},
  }) : _cities = {for (final city in cities) city.id: city} {
    final ordered = _cities.values.toList()..sort(_compareCities);
    _ordered = List.unmodifiable(ordered);
    _searchEntries = [
      for (final city in ordered)
        (
          city: city,
          names: {_normalize(city.name), ...?aliases[city.id]?.map(_normalize)},
        ),
    ];
  }

  final Map<int, PrayerCity> _cities;
  late final List<PrayerCity> _ordered;
  late final List<({PrayerCity city, Set<String> names})> _searchEntries;
  static final _apostrophes = RegExp('[‘’ʻʼ]');

  List<PrayerCity> get cities => _ordered;

  PrayerCity? operator [](int? id) => _cities[id];

  List<PrayerCity> search(String query) {
    final prefix = _normalize(query);
    if (prefix.isEmpty) return [];
    return [
      for (final entry in _searchEntries)
        if (entry.names.any((name) => name.startsWith(prefix))) entry.city,
    ];
  }

  PrayerCity? nearest({required double latitude, required double longitude}) {
    PrayerCity? nearest;
    var shortest = double.infinity;
    const radians = math.pi / 180;
    final latitudeRadians = latitude * radians;
    final latitudeCosine = math.cos(latitudeRadians);
    for (final city in _cities.values) {
      final cityLatitude = city.latitude * radians;
      final latitudeTerm = math.sin((cityLatitude - latitudeRadians) / 2);
      final longitudeTerm = math.sin(
        (city.longitude - longitude) * radians / 2,
      );
      // The Haversine term is monotonic with great-circle distance.
      final distance =
          latitudeTerm * latitudeTerm +
          latitudeCosine *
              math.cos(cityLatitude) *
              longitudeTerm *
              longitudeTerm;
      if (nearest == null ||
          distance < shortest ||
          (distance == shortest && city.id < nearest.id)) {
        nearest = city;
        shortest = distance;
      }
    }
    return nearest;
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(_apostrophes, "'");

  static int _compareCities(PrayerCity first, PrayerCity second) {
    final firstPriority = first.countryCode == 'UZ' ? 0 : 1;
    final secondPriority = second.countryCode == 'UZ' ? 0 : 1;
    if (firstPriority != secondPriority) {
      return firstPriority.compareTo(secondPriority);
    }
    final name = first.name.compareTo(second.name);
    if (name != 0) return name;
    final country = first.countryCode.compareTo(second.countryCode);
    if (country != 0) return country;
    final area = first.administrativeCode.compareTo(second.administrativeCode);
    return area == 0 ? first.id.compareTo(second.id) : area;
  }
}
