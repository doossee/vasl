import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/catalog/prayer_city_catalog.dart';
import '../../domain/models/prayer_city.dart';
import '../services/location/foreground_location.dart';
import 'prayer_location_repository.dart';

class LocalPrayerLocationRepository implements PrayerLocationRepository {
  LocalPrayerLocationRepository({
    required this._loadCatalog,
    required this._preferences,
    required this._location,
    this._onChanged,
  });

  static const _selectedCityKey = 'settings.prayerCityId';

  final Future<PrayerCityCatalog> Function() _loadCatalog;
  final SharedPreferencesAsync _preferences;
  final ForegroundLocation _location;
  final Future<void> Function()? _onChanged;
  Future<PrayerCityCatalog>? _loadingCatalog;

  Future<PrayerCityCatalog> _catalog() async {
    final pending = _loadingCatalog ??= _loadCatalog();
    try {
      return await pending;
    } catch (_) {
      if (identical(_loadingCatalog, pending)) _loadingCatalog = null;
      rethrow;
    }
  }

  @override
  Future<List<PrayerCity>> listCities() async => (await _catalog()).cities;

  @override
  Future<List<PrayerCity>> searchCities(String query) async =>
      (await _catalog()).search(query);

  @override
  Future<PrayerCity?> loadSelectedCity() async {
    final id = await _preferences.getInt(_selectedCityKey);
    return id == null ? null : (await _catalog())[id];
  }

  @override
  Future<void> selectCity(int cityId) async {
    if ((await _catalog())[cityId] == null) {
      throw ArgumentError.value(cityId, 'cityId', 'Unknown city');
    }
    await _preferences.setInt(_selectedCityKey, cityId);
    await _onChanged?.call();
  }

  @override
  Future<PrayerLocationAccess> requestForegroundPermission() =>
      _location.requestPermission();

  @override
  Future<void> openLocationSettings() => _location.openLocationSettings();

  @override
  Future<PrayerLocationCheck> checkForTravel() async {
    final access = await _location.checkAccess();
    if (access != PrayerLocationAccess.available) {
      return (access: access, suggestedCity: null);
    }

    final fix = await _location.currentPosition();
    if (fix == null) {
      return (access: await _location.checkAccess(), suggestedCity: null);
    }
    final nearest = (await _catalog()).nearest(
      latitude: fix.latitude,
      longitude: fix.longitude,
    );
    final id = await _preferences.getInt(_selectedCityKey);
    return (access: access, suggestedCity: nearest?.id == id ? null : nearest);
  }
}
