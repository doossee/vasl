import 'package:flutter/services.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_reminder_scheduler.dart';

const prayerReminderChannel = MethodChannel('uz.vasl.app/prayer_reminders');

class MethodChannelPrayerReminderScheduler
    implements PrayerReminderScheduler, FajrAlarmScheduler {
  MethodChannelPrayerReminderScheduler({
    required this._supported,
    required this._labels,
  });

  final bool _supported;
  final Future<({String title, String channel})> Function(PrayerTime) _labels;

  @override
  Future<PrayerReminderStatus> status() async {
    if (!_supported) {
      return (
        supported: false,
        notificationsAllowed: false,
        exactAlarmsAllowed: false,
        batteryRestricted: false,
      );
    }
    final status = (await prayerReminderChannel.invokeMapMethod<String, bool>(
      'status',
    ))!;
    return (
      supported: true,
      notificationsAllowed: status['notificationsAllowed']!,
      exactAlarmsAllowed: status['exactAlarmsAllowed']!,
      batteryRestricted: status['batteryRestricted']!,
    );
  }

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) {
    if (!_supported) throw UnsupportedError('Local prayer reminders');
    return prayerReminderChannel.invokeMethod<void>('openSettings', {
      'recovery': recovery.name,
    });
  }

  @override
  Future<Map<String, ScheduledPrayerReminder>> pending() async {
    final pending = await _pending();
    pending.remove(fajrWakeUpAlarmId);
    return pending.map((id, value) {
      return MapEntry(id, (
        at: DateTime.fromMillisecondsSinceEpoch(
          value['at'] as int,
          isUtc: true,
        ),
        mode: PrayerReminderMode.values.byName(value['mode'] as String),
      ));
    });
  }

  Future<Map<String, Map<Object?, Object?>>> _pending() async =>
      (await prayerReminderChannel
          .invokeMapMethod<String, Map<Object?, Object?>>('pending'))!;

  @override
  Future<DateTime?> pendingFajrAlarm() async {
    final alarm = (await _pending())[fajrWakeUpAlarmId];
    return alarm == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(alarm['at'] as int, isUtc: true);
  }

  @override
  Future<void> scheduleFajrAlarm(DateTime at) async {
    final labels = await _labels(PrayerTime.fajr);
    await prayerReminderChannel.invokeMethod<void>('schedule', {
      'id': fajrWakeUpAlarmId,
      'at': at.millisecondsSinceEpoch,
      'mode': 'wakeUp',
      'title': labels.title,
      'channel': labels.channel,
    });
  }

  @override
  Future<void> cancelFajrAlarm() => cancel(fajrWakeUpAlarmId);

  @override
  Future<void> schedule(String id, ScheduledPrayerReminder reminder) async {
    final prayer = PrayerTime.values.byName(id.split('.').last);
    final labels = await _labels(prayer);
    await prayerReminderChannel.invokeMethod<void>('schedule', {
      'id': id,
      'at': reminder.at.millisecondsSinceEpoch,
      'mode': reminder.mode.name,
      'title': labels.title,
      'channel': labels.channel,
    });
  }

  @override
  Future<void> cancel(String id) =>
      prayerReminderChannel.invokeMethod<void>('cancel', {'id': id});
}
