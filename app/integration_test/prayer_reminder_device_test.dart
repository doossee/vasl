import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Android schedules one exact reminder and opens battery settings',
    (tester) async {
      final providers = ProviderContainer();
      addTearDown(providers.dispose);
      final scheduler = MethodChannelPrayerReminderScheduler(
        supported: true,
        labels: (_) async =>
            (title: 'Fajr device test', channel: 'Device test'),
      );
      final access = await scheduler.status();
      expect(access.notificationsAllowed, isTrue);
      expect(access.exactAlarmsAllowed, isTrue);
      const batteryExempt = bool.fromEnvironment('VASL_TEST_BATTERY_EXEMPT');
      expect(access.batteryRestricted, !batteryExempt);

      final now = providers.read(clockProvider)().toUtc();
      const id = 'vasl.prayer.device-test.fajr';
      const cancelledId = 'vasl.prayer.device-test.dhuhr';
      final firstAt = now.add(const Duration(minutes: 2));
      final deliveryAt = now.add(const Duration(minutes: 1));
      await scheduler.schedule(id, (
        at: firstAt,
        mode: PrayerReminderMode.vibration,
      ));
      await scheduler.schedule(cancelledId, (
        at: firstAt,
        mode: PrayerReminderMode.shortAdhan,
      ));
      await scheduler.schedule(id, (
        at: deliveryAt,
        mode: PrayerReminderMode.vibration,
      ));
      await scheduler.cancel(cancelledId);

      final pending = await scheduler.pending();
      expect(pending.keys.where((key) => key.contains('.device-test.')), [id]);
      expect(
        pending[id]?.at.millisecondsSinceEpoch,
        deliveryAt.millisecondsSinceEpoch,
      );
      if (!batteryExempt) {
        await scheduler.openSettings(PrayerReminderRecovery.battery);
      }
    },
  );
}
