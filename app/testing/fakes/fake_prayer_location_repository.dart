import 'dart:math' as math;

import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/domain/models/prayer_city.dart';

class FakePrayerLocationRepository implements PrayerLocationRepository {
  FakePrayerLocationRepository({
    required List<PrayerCity> cities,
    this.access = PrayerLocationAccess.denied,
    this.devicePosition,
    this.accessAfterRequest,
    Map<int, List<String>> aliases = const {},
  }) : _cities = {for (final city in cities) city.id: city},
       _aliases = Map.unmodifiable(aliases);

  final Map<int, PrayerCity> _cities;
  final Map<int, List<String>> _aliases;
  PrayerLocationAccess access;
  PrayerLocationAccess? accessAfterRequest;
  ({double latitude, double longitude})? devicePosition;
  int? _selectedId;

  @override
  Future<List<PrayerCity>> searchCities(String query) async {
    final prefix = _normalize(query);
    if (prefix.isEmpty) return [];
    return _cities.values.where((city) {
      final names = [city.name, ...?_aliases[city.id]];
      return names.any((name) => _normalize(name).startsWith(prefix));
    }).toList()..sort((a, b) {
      final name = a.name.compareTo(b.name);
      if (name != 0) return name;
      final country = a.countryCode.compareTo(b.countryCode);
      if (country != 0) return country;
      final area = a.administrativeCode.compareTo(b.administrativeCode);
      return area == 0 ? a.id.compareTo(b.id) : area;
    });
  }

  @override
  Future<PrayerCity?> loadSelectedCity() async => _cities[_selectedId];

  @override
  Future<void> selectCity(int cityId) async {
    if (!_cities.containsKey(cityId)) {
      throw ArgumentError.value(cityId, 'cityId', 'Unknown city');
    }
    _selectedId = cityId;
  }

  @override
  Future<PrayerLocationAccess> requestForegroundPermission() async {
    if (access == PrayerLocationAccess.denied) {
      access = accessAfterRequest ?? access;
    }
    return access;
  }

  @override
  Future<PrayerLocationCheck> checkForTravel() async {
    final position = devicePosition;
    if (access != PrayerLocationAccess.available || position == null) {
      return (access: access, suggestedCity: null);
    }

    PrayerCity? nearest;
    var shortest = double.infinity;
    for (final city in _cities.values) {
      final distance = _haversineTerm(position, city);
      if (nearest == null ||
          distance < shortest ||
          (distance == shortest && city.id < nearest.id)) {
        nearest = city;
        shortest = distance;
      }
    }
    return (
      access: access,
      suggestedCity: nearest?.id == _selectedId ? null : nearest,
    );
  }

  String _normalize(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp('[‘’ʻʼ]'), "'");

  double _haversineTerm(
    ({double latitude, double longitude}) position,
    PrayerCity city,
  ) {
    const radians = math.pi / 180;
    final latitude = position.latitude * radians;
    final cityLatitude = city.latitude * radians;
    final latitudeTerm = math.sin((cityLatitude - latitude) / 2);
    final longitudeTerm = math.sin(
      (city.longitude - position.longitude) * radians / 2,
    );
    return latitudeTerm * latitudeTerm +
        math.cos(latitude) *
            math.cos(cityLatitude) *
            longitudeTerm *
            longitudeTerm;
  }
}
