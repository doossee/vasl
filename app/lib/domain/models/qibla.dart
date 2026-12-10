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
