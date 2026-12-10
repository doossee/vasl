import 'package:vasl/data/services/compass/qibla.dart';
import 'package:vasl/domain/models/qibla.dart';

final class FakeQibla implements Qibla {
  FakeQibla({this.bearing, this.heading, this.needsCalibration = false});

  double? bearing;
  double? heading;
  bool needsCalibration;

  @override
  Future<double?> loadBearing() async => bearing;

  @override
  Stream<QiblaGuidance> watchGuidance() async* {
    yield qiblaGuidance(
      bearing,
      heading: heading,
      needsCalibration: needsCalibration,
    );
  }
}
