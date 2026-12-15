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
    this.savingSettings = false,
    this.correctionFailed = false,
  });

  final PrayerTimetable timetable;
  final PrayerCalculationSettings settings;
  final DateTime now;
  final bool followingToday;
  final bool savingSettings;
  final bool correctionFailed;

  PrayerTimetableViewData copyWith({
    DateTime? now,
    bool? savingSettings,
    bool? correctionFailed,
  }) => PrayerTimetableViewData(
    timetable: timetable,
    settings: settings,
    now: now ?? this.now,
    followingToday: followingToday,
    savingSettings: savingSettings ?? this.savingSettings,
    correctionFailed: correctionFailed ?? this.correctionFailed,
  );
}

class PrayerTimetableViewModel extends AsyncNotifier<PrayerTimetableViewData?> {
  DateTime? _selectedDate;
  late Ref _activeRef;
  bool _savingSettings = false;
  bool _correctionFailed = false;

  @override
  Future<PrayerTimetableViewData?> build() async {
    final lifecycle = ref;
    _activeRef = lifecycle;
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
      if (data == null || data.savingSettings) return;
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
      savingSettings: _savingSettings,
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
    if (_savingSettings) return;
    if (ref.read(prayerCityProvider).hasError) {
      ref.invalidate(prayerCityProvider);
      return;
    }
    ref.invalidateSelf();
  }

  Future<void> saveCorrection(int correction) async {
    final data = state.asData?.value;
    if (data == null ||
        _savingSettings ||
        correction == data.settings.hijriCorrection) {
      return;
    }
    final saved = data.settings;
    await _saveSettings(
      data,
      PrayerCalculationSettings(
        method: saved.method,
        asrRule: saved.asrRule,
        highLatitudeRule: saved.highLatitudeRule,
        fajrAngle: saved.fajrAngle,
        ishaAngle: saved.ishaAngle,
        offsets: saved.offsets,
        hijriCorrection: correction,
      ),
      savingCorrection: true,
    );
  }

  Future<bool> saveCalculationSettings(PrayerCalculationSettings draft) async {
    final data = state.asData?.value;
    if (data == null || _savingSettings) return false;
    return _saveSettings(
      data,
      PrayerCalculationSettings(
        method: draft.method,
        asrRule: draft.asrRule,
        highLatitudeRule: draft.highLatitudeRule,
        fajrAngle: draft.fajrAngle,
        ishaAngle: draft.ishaAngle,
        offsets: draft.offsets,
        hijriCorrection: data.settings.hijriCorrection,
      ),
    );
  }

  Future<bool> _saveSettings(
    PrayerTimetableViewData data,
    PrayerCalculationSettings settings, {
    bool savingCorrection = false,
  }) async {
    final repository = ref.read(prayerRepositoryProvider);
    _savingSettings = true;
    _correctionFailed = false;
    state = AsyncData(
      data.copyWith(savingSettings: true, correctionFailed: false),
    );
    try {
      await repository.saveSettings(settings);
      return true;
    } catch (_) {
      _correctionFailed = savingCorrection;
      return false;
    } finally {
      _savingSettings = false;
      if (_activeRef.mounted) _activeRef.invalidateSelf();
    }
  }
}

DateTime _civilDate(DateTime instant, tz.Location zone) {
  final local = tz.TZDateTime.from(instant, zone);
  return DateTime.utc(local.year, local.month, local.day);
}
