import 'package:vasl/data/services/notifications/fajr_alarm.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';

class FakeFajrAlarm implements FajrAlarm {
  FakeFajrAlarm({required this.clock, required this.windows});

  final DateTime Function() clock;
  final Iterable<FajrAlarmWindow> Function() windows;
  FajrAlarmBlock? block;
  DateTime? pending;
  int scheduleCount = 0;
  PrayerReminderRecovery? openedSettings;
  FajrAlarmPreference _preference = const FajrAlarmPreference();

  @override
  Future<FajrAlarmState> read() async {
    final days = windows();
    final today = days.firstOrNull;
    final now = clock();
    FajrAlarmPreview? next;
    for (final day in days) {
      next = previewFajrAlarm(
        fajr: day.fajr,
        sunrise: day.sunrise,
        now: now,
        offsetMinutes: _preference.offsetMinutes,
      );
      if (next != null) break;
    }
    return (
      preference: _preference,
      maximumOffsetMinutes: maxFajrAlarmOffset(today?.fajr, today?.sunrise),
      next: next,
      block: block,
    );
  }

  @override
  Future<FajrAlarmState> save(FajrAlarmPreference preference) {
    RangeError.checkNotNegative(preference.offsetMinutes, 'offsetMinutes');
    _preference = preference;
    return reconcile();
  }

  @override
  Future<FajrAlarmState> reconcile() async {
    final state = await read();
    final desired = state.preference.enabled && state.block == null
        ? state.next?.at
        : null;
    if (desired != pending && desired != null) scheduleCount++;
    pending = desired;
    return state;
  }

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    openedSettings = recovery;
  }
}
