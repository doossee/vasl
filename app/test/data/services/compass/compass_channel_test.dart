import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/compass/compass_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = EventChannel('uz.vasl.app/compass');
  const city = (
    id: 1,
    name: 'Fixture',
    countryCode: 'UZ',
    administrativeCode: '',
    latitude: 41.3,
    longitude: 69.2,
    timeZoneId: 'Asia/Tashkent',
  );
  final instant = DateTime.utc(2026, 12, 10);

  test(
    'decodes true heading, calibration and unavailability, then cancels',
    () async {
      Object? startArguments;
      Object? stopArguments;
      messenger.setMockStreamHandler(
        channel,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            startArguments = arguments;
            events.success({'heading': 353.0});
            events.success({'needsCalibration': true});
            events.success(<String, Object?>{});
          },
          onCancel: (arguments) => stopArguments = arguments,
        ),
      );

      const compass = CompassChannel(supported: true);
      expect(await compass.watch(city, instant).take(3).toList(), [
        (heading: 353.0, needsCalibration: false),
        (heading: null, needsCalibration: true),
        (heading: null, needsCalibration: false),
      ]);
      expect(startArguments, {
        'latitude': 41.3,
        'longitude': 69.2,
        'at': instant.millisecondsSinceEpoch,
      });
      expect(stopArguments, startArguments);
    },
  );

  test('unsupported platforms do not open the channel', () async {
    const compass = CompassChannel(supported: false);
    expect(await compass.watch(city, instant).toList(), isEmpty);
  });
}
