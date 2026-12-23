import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/prayer_reminder.dart';
import '../../../domain/models/prayer_timetable.dart';

const reminderPrayers = [
  PrayerTime.fajr,
  PrayerTime.dhuhr,
  PrayerTime.asr,
  PrayerTime.maghrib,
  PrayerTime.isha,
];

final prayerReminderChoicesProvider =
    AsyncNotifierProvider.autoDispose<
      PrayerReminderChoicesViewModel,
      PrayerReminderChoices
    >(PrayerReminderChoicesViewModel.new, retry: (_, _) => null);

final prayerReminderStatusProvider =
    FutureProvider.autoDispose<PrayerReminderStatus>(
      (ref) => ref.watch(prayerRemindersProvider).status(),
      retry: (_, _) => null,
    );

final prayerReminderHasTimetableProvider = FutureProvider.autoDispose<bool>(
  (ref) async => await ref.watch(prayerRepositoryProvider).load() != null,
  retry: (_, _) => null,
);

final prayerReminderSettingsProvider =
    NotifierProvider.autoDispose<
      PrayerReminderSettingsViewModel,
      PrayerReminderSettingsState
    >(PrayerReminderSettingsViewModel.new);

typedef PrayerReminderChoices = ({
  Map<PrayerTime, PrayerReminderPreference> preferences,
  PrayerTime? saving,
  Map<PrayerTime, PrayerReminderMode> failed,
});

class PrayerReminderChoicesViewModel
    extends AsyncNotifier<PrayerReminderChoices> {
  @override
  Future<PrayerReminderChoices> build() async {
    final service = ref.watch(prayerRemindersProvider);
    final entries = await Future.wait([
      for (final prayer in reminderPrayers)
        Future.sync(() => service.loadPreference(prayer))
            .then((preference) => MapEntry(prayer, preference)),
    ]);
    return (
      preferences: Map.fromEntries(entries),
      saving: null,
      failed: const <PrayerTime, PrayerReminderMode>{},
    );
  }

  Future<void> selectMode(PrayerTime prayer, PrayerReminderMode mode) async {
    final choices = state.asData?.value;
    if (choices == null || choices.preferences[prayer]?.mode == mode) return;
    await _save(prayer, mode);
  }

  Future<void> retrySave(PrayerTime prayer) async {
    final mode = state.asData?.value.failed[prayer];
    if (mode != null) await _save(prayer, mode);
  }

  Future<void> _save(PrayerTime prayer, PrayerReminderMode mode) async {
    final choices = state.asData?.value;
    if (choices == null || choices.saving != null) return;
    final lifecycle = ref;
    final service = lifecycle.read(prayerRemindersProvider);
    // Keep the pending state if the route closes and reopens during the save.
    final lease = lifecycle.keepAlive();
    try {
      final failed = {...choices.failed}..remove(prayer);
      state = AsyncData((
        preferences: choices.preferences,
        saving: prayer,
        failed: Map.unmodifiable(failed),
      ));

      final preferences = {...choices.preferences};
      try {
        final current =
            preferences[prayer] ?? await service.loadPreference(prayer);
        if (!lifecycle.mounted) return;
        final preference = PrayerReminderPreference(
          mode: mode,
          leadTime: current.leadTime,
        );
        await service.savePreference(prayer, preference);
        preferences[prayer] = preference;
      } catch (_) {
        failed[prayer] = mode;
        // The write can succeed before delivery reconciliation fails. Only
        // show a confirmed mode again after reading it from the service.
        if (!lifecycle.mounted) return;
        try {
          preferences[prayer] = await service.loadPreference(prayer);
        } catch (_) {
          // Leave this mode unconfirmed until a retry reads it successfully.
          preferences.remove(prayer);
        }
      }
      if (lifecycle.mounted) {
        state = AsyncData((
          preferences: preferences,
          saving: null,
          failed: failed,
        ));
      }
    } finally {
      lease.close();
    }
  }
}

typedef PrayerReminderSettingsState = ({
  PrayerReminderRecovery? opening,
  PrayerReminderRecovery? failed,
});

class PrayerReminderSettingsViewModel
    extends Notifier<PrayerReminderSettingsState> {
  @override
  PrayerReminderSettingsState build() => (opening: null, failed: null);

  Future<void> open(PrayerReminderRecovery recovery) async {
    if (state.opening != null) return;
    final lifecycle = ref;
    final service = lifecycle.read(prayerRemindersProvider);
    state = (opening: recovery, failed: null);
    try {
      await service.openSettings(recovery);
      if (lifecycle.mounted) state = (opening: null, failed: null);
    } catch (_) {
      if (lifecycle.mounted) state = (opening: null, failed: recovery);
    }
  }
}
