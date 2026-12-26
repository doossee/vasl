import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/widgets/prayer_widget_launch_channel.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('uz.vasl.app/prayer_widget_launch');

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'takes the initial widget destination and ignores unknown values',
    () async {
      var value = 'timetable';
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'takeInitial' ? value : null,
      );
      final launches = PrayerWidgetLaunchChannel(supported: true);
      addTearDown(launches.dispose);

      expect(await launches.takeInitial(), PrayerWidgetDestination.timetable);
      value = 'unknown';
      expect(await launches.takeInitial(), isNull);
    },
  );

  test('streams the timetable destination from a running widget tap', () async {
    final launches = PrayerWidgetLaunchChannel(supported: true);
    addTearDown(launches.dispose);
    final destination = expectLater(
      launches.watch().first,
      completion(PrayerWidgetDestination.timetable),
    );

    await messenger.handlePlatformMessage(
      'uz.vasl.app/prayer_widget_launch',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('open', 'timetable'),
      ),
      (_) {},
    );

    await destination;
  });

  test('unsupported platforms do not call the channel', () async {
    var called = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      called = true;
      return 'timetable';
    });
    final launches = PrayerWidgetLaunchChannel(supported: false);
    addTearDown(launches.dispose);

    expect(await launches.takeInitial(), isNull);
    final events = <PrayerWidgetDestination>[];
    final subscription = launches.watch().listen(events.add);
    await Future<void>.delayed(Duration.zero);
    expect(events, isEmpty);
    await subscription.cancel();
    expect(called, isFalse);
  });
}
