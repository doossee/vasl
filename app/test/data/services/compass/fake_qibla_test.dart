import '../../../../testing/fakes/fake_qibla.dart';
import 'qibla_contract.dart';

void main() {
  qiblaContract(
    (origin, {heading, needsCalibration = false}) => FakeQibla(
      bearing: switch (origin) {
        QiblaOrigin.absent => null,
        QiblaOrigin.westOfKaaba => 89.82,
        QiblaOrigin.southOfKaaba => 0,
      },
      heading: heading,
      needsCalibration: needsCalibration,
    ),
  );
}
