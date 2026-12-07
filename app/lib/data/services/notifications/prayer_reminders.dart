import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

abstract interface class PrayerReminders {
  Future<PrayerReminderPreference> loadPreference(PrayerTime prayer);
  Future<void> savePreference(
    PrayerTime prayer,
    PrayerReminderPreference preference,
  );
  Future<PrayerReminderStatus> status();
  Future<void> openSettings(PrayerReminderRecovery recovery);
  Future<void> reconcile();
}

void checkReminderPrayer(PrayerTime prayer) {
  if (prayer == PrayerTime.sunrise) {
    throw ArgumentError.value(prayer, 'prayer', 'Sunrise has no reminder');
  }
}

void checkReminderPreference(PrayerReminderPreference preference) {
  if (preference.leadTime.isNegative) {
    throw ArgumentError.value(
      preference.leadTime,
      'leadTime',
      'Must be non-negative',
    );
  }
}
