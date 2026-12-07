import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/prayer_reminder_lifecycle.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';

void main() {
  testWidgets(
    'wake-up delivery refreshes the next alarm while the app is open',
    (tester) async {
      var reconciliations = 0;
      await tester.pumpWidget(
        PrayerReminderLifecycle(
          reconcile: () async {
            reconciliations++;
          },
          child: const SizedBox.shrink(),
        ),
      );
      expect(reconciliations, 1);

      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        prayerReminderChannel.name,
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('fajrAlarmDelivered'),
        ),
        null,
      );

      expect(reconciliations, 2);
    },
  );
}
