import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_civil_time.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'fajr_alarm.dart';
import 'prayer_reminder_scheduler.dart';

class LocalFajrAlarm implements FajrAlarm {
  LocalFajrAlarm({
    required this._timetable,
    required this._clock,
    required this._preferences,
    required this._scheduler,
    this._reportError,
  });

  static const _key = 'settings.fajrAlarm';
  final PrayerRepository _timetable;
  final DateTime Function() _clock;
  final SharedPreferencesAsync _preferences;
  final FajrAlarmScheduler _scheduler;
  final void Function(Object, StackTrace)? _reportError;
  Future<FajrAlarmState>? _previous;
  Timer? _midnight;
  bool _active = false;

  @override
  Future<FajrAlarmState> read() => _enqueue(() async {
    final preference = await _loadPreference();
    final today = await _timetable.load();
    return _readState(preference, today, await _scheduler.status());
  });

  @override
  Future<FajrAlarmState> save(FajrAlarmPreference preference) {
    RangeError.checkNotNegative(preference.offsetMinutes, 'offsetMinutes');
    return _enqueue(() async {
      await _preferences.setString(
        _key,
        jsonEncode({
          'enabled': preference.enabled,
          'offsetMinutes': preference.offsetMinutes,
        }),
      );
      return _reconcile(preference);
    });
  }

  @override
  Future<FajrAlarmState> reconcile() =>
      _enqueue(() async => _reconcile(await _loadPreference()));

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) =>
      _scheduler.openSettings(recovery);

  Future<void> resume() async {
    _active = true;
    await reconcile();
  }

  void pause() {
    _active = false;
    _midnight?.cancel();
  }

  Future<FajrAlarmState> _enqueue(Future<FajrAlarmState> Function() operation) {
    return _previous =
        _previous?.then(
          (_) => operation(),
          onError: (Object _, StackTrace _) => operation(),
        ) ??
        operation();
  }

  Future<FajrAlarmPreference> _loadPreference() async {
    final stored = await _preferences.getString(_key);
    if (stored == null) return const FajrAlarmPreference();
    final json = jsonDecode(stored) as Map<String, Object?>;
    return FajrAlarmPreference(
      enabled: json['enabled'] as bool,
      offsetMinutes: json['offsetMinutes'] as int,
    );
  }

  Future<FajrAlarmState> _reconcile(FajrAlarmPreference preference) async {
    final status = await _scheduler.status();
    final today = await _timetable.load();
    _refreshAtMidnight(today);
    final state = await _readState(preference, today, status);
    if (!status.supported) return state;

    final pending = await _scheduler.pendingFajrAlarm();
    final desired = preference.enabled && state.block == null
        ? state.next?.at
        : null;
    if (pending?.millisecondsSinceEpoch == desired?.millisecondsSinceEpoch) {
      return state;
    }
    if (desired == null) {
      await _scheduler.cancelFajrAlarm();
      return state;
    }

    try {
      await _scheduler.scheduleFajrAlarm(desired);
    } catch (_) {
      final block = _block(await _scheduler.status());
      if (block == null) rethrow;
      if (pending != null) await _scheduler.cancelFajrAlarm();
      return (
        preference: preference,
        maximumOffsetMinutes: state.maximumOffsetMinutes,
        next: state.next,
        block: block,
      );
    }
    return state;
  }

  Future<FajrAlarmState> _readState(
    FajrAlarmPreference preference,
    PrayerTimetable? today,
    PrayerReminderStatus status,
  ) async => (
    preference: preference,
    maximumOffsetMinutes: maxFajrAlarmOffset(
      today?.entries[PrayerTime.fajr],
      today?.entries[PrayerTime.sunrise],
    ),
    next: today == null ? null : await _next(today, preference.offsetMinutes),
    block: _block(status),
  );

  Future<FajrAlarmPreview?> _next(
    PrayerTimetable today,
    int offsetMinutes,
  ) async {
    final settings = await _timetable.loadSettings();
    final fajrAdjustment = settings.offsets[PrayerTime.fajr] ?? 0;
    // Search source dates relative to the adjusted trigger, not wall midnight.
    final reference = tz.TZDateTime.from(
      _clock().subtract(Duration(minutes: fajrAdjustment + offsetMinutes)),
      prayerTimeZone(today.city.timeZoneId),
    );
    final firstDate = DateTime.utc(
      reference.year,
      reference.month,
      reference.day - 1,
    );
    final afterCycle = DateTime.utc(
      firstDate.year + 1,
      firstDate.month,
      firstDate.day,
    );
    for (
      var date = firstDate;
      date.isBefore(afterCycle);
      date = date.add(const Duration(days: 1))
    ) {
      final day = date == today.date
          ? today
          : await _timetable.load(date: date);
      // A confirmation can change while the repository is loading another date.
      if (day == null) continue;
      if (day.city.id != today.city.id) return null;
      final preview = previewFajrAlarm(
        fajr: day.entries[PrayerTime.fajr],
        sunrise: day.entries[PrayerTime.sunrise],
        now: _clock(),
        offsetMinutes: offsetMinutes,
      );
      if (preview != null) return preview;
    }
    return null;
  }

  void _refreshAtMidnight(PrayerTimetable? today) {
    _midnight?.cancel();
    if (!_active || today == null) return;
    final zone = prayerTimeZone(today.city.timeZoneId);
    final local = tz.TZDateTime.from(_clock(), zone);
    final next = tz.TZDateTime(zone, local.year, local.month, local.day + 1);
    _midnight = Timer(next.difference(local), () {
      unawaited(reconcile().then<void>((_) {}, onError: _reportError));
    });
  }
}

FajrAlarmBlock? _block(PrayerReminderStatus status) {
  if (!status.supported) return FajrAlarmBlock.unsupported;
  if (!status.notificationsAllowed) return FajrAlarmBlock.notifications;
  if (!status.exactAlarmsAllowed) return FajrAlarmBlock.exactAlarms;
  return null;
}
