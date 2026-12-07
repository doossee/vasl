import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshot_channel.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the Android snapshot store replaces and clears its payload', (
    tester,
  ) async {
    final writer = PrayerWidgetSnapshotChannel(supported: true);
    final reader = PrayerWidgetSnapshotChannel(supported: true);
    final original = await reader.read();
    addTearDown(() => writer.publish(original));

    const first = '{"version":1,"cityName":"Tashkent"}';
    const second = '{"version":1,"cityName":"Samarkand"}';
    await writer.publish(first);
    expect(await reader.read(), first);

    await writer.publish(second);
    expect(await reader.read(), second);

    await writer.publish(null);
    expect(await reader.read(), isNull);
  });
}
