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

const reminderLeadTimeOptions = [
  Duration.zero,
  Duration(minutes: 5),
  Duration(minutes: 10),
  Duration(minutes: 15),
  Duration(minutes: 30),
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
  Map<PrayerTime, PrayerReminderPreference> failed,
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
      failed: const <PrayerTime, PrayerReminderPreference>{},
    );
  }

  Future<void> selectMode(PrayerTime prayer, PrayerReminderMode mode) async {
    final choices = state.asData?.value;
    if (choices == null) return;
    final current = choices.preferences[prayer];
    if (current == null || current.mode == mode) return;
    await _save(
      prayer,
      PrayerReminderPreference(mode: mode, leadTime: current.leadTime),
    );
  }

  Future<void> selectLeadTime(PrayerTime prayer, Duration leadTime) async {
    final choices = state.asData?.value;
    if (choices == null) return;
    final current = choices.preferences[prayer];
    if (current == null || current.leadTime == leadTime) return;
    await _save(
      prayer,
      PrayerReminderPreference(mode: current.mode, leadTime: leadTime),
    );
  }

  Future<void> retrySave(PrayerTime prayer) async {
    final preference = state.asData?.value.failed[prayer];
    if (preference != null) await _save(prayer, preference);
  }

  Future<void> _save(
    PrayerTime prayer,
    PrayerReminderPreference preference,
  ) async {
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
        await service.savePreference(prayer, preference);
        preferences[prayer] = preference;
      } catch (_) {
        failed[prayer] = preference;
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
