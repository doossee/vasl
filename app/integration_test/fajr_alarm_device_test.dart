import 'dart:async';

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

  testWidgets('the OS reports delivery to the running app', (tester) async {
    final providers = ProviderContainer();
    addTearDown(providers.dispose);
    final scheduler = MethodChannelPrayerReminderScheduler(
      supported: true,
      labels: (_) async =>
          (title: 'Fajr delivery test', channel: 'Device test'),
    );
    final delivered = Completer<void>();
    prayerReminderChannel.setMethodCallHandler((call) async {
      if (call.method == 'fajrAlarmDelivered' && !delivered.isCompleted) {
        delivered.complete();
      }
    });
    addTearDown(() async {
      prayerReminderChannel.setMethodCallHandler(null);
      await scheduler.cancelFajrAlarm();
    });
    await tester.runAsync(() async {
      final now = providers.read(clockProvider)().toUtc();
      await scheduler.scheduleFajrAlarm(now.add(const Duration(seconds: 5)));
      await delivered.future.timeout(const Duration(seconds: 30));
      expect(await scheduler.pendingFajrAlarm(), isNull);
    });
  });
}
