import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/fajr_alarm.dart';
import '../../../domain/models/prayer_reminder.dart';

typedef FajrAlarmView = ({
  FajrAlarmState alarm,
  bool saving,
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
  @override
  Future<FajrAlarmView> build() async {
    final alarm = await ref.watch(fajrAlarmProvider).reconcile();
    return (
      alarm: alarm,
      saving: false,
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

  Future<void> _save(FajrAlarmPreference preference) async {
    final view = state.asData?.value;
    if (view == null || view.saving) return;
    final lifecycle = ref;
    final service = lifecycle.read(fajrAlarmProvider);
    // Keep pending and failed state across a route close and reopen.
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData((
        alarm: view.alarm,
        saving: true,
        failedSave: null,
        opening: view.opening,
        failedRecovery: view.failedRecovery,
      ));
      try {
        final alarm = await service.save(preference);
        if (lifecycle.mounted) {
          state = AsyncData((
            alarm: alarm,
            saving: false,
            failedSave: null,
            opening: view.opening,
            failedRecovery: view.failedRecovery,
          ));
        }
      } catch (_) {
        if (!lifecycle.mounted) return;
        FajrAlarmState alarm;
        try {
          alarm = await service.read();
        } catch (_) {
          alarm = view.alarm;
        }
        if (!lifecycle.mounted) return;
        state = AsyncData((
          alarm: alarm,
          saving: false,
          failedSave: preference,
          opening: view.opening,
          failedRecovery: view.failedRecovery,
        ));
      }
    } finally {
      lease.close();
    }
  }

  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    final view = state.asData?.value;
    if (view == null || view.opening != null || view.saving) return;
    final lifecycle = ref;
    final service = lifecycle.read(fajrAlarmProvider);
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData((
        alarm: view.alarm,
        saving: false,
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
}
