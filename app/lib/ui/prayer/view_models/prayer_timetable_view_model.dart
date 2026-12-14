import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../config/dependencies.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_timetable.dart';
import 'prayer_location_view_model.dart';

final prayerTimetableProvider =
    AsyncNotifierProvider.autoDispose<
      PrayerTimetableViewModel,
      PrayerTimetableViewData?
    >(PrayerTimetableViewModel.new, retry: (_, _) => null);

class PrayerTimetableViewData {
  const PrayerTimetableViewData({
    required this.timetable,
    required this.settings,
    required this.now,
    required this.followingToday,
    this.savingCorrection = false,
    this.correctionFailed = false,
  });

  final PrayerTimetable timetable;
  final PrayerCalculationSettings settings;
  final DateTime now;
  final bool followingToday;
  final bool savingCorrection;
  final bool correctionFailed;

  PrayerTimetableViewData copyWith({
    DateTime? now,
    bool? savingCorrection,
    bool? correctionFailed,
  }) => PrayerTimetableViewData(
    timetable: timetable,
    settings: settings,
    now: now ?? this.now,
    followingToday: followingToday,
    savingCorrection: savingCorrection ?? this.savingCorrection,
    correctionFailed: correctionFailed ?? this.correctionFailed,
  );
}

class PrayerTimetableViewModel extends AsyncNotifier<PrayerTimetableViewData?> {
  DateTime? _selectedDate;
  bool _correctionFailed = false;

  @override
  Future<PrayerTimetableViewData?> build() async {
    final lifecycle = ref;
    final repository = lifecycle.watch(prayerRepositoryProvider);
    final clock = lifecycle.watch(clockProvider);
    await lifecycle.watch(prayerCityProvider.future);
    if (!lifecycle.mounted) return null;

    final date = _selectedDate;
    final timetable = await repository.load(date: date);
    if (timetable == null || !lifecycle.mounted) return null;
    final settings = await repository.loadSettings();
    if (!lifecycle.mounted) return null;

    final now = clock();
    final zone = prayerTimeZone(timetable.city.timeZoneId);
    final today = _civilDate(now, zone);
    final rawSunset = timetable.entries[PrayerTime.maghrib]?.subtract(
      Duration(minutes: settings.offsets[PrayerTime.maghrib] ?? 0),
    );
    final sunset =
        timetable.date == today && rawSunset != null && rawSunset.isAfter(now)
        ? rawSunset
        : null;
    final next = timetable.nextPrayer?.at;
    final timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final data = state.asData?.value;
      if (data == null || data.savingCorrection) return;
      final tick = clock();
      final civilDate = _civilDate(tick, zone);
      if (civilDate != today ||
          (date == null && civilDate != timetable.date) ||
          (sunset != null && !tick.isBefore(sunset)) ||
          (next != null && !tick.isBefore(next))) {
        lifecycle.invalidateSelf();
      } else if (date == null && next != null && tick != data.now) {
        state = AsyncData(data.copyWith(now: tick));
      }
    });
    lifecycle.onDispose(timer.cancel);

    return PrayerTimetableViewData(
      timetable: timetable,
      settings: settings,
      now: now,
      followingToday: date == null,
      correctionFailed: _correctionFailed,
    );
  }

  void browseBy(int days) {
    final date = state.asData?.value?.timetable.date;
    if (date == null) return;
    _selectedDate = DateTime.utc(date.year, date.month, date.day + days);
    ref.invalidateSelf();
  }

  void showToday() {
    _selectedDate = null;
    ref.invalidateSelf();
  }

  void refresh() {
    if (state.asData?.value?.savingCorrection ?? false) return;
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
      return;
    }
    ref.invalidateSelf();
  }

  Future<void> saveCorrection(int correction) async {
    final data = state.asData?.value;
    if (data == null ||
        data.savingCorrection ||
        correction == data.settings.hijriCorrection) {
      return;
    }
    final lifecycle = ref;
    final saved = data.settings;
    _correctionFailed = false;
    state = AsyncData(
      data.copyWith(savingCorrection: true, correctionFailed: false),
    );
    try {
      await lifecycle
          .read(prayerRepositoryProvider)
          .saveSettings(
            PrayerCalculationSettings(
              method: saved.method,
              asrRule: saved.asrRule,
              highLatitudeRule: saved.highLatitudeRule,
              fajrAngle: saved.fajrAngle,
              ishaAngle: saved.ishaAngle,
              offsets: saved.offsets,
              hijriCorrection: correction,
            ),
          );
    } catch (_) {
      if (!lifecycle.mounted) return;
      _correctionFailed = true;
    }
    if (lifecycle.mounted) lifecycle.invalidateSelf();
  }
}

DateTime _civilDate(DateTime instant, tz.Location zone) {
  final local = tz.TZDateTime.from(instant, zone);
  return DateTime.utc(local.year, local.month, local.day);
}
