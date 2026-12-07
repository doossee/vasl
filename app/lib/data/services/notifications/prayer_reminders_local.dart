import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_reminder_scheduler.dart';
import 'prayer_reminders.dart';

class LocalPrayerReminders implements PrayerReminders {
  LocalPrayerReminders({
    required this._timetable,
    required this._clock,
    required this._preferences,
    required this._scheduler,
  });

  static const _civilDays = 7;
  static final _obligatoryPrayers = PrayerTime.values.where(
    (prayer) => prayer != PrayerTime.sunrise,
  );

  final PrayerRepository _timetable;
  final DateTime Function() _clock;
  final SharedPreferencesAsync _preferences;
  final PrayerReminderScheduler _scheduler;
  Future<void> _previous = Future.value();

  String _key(PrayerTime prayer) => 'settings.prayerReminder.${prayer.name}';

  @override
  Future<PrayerReminderPreference> loadPreference(PrayerTime prayer) async {
    checkReminderPrayer(prayer);
    final stored = await _preferences.getString(_key(prayer));
    if (stored == null) return const PrayerReminderPreference();
    final json = jsonDecode(stored) as Map<String, dynamic>;
    final preference = PrayerReminderPreference(
      mode: PrayerReminderMode.values.byName(json['mode'] as String),
      leadTime: Duration(microseconds: json['leadTimeMicros'] as int),
    );
    checkReminderPreference(preference);
    return preference;
  }

  @override
  Future<void> savePreference(
    PrayerTime prayer,
    PrayerReminderPreference preference,
  ) async {
    checkReminderPrayer(prayer);
    checkReminderPreference(preference);
    await _enqueue(() async {
      await _preferences.setString(
        _key(prayer),
        jsonEncode({
          'mode': preference.mode.name,
          'leadTimeMicros': preference.leadTime.inMicroseconds,
        }),
      );
      await _reconcile();
    });
  }

  @override
  Future<PrayerReminderStatus> status() => _scheduler.status();

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) =>
      _scheduler.openSettings(recovery);

  @override
  Future<void> reconcile() => _enqueue(_reconcile);

  Future<void> _enqueue(Future<void> Function() operation) {
    // Each caller receives its own failure. A later request can still retry.
    return _previous = _previous.then(
      (_) => operation(),
      onError: (Object _, StackTrace _) => operation(),
    );
  }

  Future<void> _reconcile() async {
    final access = await status();
    if (!access.supported) return;
    final desired = access.notificationsAllowed && access.exactAlarmsAllowed
        ? await _desired()
        : const <String, ScheduledPrayerReminder>{};
    final pending = await _scheduler.pending();
    for (final id in pending.keys) {
      if (!desired.containsKey(id)) await _scheduler.cancel(id);
    }
    for (final entry in desired.entries) {
      if (pending[entry.key] != entry.value) {
        await _scheduler.schedule(entry.key, entry.value);
      }
    }
  }

  Future<Map<String, ScheduledPrayerReminder>> _desired() async {
    final enabled = <PrayerTime, PrayerReminderPreference>{};
    for (final prayer in _obligatoryPrayers) {
      final preference = await loadPreference(prayer);
      if (preference.mode != PrayerReminderMode.off) {
        enabled[prayer] = preference;
      }
    }
    if (enabled.isEmpty) return {};

    final today = await _timetable.load();
    if (today == null) return {};
    final now = _clock().toUtc();
    final desired = <String, ScheduledPrayerReminder>{};

    for (var offset = 0; offset < _civilDays; offset++) {
      final date = today.date.add(Duration(days: offset));
      final day = offset == 0 ? today : await _timetable.load(date: date);
      if (day == null) continue;
      for (final entry in enabled.entries) {
        final prayerTime = day.entries[entry.key];
        if (prayerTime == null) continue;
        final trigger = entry.value.triggerFor(prayerTime);
        final at = DateTime.fromMillisecondsSinceEpoch(
          trigger.millisecondsSinceEpoch,
          isUtc: true,
        );
        if (!at.isAfter(now)) continue;

        final dateKey = date.toIso8601String().split('T').first;
        final id = 'vasl.prayer.$dateKey.${entry.key.name}';
        desired[id] = (at: at, mode: entry.value.mode);
      }
    }
    return desired;
  }
}
