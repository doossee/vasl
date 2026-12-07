import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_scheduler.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const id = 'vasl.prayer.2026-12-07.fajr';
  final at = DateTime.utc(2026, 12, 7, 0, 20);
  final reminder = (at: at, mode: PrayerReminderMode.vibration);
  late List<MethodCall> calls;
  late MethodChannelPrayerReminderScheduler scheduler;

  setUp(() {
    calls = [];
    scheduler = MethodChannelPrayerReminderScheduler(
      supported: true,
      labels: (prayer) async {
        expect(prayer, PrayerTime.fajr);
        return (title: 'Fajr', channel: 'Prayer reminders');
      },
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      prayerReminderChannel,
      (call) async {
        calls.add(call);
        return switch (call.method) {
          'status' => {
            'notificationsAllowed': true,
            'exactAlarmsAllowed': false,
            'batteryRestricted': true,
          },
          'pending' => {
            id: {'at': at.millisecondsSinceEpoch, 'mode': 'vibration'},
            fajrWakeUpAlarmId: {
              'at': at.millisecondsSinceEpoch,
              'mode': 'wakeUp',
            },
          },
          _ => null,
        };
      },
    );
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      prayerReminderChannel,
      null,
    );
  });

  test(
    'uses UTC instants and stable identifiers at the system boundary',
    () async {
      await scheduler.schedule(id, reminder);
      expect(await scheduler.pending(), {id: reminder});
      await scheduler.cancel(id);

      expect(calls.map((call) => call.method), [
        'schedule',
        'pending',
        'cancel',
      ]);
      expect(calls.first.arguments, {
        'id': id,
        'at': at.millisecondsSinceEpoch,
        'mode': 'vibration',
        'title': 'Fajr',
        'channel': 'Prayer reminders',
      });
      expect(calls.last.arguments, {'id': id});
    },
  );

  test('the wake-up alarm uses its own identifier and delivery mode', () async {
    await scheduler.scheduleFajrAlarm(at);
    expect(await scheduler.pendingFajrAlarm(), at);
    await scheduler.cancelFajrAlarm();
    expect(calls.map((call) => call.method), ['schedule', 'pending', 'cancel']);
    expect(calls.first.arguments, {
      'id': fajrWakeUpAlarmId,
      'at': at.millisecondsSinceEpoch,
      'mode': 'wakeUp',
      'title': 'Fajr',
      'channel': 'Prayer reminders',
    });
    expect(calls.last.arguments, {'id': fajrWakeUpAlarmId});
  });

  test(
    'preserves permission flags and sends the exact recovery action',
    () async {
      final status = await scheduler.status();
      await scheduler.openSettings(PrayerReminderRecovery.battery);

      expect(status, (
        supported: true,
        notificationsAllowed: true,
        exactAlarmsAllowed: false,
        batteryRestricted: true,
      ));
      expect(calls.last.arguments, {'recovery': 'battery'});
    },
  );
}
