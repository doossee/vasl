import '../../../domain/models/prayer_city.dart';
import '../../../domain/models/qibla.dart';
import 'qibla.dart';

typedef CompassReading = ({double? heading, bool needsCalibration});
typedef WatchHeading = Stream<CompassReading> Function(PrayerCity city);

final class LocalQibla implements Qibla {
  LocalQibla({required this._loadCity, required this._watchHeading});

  final Future<PrayerCity?> Function() _loadCity;
  final WatchHeading _watchHeading;

  @override
  Future<double?> loadBearing() async {
    final city = await _loadCity();
    return city == null ? null : kaabaBearing(city.latitude, city.longitude);
  }

  @override
  Stream<QiblaGuidance> watchGuidance() async* {
    final city = await _loadCity();
    final bearing = city == null
        ? null
        : kaabaBearing(city.latitude, city.longitude);
    yield qiblaGuidance(bearing);
    if (city == null || bearing == null) return;

    yield* _watchHeading(city)
        .map(
          (reading) => qiblaGuidance(
            bearing,
            heading: reading.heading,
            needsCalibration: reading.needsCalibration,
          ),
        )
        .distinct();
  }
}
