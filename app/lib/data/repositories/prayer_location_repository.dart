import '../../domain/models/prayer_city.dart';

enum PrayerLocationAccess { available, denied, deniedPermanently, disabled }

typedef PrayerLocationCheck = ({
  PrayerLocationAccess access,
  PrayerCity? suggestedCity,
});

abstract interface class PrayerLocationRepository {
  Future<List<PrayerCity>> listCities();
  Future<List<PrayerCity>> searchCities(String query);
  Future<PrayerCity?> loadSelectedCity();
  Future<void> selectCity(int cityId);
  Future<PrayerLocationAccess> requestForegroundPermission();
  Future<void> openLocationSettings();
  Future<PrayerLocationCheck> checkForTravel();
}
