import 'dart:math' as math;

enum QiblaStatus {
  locationUnavailable,
  headingUnavailable,
  calibrationNeeded,
  turning,
  aligned,
}

typedef QiblaGuidance = ({QiblaStatus status, double? bearing, double? turn});

QiblaGuidance qiblaGuidance(
  double? bearing, {
  double? heading,
  bool needsCalibration = false,
}) {
  if (bearing == null) {
    return (status: QiblaStatus.locationUnavailable, bearing: null, turn: null);
  }
  if (needsCalibration) {
    return (
      status: QiblaStatus.calibrationNeeded,
      bearing: bearing,
      turn: null,
    );
  }
  if (heading == null || !heading.isFinite) {
    return (
      status: QiblaStatus.headingUnavailable,
      bearing: bearing,
      turn: null,
    );
  }
  final turn = (bearing - heading + 180) % 360 - 180;
  return (
    status: turn.abs() <= 5 ? QiblaStatus.aligned : QiblaStatus.turning,
    bearing: bearing,
    turn: turn,
  );
}

/// Initial great-circle azimuth clockwise from true north.
double? kaabaBearing(double latitude, double longitude) {
  if (!latitude.isFinite ||
      !longitude.isFinite ||
      latitude.abs() > 90 ||
      longitude.abs() > 180) {
    return null;
  }

  const kaabaLatitude = 21.42250;
  const kaabaLongitude = 39.82618;
  const radians = math.pi / 180;
  final originLatitude = latitude * radians;
  const targetLatitude = kaabaLatitude * radians;
  final deltaLongitude = (kaabaLongitude - longitude) * radians;
  final east = math.sin(deltaLongitude) * math.cos(targetLatitude);
  final north =
      math.cos(originLatitude) * math.sin(targetLatitude) -
      math.sin(originLatitude) *
          math.cos(targetLatitude) *
          math.cos(deltaLongitude);
  // At the Kaaba or its antipode the initial azimuth is undefined.
  if (east.abs() < 1e-12 && north.abs() < 1e-12) return null;
  return (math.atan2(east, north) / radians) % 360;
}
