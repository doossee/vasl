import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/domain/catalog/prayer_city_catalog.dart';
import 'package:vasl/domain/models/prayer_city.dart';

class FakePrayerLocationRepository implements PrayerLocationRepository {
  FakePrayerLocationRepository({
    required List<PrayerCity> cities,
    this.access = PrayerLocationAccess.denied,
    this.devicePosition,
    this.accessAfterRequest,
    Map<int, List<String>> aliases = const {},
  }) : _catalog = PrayerCityCatalog(cities, aliases: aliases);

  final PrayerCityCatalog _catalog;
  PrayerLocationAccess access;
  PrayerLocationAccess? accessAfterRequest;
  ({double latitude, double longitude})? devicePosition;
  int? _selectedId;
  int settingsOpens = 0;

  @override
  Future<List<PrayerCity>> listCities() async => _catalog.cities;

  @override
  Future<List<PrayerCity>> searchCities(String query) async =>
      _catalog.search(query);

  @override
  Future<PrayerCity?> loadSelectedCity() async => _catalog[_selectedId];

  @override
  Future<void> selectCity(int cityId) async {
    if (_catalog[cityId] == null) {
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
  Future<void> openLocationSettings() async {
    settingsOpens++;
  }

  @override
  Future<PrayerLocationCheck> checkForTravel() async {
    final position = devicePosition;
    if (access != PrayerLocationAccess.available || position == null) {
      return (access: access, suggestedCity: null);
    }
    final nearest = _catalog.nearest(
      latitude: position.latitude,
      longitude: position.longitude,
    );
    return (
      access: access,
      suggestedCity: nearest?.id == _selectedId ? null : nearest,
    );
  }
}
