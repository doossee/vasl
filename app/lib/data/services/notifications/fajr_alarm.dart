import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';

abstract interface class FajrAlarm {
  Future<FajrAlarmState> read();
  Future<FajrAlarmState> save(FajrAlarmPreference preference);
  Future<FajrAlarmState> reconcile();
  Future<void> openSettings(PrayerReminderRecovery recovery);
}
