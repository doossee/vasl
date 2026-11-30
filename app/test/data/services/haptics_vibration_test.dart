import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/haptics_vibration.dart';

void main() {
  const channel = MethodChannel('vibration');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  testWidgets('a tap requests a 40 ms vibration', (tester) async {
    VibrationHaptics().tap();
    await tester.pump();
    expect(calls.single.method, 'vibrate');
    expect((calls.single.arguments as Map<Object?, Object?>)['duration'], 40);
  });

  testWidgets('a completed stage requests a 400 ms vibration', (tester) async {
    VibrationHaptics().stageDone();
    await tester.pump();
    expect(calls.single.method, 'vibrate');
    expect((calls.single.arguments as Map<Object?, Object?>)['duration'], 400);
  });

  testWidgets('a completed sequence requests the three-pulse pattern', (
    tester,
  ) async {
    VibrationHaptics().sequenceDone();
    await tester.pump();
    expect(calls.single.method, 'vibrate');
    expect((calls.single.arguments as Map<Object?, Object?>)['pattern'], [
      0,
      150,
      120,
      150,
      120,
      150,
    ]);
  });

  testWidgets('a device without a vibration motor can ignore feedback', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      throw PlatformException(code: 'unavailable');
    });
    final haptics = VibrationHaptics();
    haptics.tap();
    haptics.stageDone();
    haptics.sequenceDone();
    await tester.pump();

    expect(calls.map((call) => call.method), ['vibrate', 'vibrate', 'vibrate']);
    expect(tester.takeException(), isNull);
  });
}
