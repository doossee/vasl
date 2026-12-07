import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/notifications/prayer_reminders.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

const fajrPreference = PrayerReminderPreference(
  mode: PrayerReminderMode.vibration,
  leadTime: Duration(minutes: 10),
);
const dhuhrPreference = PrayerReminderPreference(
  mode: PrayerReminderMode.shortAdhan,
  leadTime: Duration(minutes: 5),
);
const PrayerReminderStatus restrictedAndroid = (
  supported: true,
  notificationsAllowed: true,
  exactAlarmsAllowed: false,
  batteryRestricted: true,
);

void prayerRemindersContract(PrayerReminders Function() create) {
  late PrayerReminders reminders;
  setUp(() => reminders = create());

  test('changing Fajr leaves Dhuhr enabled', () async {
    await reminders.savePreference(PrayerTime.fajr, fajrPreference);
    await reminders.savePreference(PrayerTime.dhuhr, dhuhrPreference);

    await reminders.savePreference(
      PrayerTime.fajr,
      const PrayerReminderPreference(),
    );

    final fajr = await reminders.loadPreference(PrayerTime.fajr);
    final dhuhr = await reminders.loadPreference(PrayerTime.dhuhr);
    expect(fajr.mode, PrayerReminderMode.off);
    expect(fajr.leadTime, Duration.zero);
    expect(dhuhr.mode, PrayerReminderMode.shortAdhan);
    expect(dhuhr.leadTime, const Duration(minutes: 5));
  });

  test('defaults to off with no lead time', () async {
    final fajr = await reminders.loadPreference(PrayerTime.fajr);
    expect(fajr.mode, PrayerReminderMode.off);
    expect(fajr.leadTime, Duration.zero);
  });

  test('sunrise has no reminder preference', () async {
    await expectLater(
      reminders.loadPreference(PrayerTime.sunrise),
      throwsArgumentError,
    );
    await expectLater(
      reminders.savePreference(PrayerTime.sunrise, fajrPreference),
      throwsArgumentError,
    );
  });

  test('returns independent notification, exact and battery states', () async {
    final status = await reminders.status();

    expect(status.supported, isTrue);
    expect(status.notificationsAllowed, isTrue);
    expect(status.exactAlarmsAllowed, isFalse);
    expect(status.batteryRestricted, isTrue);
  });
}
