import 'package:vasl/data/services/notifications/prayer_reminders.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

class FakePrayerReminders implements PrayerReminders {
  FakePrayerReminders({required this.currentStatus});

  PrayerReminderStatus currentStatus;
  PrayerReminderRecovery? lastRecovery;
  int reconciliations = 0;
  final _preferences = <PrayerTime, PrayerReminderPreference>{};

  @override
  Future<PrayerReminderPreference> loadPreference(PrayerTime prayer) async {
    checkReminderPrayer(prayer);
    return _preferences[prayer] ?? const PrayerReminderPreference();
  }

  @override
  Future<void> savePreference(
    PrayerTime prayer,
    PrayerReminderPreference preference,
  ) async {
    checkReminderPrayer(prayer);
    checkReminderPreference(preference);
    _preferences[prayer] = preference;
    await reconcile();
  }

  @override
  Future<PrayerReminderStatus> status() async => currentStatus;

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    lastRecovery = recovery;
  }

  @override
  Future<void> reconcile() async {
    reconciliations++;
  }
}
