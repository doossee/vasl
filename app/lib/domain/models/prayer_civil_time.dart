import 'package:timezone/data/latest_all.dart' as zone_data;
import 'package:timezone/timezone.dart' as tz;

final prayerTimeZone = _initializePrayerTimeZones();

tz.Location Function(String) _initializePrayerTimeZones() {
  zone_data.initializeTimeZones();
  return tz.getLocation;
}
