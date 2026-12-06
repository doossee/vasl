# Offline prayer location design

## Decision 1 — City catalog

Bundle a deterministic snapshot of GeoNames `cities15000.zip` plus the entries in `UZ.zip` whose feature codes are `PPLC`, `PPLA`, `PPLA2`, `PPLA3`, or `PPLA4`. Join by GeoNames ID and keep country code, first-level administrative code, primary and ASCII names, alternate names, WGS84 city-center coordinates, and IANA time-zone ID. Exclude rows missing a valid time zone or coordinates. Record source URLs, date, input SHA-256 hashes, filtering and attribution in `app/assets/cities/ATTRIBUTION.md`. Include the offline attribution file in the app bundle. Use a developer-side deterministic importer `app/tool/import_prayer_cities.dart` with local snapshot input files. The app loads `app/assets/cities/prayer_cities.json` locally.

Match prefixes of any city name or alias after trimming and case folding, treating common apostrophe variants as equivalent. Sort results by primary name, country code, administrative code, and then ID. A blank query returns an empty list. Primary names are data; the city-picker labels belong to #30 and use AppLocalizations.

## Decision 2 — Contracts and ownership

Backend defines the following pure Dart API in `app/lib/domain/models/prayer_city.dart` and `app/lib/data/repositories/prayer_location_repository.dart`. The latitude and longitude exposed here are catalog city centers. The raw device position is internal to the backend.

```dart
typedef PrayerCity = ({
  int id,
  String name,
  String countryCode,
  String administrativeCode,
  double latitude,
  double longitude,
  String timeZoneId,
});

enum PrayerLocationAccess { available, denied, deniedPermanently, disabled }

typedef PrayerLocationCheck = ({
  PrayerLocationAccess access,
  PrayerCity? suggestedCity,
});

abstract interface class PrayerLocationRepository {
  Future<List<PrayerCity>> searchCities(String query);
  Future<PrayerCity?> loadSelectedCity();
  Future<void> selectCity(int cityId);
  Future<PrayerLocationAccess> requestForegroundPermission();
  Future<PrayerLocationCheck> checkForTravel();
}
```

Put the enum and lookup result alongside the repository interface. Expose `final prayerLocationRepositoryProvider` as a Riverpod `Provider<PrayerLocationRepository>` in `app/lib/config/dependencies.dart`. The first PR contains the model, repository interface, provider, `app/testing/fakes/fake_prayer_location_repository.dart`, and a contract suite in `app/test/data/repositories/prayer_location_repository_contract.dart` plus its fake runner. The fake accepts an in-memory catalog and a configurable permission and device-position result. Reuse the contract suite for the real repository in the implementation PR.

Frontend #30 owns the picker, permission and suggestion UI and connects the app startup and foreground lifecycle to `checkForTravel()`. It calls `requestForegroundPermission()` only after a person selects the location action; if granted, it can run a check immediately. A suggestion is represented by screen state; dismissal clears it in memory without calling any write API. Confirmation and manual choice both use `selectCity`. #31 reads the confirmed city and zone from the provider.

## Decision 3 — Foreground location and persistence

The backend implements `app/lib/data/repositories/prayer_location_repository_local.dart` with an asset-backed catalog and the existing shared_preferences dependency (`SharedPreferencesAsync`). Store only the selected catalog ID at `settings.prayerCityId`. Missing or retired IDs load as no selection; an attempt to select an unknown ID throws `ArgumentError` before writing. Surface a failed write through the returned future so the caller can retain the prior selection and report an error.

Put the position and permission adapter in `app/lib/data/services/location/foreground_location.dart` and its geolocator implementation in `app/lib/data/services/location/foreground_location_geolocator.dart`. The adapter reads permission and availability without prompting and requests permission only by explicit user action. With services off, report disabled. If position is unavailable, return no proposal. Unexpected adapter or storage failures reach the caller. Request a single current fix in the foreground; discard the result if the app left the foreground while waiting for it. Android uses foreground permissions and must accept approximate access. iOS uses When In Use authorization and the documented `BYPASS_PERMISSION_LOCATION_ALWAYS=1` build setting. Do not add background location, geocoding, or network dependencies.

Resolve a current fix to the nearest catalog center by great-circle distance, using the smaller city ID to break ties. A suggestion is the nearest listed city, so sparse coverage may give a distant city. It requires confirmation. If there is no catalog result, the fix is unavailable, or the closest city matches the saved ID, return no suggestion. If there is no saved city, return the closest listed city for explicit initial selection. Never store the device fix or add it to logs, analytics, or outbound requests.
