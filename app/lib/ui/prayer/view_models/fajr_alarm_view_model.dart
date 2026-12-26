import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../config/dependencies.dart';
import '../../../domain/models/fajr_alarm.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_reminder.dart';
import 'prayer_location_view_model.dart';

typedef FajrAlarmView = ({
  FajrAlarmState alarm,
  bool saving,
  bool unconfirmed,
  FajrAlarmPreference? failedSave,
  PrayerReminderRecovery? opening,
  PrayerReminderRecovery? failedRecovery,
});

final fajrAlarmViewProvider =
    AsyncNotifierProvider.autoDispose<FajrAlarmViewModel, FajrAlarmView>(
      FajrAlarmViewModel.new,
      retry: (_, _) => null,
    );

class FajrAlarmViewModel extends AsyncNotifier<FajrAlarmView> {
  Timer? _refreshTimer;
  String? _timeZoneId;
  DateTime Function()? _clock;

  @override
  Future<FajrAlarmView> build() async {
    ref.onDispose(() => _refreshTimer?.cancel());
    final service = ref.watch(fajrAlarmProvider);
    final clock = ref.watch(clockProvider);
    final city = await ref.watch(prayerCityProvider.future);
    final alarm = await service.reconcile();
    _timeZoneId = city?.timeZoneId;
    _clock = clock;
    if (ref.mounted) _scheduleRefresh(alarm);
    return (
      alarm: alarm,
      saving: false,
      unconfirmed: false,
      failedSave: null,
      opening: null,
      failedRecovery: null,
    );
  }

  Future<void> setEnabled(bool enabled) async {
    final view = state.asData?.value;
    if (view == null) return;
    await _save(
      FajrAlarmPreference(
        enabled: enabled,
        offsetMinutes: view.alarm.preference.offsetMinutes,
      ),
    );
  }

  Future<void> setOffset(int offsetMinutes) async {
    final view = state.asData?.value;
    if (view == null) return;
    await _save(
      FajrAlarmPreference(
        enabled: view.alarm.preference.enabled,
        offsetMinutes: offsetMinutes,
      ),
    );
  }

  Future<void> retrySave() async {
    final preference = state.asData?.value.failedSave;
    if (preference != null) await _save(preference);
  }

  Future<void> reload() async {
    final view = state.asData?.value;
    if (view == null || !view.unconfirmed) return;
    final lifecycle = ref;
    final service = lifecycle.read(fajrAlarmProvider);
    final lease = lifecycle.keepAlive();
    try {
      try {
        final alarm = await service.reconcile();
        if (lifecycle.mounted) {
          _scheduleRefresh(alarm);
          state = AsyncData((
            alarm: alarm,
            saving: false,
            unconfirmed: false,
            failedSave: null,
            opening: view.opening,
            failedRecovery: view.failedRecovery,
          ));
        }
      } catch (_) {
        if (lifecycle.mounted) {
          state = AsyncData((
            alarm: view.alarm,
            saving: false,
            unconfirmed: true,
            failedSave: view.failedSave,
            opening: view.opening,
            failedRecovery: view.failedRecovery,
          ));
        }
      }
    } finally {
      lease.close();
    }
  }

  Future<void> _save(FajrAlarmPreference preference) async {
    final view = state.asData?.value;
    if (view == null || view.saving || view.unconfirmed) return;
    final lifecycle = ref;
    final service = lifecycle.read(fajrAlarmProvider);
    // Keep pending and failed state across a route close and reopen.
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData((
        alarm: view.alarm,
        saving: true,
        unconfirmed: false,
        failedSave: null,
        opening: view.opening,
        failedRecovery: view.failedRecovery,
      ));
      try {
        final alarm = await service.save(preference);
        if (lifecycle.mounted) {
          _scheduleRefresh(alarm);
          state = AsyncData((
            alarm: alarm,
            saving: false,
            unconfirmed: false,
            failedSave: null,
            opening: view.opening,
            failedRecovery: view.failedRecovery,
          ));
        }
      } catch (_) {
        if (!lifecycle.mounted) return;
        FajrAlarmState? stored;
        try {
          stored = await service.read();
        } catch (_) {
          stored = null;
        }
        if (!lifecycle.mounted) return;
        if (stored == null) {
          _refreshTimer?.cancel();
          state = AsyncData((
            alarm: view.alarm,
            saving: false,
            unconfirmed: true,
            failedSave: preference,
            opening: view.opening,
            failedRecovery: view.failedRecovery,
          ));
        } else {
          _scheduleRefresh(stored);
          state = AsyncData((
            alarm: stored,
            saving: false,
            unconfirmed: false,
            failedSave: preference,
            opening: view.opening,
            failedRecovery: view.failedRecovery,
          ));
        }
      }
    } finally {
      lease.close();
    }
  }

  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    final view = state.asData?.value;
    if (view == null ||
        view.opening != null ||
        view.saving ||
        view.unconfirmed) {
      return;
    }
    final lifecycle = ref;
    final service = lifecycle.read(fajrAlarmProvider);
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData((
        alarm: view.alarm,
        saving: false,
        unconfirmed: false,
        failedSave: view.failedSave,
        opening: recovery,
        failedRecovery: null,
      ));
      try {
        await service.openSettings(recovery);
        if (lifecycle.mounted) {
          state = AsyncData((
            alarm: view.alarm,
            saving: false,
            unconfirmed: false,
            failedSave: view.failedSave,
            opening: null,
            failedRecovery: null,
          ));
        }
      } catch (_) {
        if (lifecycle.mounted) {
          state = AsyncData((
            alarm: view.alarm,
            saving: false,
            unconfirmed: false,
            failedSave: view.failedSave,
            opening: null,
            failedRecovery: recovery,
          ));
        }
      }
    } finally {
      lease.close();
    }
  }

  void _scheduleRefresh(FajrAlarmState alarm) {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    final clock = _clock;
    if (clock == null) return;
    final now = clock();
    final candidates = <DateTime>[if (alarm.next != null) alarm.next!.at];
    final zoneId = _timeZoneId;
    if (zoneId != null) {
      final zone = prayerTimeZone(zoneId);
      final local = tz.TZDateTime.from(now, zone);
      final nextMidnight = tz.TZDateTime(
        zone,
        local.year,
        local.month,
        local.day + 1,
      ).toUtc();
      if (nextMidnight.isAfter(now)) candidates.add(nextMidnight);
    }
    if (candidates.isEmpty) return;
    candidates.sort();
    final delay = candidates.first.difference(now);
    _refreshTimer = Timer(delay.isNegative ? Duration.zero : delay, () {
      if (ref.mounted) ref.invalidateSelf();
    });
  }
}
