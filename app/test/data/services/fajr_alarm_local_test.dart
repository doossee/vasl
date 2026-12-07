import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/data/services/notifications/fajr_alarm_local.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_scheduler.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../testing/fakes/fake_prayer_repository.dart';
import '../repositories/prayer_location_repository_contract.dart' show tashkent;
import 'fajr_alarm_contract.dart';

void main() {
  fajrAlarmContract((clock, windows) {
    final scheduler = _Scheduler();
    return (
      service: _open(clock, windows, _Preferences(), scheduler),
      pending: () => scheduler.alarms[fajrWakeUpAlarmId],
      scheduleCount: () => scheduler.scheduleCount,
      setBlock: (block) => scheduler.block = block,
    );
  });

  test(
    'disabling preserves the 01:40 prayer reminder after reopening',
    () async {
      const reminderId = 'vasl.prayer.2026-12-07.fajr';
      final reminder = DateTime.utc(2026, 12, 7, 1, 40);
      final scheduler = _Scheduler()..alarms[reminderId] = reminder;
      final preferences = _Preferences();
      DateTime clock() => DateTime.utc(2026, 12, 7, 1);
      List<FajrAlarmWindow> windows() => [
        (
          fajr: DateTime.utc(2026, 12, 7, 1, 30),
          sunrise: DateTime.utc(2026, 12, 7, 2),
        ),
      ];
      var service = _open(clock, windows, preferences, scheduler);
      await service.save(
        const FajrAlarmPreference(enabled: true, offsetMinutes: 20),
      );

      service = _open(clock, windows, preferences, scheduler);
      final reopened = await service.read();
      expect(reopened.preference.enabled, isTrue);
      expect(reopened.preference.offsetMinutes, 20);
      await service.save(const FajrAlarmPreference(offsetMinutes: 20));
      expect(scheduler.alarms, {reminderId: reminder});
    },
  );

  test('a previous source date still has an alarm after midnight', () async {
    final scheduler = _Scheduler();
    final now = DateTime.utc(2026, 12, 6, 19);
    final repository = FakePrayerRepository((date, settings) {
      final source = date ?? DateTime.utc(2026, 12, 7);
      DateTime adjusted(PrayerTime prayer, Duration fromMidnight) => source
          .add(fromMidnight)
          .add(Duration(minutes: settings.offsets[prayer] ?? 0));

      return PrayerTimetable(
        city: tashkent,
        date: source,
        entries: {
          PrayerTime.fajr: adjusted(
            PrayerTime.fajr,
            const Duration(hours: 1, minutes: 30),
          ),
          PrayerTime.sunrise: adjusted(
            PrayerTime.sunrise,
            const Duration(hours: 2, minutes: 30),
          ),
        },
      );
    });
    await repository.saveSettings(
      PrayerCalculationSettings(
        offsets: {PrayerTime.fajr: 1080, PrayerTime.sunrise: 1080},
      ),
    );
    final service = LocalFajrAlarm(
      timetable: repository,
      clock: () => now,
      preferences: _Preferences(),
      scheduler: scheduler,
    );

    final state = await service.save(const FajrAlarmPreference(enabled: true));

    expect(state.next?.at, DateTime.utc(2026, 12, 6, 19, 40));
    expect(scheduler.alarms[fajrWakeUpAlarmId], state.next?.at);
  });

  test('permission revoked during scheduling is returned as state', () async {
    final scheduler = _Scheduler()..revokeOnSchedule = true;
    final service = _open(
      () => DateTime.utc(2026, 12, 7, 1),
      () => [
        (
          fajr: DateTime.utc(2026, 12, 7, 1, 30),
          sunrise: DateTime.utc(2026, 12, 7, 2),
        ),
      ],
      _Preferences(),
      scheduler,
    );
    final state = await service.save(const FajrAlarmPreference(enabled: true));
    expect(state.block, FajrAlarmBlock.exactAlarms);
    expect(scheduler.alarms, isEmpty);
  });
}

LocalFajrAlarm _open(
  DateTime Function() clock,
  List<FajrAlarmWindow> Function() windows,
  _Preferences preferences,
  _Scheduler scheduler,
) => LocalFajrAlarm(
  timetable: FakePrayerRepository((date, _) {
    final first = DateTime.utc(2026, 12, 7);
    final day = date ?? first;
    final index = day.difference(first).inDays;
    final values = windows();
    if (index < 0 || index >= values.length) return null;
    final window = values[index];
    return PrayerTimetable(
      city: tashkent,
      date: day,
      entries: {
        PrayerTime.fajr: ?window.fajr,
        PrayerTime.sunrise: ?window.sunrise,
      },
    );
  }),
  clock: clock,
  preferences: preferences,
  scheduler: scheduler,
);

class _Scheduler implements FajrAlarmScheduler {
  FajrAlarmBlock? block;
  bool revokeOnSchedule = false;
  int scheduleCount = 0;
  final alarms = <String, DateTime>{};

  @override
  Future<PrayerReminderStatus> status() async => (
    supported: block != FajrAlarmBlock.unsupported,
    notificationsAllowed: block != FajrAlarmBlock.notifications,
    exactAlarmsAllowed: block != FajrAlarmBlock.exactAlarms,
    batteryRestricted: false,
  );

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {}

  @override
  Future<DateTime?> pendingFajrAlarm() async => alarms[fajrWakeUpAlarmId];

  @override
  Future<void> scheduleFajrAlarm(DateTime at) async {
    if (revokeOnSchedule) {
      block = FajrAlarmBlock.exactAlarms;
      throw StateError('Exact alarm access revoked');
    }
    alarms[fajrWakeUpAlarmId] = at;
    scheduleCount++;
  }

  @override
  Future<void> cancelFajrAlarm() async => alarms.remove(fajrWakeUpAlarmId);
}

class _Preferences implements SharedPreferencesAsync {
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
