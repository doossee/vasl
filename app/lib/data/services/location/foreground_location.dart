import '../../repositories/prayer_location_repository.dart';

typedef DevicePosition = ({double latitude, double longitude});

abstract interface class ForegroundLocation {
  Future<PrayerLocationAccess> checkAccess();
  Future<PrayerLocationAccess> requestPermission();
  Future<DevicePosition?> currentPosition();
  Future<void> openLocationSettings();
}
