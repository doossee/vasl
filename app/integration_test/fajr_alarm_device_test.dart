import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the OS replaces and cancels the wake-up alarm independently', (
    _,
  ) async {
    final providers = ProviderContainer();
    addTearDown(providers.dispose);
    final scheduler = MethodChannelPrayerReminderScheduler(
      supported: true,
      labels: (_) async =>
          (title: 'Fajr alarm device test', channel: 'Device test'),
    );
    const reminderId = 'vasl.prayer.fajr-alarm-test.fajr';
    addTearDown(() async {
      await scheduler.cancelFajrAlarm();
      await scheduler.cancel(reminderId);
    });

    final access = await scheduler.status();
    expect(access.notificationsAllowed, isTrue);
    expect(access.exactAlarmsAllowed, isTrue);
    final now = providers.read(clockProvider)().toUtc();
    final original = now.add(const Duration(minutes: 4));
    final replacement = now.add(const Duration(minutes: 3));
    await scheduler.schedule(reminderId, (
      at: original,
      mode: PrayerReminderMode.vibration,
    ));
    await scheduler.scheduleFajrAlarm(original);
    await scheduler.scheduleFajrAlarm(replacement);

    expect(
      (await scheduler.pendingFajrAlarm())?.millisecondsSinceEpoch,
      replacement.millisecondsSinceEpoch,
    );
    await scheduler.cancelFajrAlarm();
    expect(await scheduler.pendingFajrAlarm(), isNull);
    expect(
      (await scheduler.pending())[reminderId]?.at.millisecondsSinceEpoch,
      original.millisecondsSinceEpoch,
    );
  });
}
