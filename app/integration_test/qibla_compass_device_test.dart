import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/data/services/compass/compass_channel.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('native compass emits a reading and supports a new session', (
    tester,
  ) async {
    const city = (
      id: 1512569,
      name: 'Tashkent',
      countryCode: 'UZ',
      administrativeCode: '',
      latitude: 41.26465,
      longitude: 69.21627,
      timeZoneId: 'Asia/Tashkent',
    );
    const compass = CompassChannel(supported: true);
    final instant = DateTime.utc(2026, 12, 10);

    for (var session = 0; session < 2; session++) {
      final reading = await compass
          .watch(city, instant)
          .first
          .timeout(const Duration(seconds: 10));
      if (reading.heading case final heading?) {
        expect(heading, allOf(greaterThanOrEqualTo(0), lessThan(360)));
      }
    }
  });
}
