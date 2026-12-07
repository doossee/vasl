import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_scheduler.dart';
import 'package:vasl/data/services/notifications/prayer_reminders_local.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../testing/fakes/fake_prayer_repository.dart';
import '../repositories/prayer_location_repository_contract.dart' show tashkent;
import 'prayer_reminders_contract.dart';

const _available = (
  supported: true,
  notificationsAllowed: true,
  exactAlarmsAllowed: true,
  batteryRestricted: false,
);

void main() {
  prayerRemindersContract(() {
    final fixture = _Fixture();
    fixture.scheduler.currentStatus = restrictedAndroid;
    return fixture.open();
  });

  test(
    'keeps one Fajr on repeat and replaces it when its time moves',
    () async {
      final fixture = _Fixture();
      final reminders = fixture.open();
      await reminders.savePreference(PrayerTime.fajr, fajrPreference);
      final id = 'vasl.prayer.2026-12-07.fajr';

      await Future.wait([reminders.reconcile(), reminders.reconcile()]);
      expect(fixture.scheduler.scheduled, [id]);
      expect(
        fixture.scheduler.alarms[id]?.at,
        DateTime.utc(2026, 12, 7, 0, 20),
      );

      fixture.fajrMinute = 45;
      await reminders.reconcile();
      expect(fixture.scheduler.alarms.keys, [id]);
      expect(
        fixture.scheduler.alarms[id]?.at,
        DateTime.utc(2026, 12, 7, 0, 35),
      );
    },
  );

  test(
    'covers seven civil dates starting at the confirmed city date',
    () async {
      final fixture = _Fixture()..days = 8;
      await fixture.open().savePreference(PrayerTime.fajr, fajrPreference);

      expect(fixture.scheduler.alarms.keys, [
        for (var day = 7; day <= 13; day++)
          'vasl.prayer.2026-12-${day.toString().padLeft(2, '0')}.fajr',
      ]);
    },
  );

  test('disabling Fajr only removes Fajr and survives reopening', () async {
    final fixture = _Fixture();
    var reminders = fixture.open();
    await reminders.savePreference(PrayerTime.fajr, fajrPreference);
    await reminders.savePreference(PrayerTime.dhuhr, dhuhrPreference);

    reminders = fixture.open();
    await reminders.savePreference(
      PrayerTime.fajr,
      const PrayerReminderPreference(),
    );

    expect(fixture.scheduler.alarms.keys, ['vasl.prayer.2026-12-07.dhuhr']);
    expect(
      (await fixture.open().loadPreference(PrayerTime.fajr)).mode,
      PrayerReminderMode.off,
    );
  });

  test(
    'permission loss clears prayer alarms and recovery restores them once',
    () async {
      final fixture = _Fixture();
      final reminders = fixture.open();
      await reminders.savePreference(PrayerTime.fajr, fajrPreference);

      fixture.scheduler.currentStatus = restrictedAndroid;
      await reminders.reconcile();
      expect(fixture.scheduler.alarms, isEmpty);

      await reminders.openSettings(PrayerReminderRecovery.exactAlarms);
      expect(
        fixture.scheduler.lastRecovery,
        PrayerReminderRecovery.exactAlarms,
      );

      fixture.scheduler.currentStatus = _available;
      await reminders.reconcile();
      await reminders.reconcile();
      expect(fixture.scheduler.alarms.keys, ['vasl.prayer.2026-12-07.fajr']);
    },
  );

  test('removes old reminders when the city becomes unavailable', () async {
    final fixture = _Fixture();
    final reminders = fixture.open();
    await reminders.savePreference(PrayerTime.fajr, fajrPreference);
    fixture.days = 0;

    await reminders.reconcile();
    expect(fixture.scheduler.alarms, isEmpty);
  });
}

class _Fixture {
  final scheduler = _Scheduler();
  final preferences = _MemoryPreferences();
  int fajrMinute = 30;
  int days = 1;

  LocalPrayerReminders open() => LocalPrayerReminders(
    timetable: FakePrayerRepository((date, _) {
      final civilDate = date ?? DateTime.utc(2026, 12, 7);
      if (civilDate.day >= 7 + days) return null;
      return PrayerTimetable(
        city: tashkent,
        date: civilDate,
        entries: {
          PrayerTime.fajr: civilDate.add(Duration(minutes: fajrMinute)),
          PrayerTime.dhuhr: civilDate.add(const Duration(hours: 7)),
        },
      );
    }),
    clock: () => DateTime.utc(2026, 12, 6, 23),
    preferences: preferences,
    scheduler: scheduler,
  );
}

class _Scheduler implements PrayerReminderScheduler {
  PrayerReminderStatus currentStatus = _available;
  PrayerReminderRecovery? lastRecovery;
  final alarms = <String, ScheduledPrayerReminder>{};
  final scheduled = <String>[];

  @override
  Future<PrayerReminderStatus> status() async => currentStatus;

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    lastRecovery = recovery;
  }

  @override
  Future<Map<String, ScheduledPrayerReminder>> pending() async =>
      Map.of(alarms);

  @override
  Future<void> schedule(String id, ScheduledPrayerReminder reminder) async {
    alarms[id] = reminder;
    scheduled.add(id);
  }

  @override
  Future<void> cancel(String id) async => alarms.remove(id);
}

class _MemoryPreferences implements SharedPreferencesAsync {
  final _values = <String, String>{};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }
}
