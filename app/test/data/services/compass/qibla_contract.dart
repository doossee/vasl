import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/compass/qibla.dart';
import 'package:vasl/domain/models/qibla.dart';

enum QiblaOrigin { absent, westOfKaaba, southOfKaaba }

void qiblaContract(
  Qibla Function(QiblaOrigin origin, {double? heading, bool needsCalibration})
  create,
) {
  group('Requirement: Calculate the bearing offline', () {
    test('retains 89.82 degrees without a compass', () async {
      final qibla = create(QiblaOrigin.westOfKaaba);
      expect((await qibla.loadBearing())?.toStringAsFixed(2), '89.82');
      final guidance = await qibla.watchGuidance().last;
      expect(guidance.status, QiblaStatus.headingUnavailable);
      expect(guidance.bearing?.toStringAsFixed(2), '89.82');
      expect(guidance.turn, isNull);
    });

    test('reports location unavailable without a confirmed city', () async {
      final qibla = create(QiblaOrigin.absent);
      expect(await qibla.loadBearing(), isNull);
      expect(await qibla.watchGuidance().last, (
        status: QiblaStatus.locationUnavailable,
        bearing: null,
        turn: null,
      ));
    });
  });

  group('Requirement: Provide phone compass guidance', () {
    test('turns clockwise by 7 degrees across true north', () async {
      final qibla = create(QiblaOrigin.southOfKaaba, heading: 353);
      expect(await qibla.watchGuidance().last, (
        status: QiblaStatus.turning,
        bearing: 0.0,
        turn: 7.0,
      ));
    });

    test('aligns at exactly 5 degrees counterclockwise', () async {
      final qibla = create(QiblaOrigin.southOfKaaba, heading: 5);
      expect(await qibla.watchGuidance().last, (
        status: QiblaStatus.aligned,
        bearing: 0.0,
        turn: -5.0,
      ));
    });

    test('retains the bearing while calibration is needed', () async {
      final qibla = create(QiblaOrigin.southOfKaaba, needsCalibration: true);
      expect(await qibla.watchGuidance().last, (
        status: QiblaStatus.calibrationNeeded,
        bearing: 0.0,
        turn: null,
      ));
    });
  });
}
