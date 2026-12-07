import 'package:vasl/domain/models/prayer_reminder.dart';

typedef ScheduledPrayerReminder = ({DateTime at, PrayerReminderMode mode});

abstract interface class PrayerReminderScheduler {
  Future<PrayerReminderStatus> status();
  Future<void> openSettings(PrayerReminderRecovery recovery);
  Future<Map<String, ScheduledPrayerReminder>> pending();
  Future<void> schedule(String id, ScheduledPrayerReminder reminder);
  Future<void> cancel(String id);
}
