enum PrayerReminderMode { off, vibration, shortAdhan, fullAdhan }

enum PrayerReminderRecovery { notifications, exactAlarms, battery }

typedef PrayerReminderStatus = ({
  bool supported,
  bool notificationsAllowed,
  bool exactAlarmsAllowed,
  bool batteryRestricted,
});

class PrayerReminderPreference {
  const PrayerReminderPreference({
    this.mode = PrayerReminderMode.off,
    this.leadTime = Duration.zero,
  });

  final PrayerReminderMode mode;
  final Duration leadTime;

  DateTime triggerFor(DateTime prayerTime) => prayerTime.subtract(leadTime);
}
