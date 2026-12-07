import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as zone_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:vasl/domain/models/additional_prayer_times.dart';
import 'package:vasl/domain/models/hijri_calendar.dart';
import 'package:vasl/domain/models/prayer_calculation.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_repository.dart';
import 'prayer_timetable_asset.dart';

final _getLocation = _initializeZones();

tz.Location Function(String) _initializeZones() {
  zone_data.initializeTimeZones();
  return tz.getLocation;
}

class LocalPrayerRepository implements PrayerRepository {
  LocalPrayerRepository({
    required this._loadCity,
    required this._clock,
    required this._preferences,
    this._calculate = calculatePrayerTimes,
    this._loadRegionalTable,
    this._onChanged,
  });

  static const _settingsKey = 'settings.prayerCalculation';

  final Future<PrayerCity?> Function() _loadCity;
  final DateTime Function() _clock;
  final SharedPreferencesAsync _preferences;
  final DailyPrayerCalculator _calculate;
  final Future<RegionalPrayerTable> Function()? _loadRegionalTable;
  final Future<void> Function()? _onChanged;

  @override
  Future<PrayerTimetable?> load({DateTime? date}) async {
    final city = await _loadCity();
    if (city == null) return null;

    final settings = await loadSettings();
    final zone = _getLocation(city.timeZoneId);
    final now = _clock().toUtc();
    final currentDay = _civilDate(now, zone);
    final displayedDay = date ?? currentDay;
    final useTable =
        city.countryCode == 'UZ' &&
        settings.method == PrayerMethod.localDefault &&
        settings.asrRule == PrayerAsrRule.hanafi &&
        settings.highLatitudeRule == null &&
        settings.fajrAngle == null &&
        settings.ishaAngle == null;
    final table = useTable ? await _loadRegionalTable?.call() : null;
    final displayedRow = table?.find(city.id, displayedDay);
    final dailyTimes = <DateTime, Map<PrayerTime, DateTime>>{};

    Map<PrayerTime, DateTime> calculate(DateTime day) {
      return dailyTimes.putIfAbsent(day, () {
        final row = day == displayedDay
            ? displayedRow
            : table?.find(city.id, day);
        if (row == null) return _calculate(city, day, settings);

        return {
          for (final prayer in PrayerTime.values)
            prayer: _inZone(day, zone, row.localMinutes[prayer.index]),
        };
      });
    }

    Duration offset(PrayerTime prayer) =>
        Duration(minutes: settings.offsets[prayer] ?? 0);

    final baseEntries = calculate(displayedDay);
    final entries = {
      for (final entry in baseEntries.entries)
        entry.key: entry.value.add(offset(entry.key)),
    };

    PrayerOccurrence? next;
    for (final prayer in PrayerTime.values) {
      if (prayer == PrayerTime.sunrise) continue;
      final adjustment = offset(prayer);

      // Compare the unadjusted events to the shifted clock. This includes
      // events whose manual offset moves them across a civil-day boundary.
      final reference = _civilDate(now.subtract(adjustment), zone);
      for (var day = -1; day <= 1; day++) {
        final raw = calculate(
          DateTime.utc(reference.year, reference.month, reference.day + day),
        )[prayer];
        if (raw == null) continue;

        final at = raw.add(adjustment);
        if (at.isAfter(now) && (next == null || at.isBefore(next.at))) {
          next = (prayer: prayer, at: at);
        }
      }
    }

    final sunset = baseEntries[PrayerTime.maghrib];
    final followingDay = DateTime.utc(
      displayedDay.year,
      displayedDay.month,
      displayedDay.day + 1,
    );
    final additional = additionalPrayerTimes(
      sunrise: city.countryCode == 'UZ'
          ? baseEntries[PrayerTime.sunrise]
          : null,
      dhuhr: baseEntries[PrayerTime.dhuhr],
      sunset: sunset,
      dawn: sunset == null ? null : calculate(followingDay)[PrayerTime.fajr],
    );
    final afterSunset =
        displayedDay == currentDay && sunset != null && !now.isBefore(sunset);
    final hijriDay = DateTime.utc(
      displayedDay.year,
      displayedDay.month,
      displayedDay.day + (afterSunset ? 1 : 0) + settings.hijriCorrection,
    );

    return PrayerTimetable(
      city: city,
      date: displayedDay,
      source: displayedRow?.source ?? PrayerTimetableSource.calculated,
      hijriDate: islamicCivilDate(hijriDay),
      entries: entries,
      nextPrayer: next,
      additionalTimes: additional,
    );
  }

  @override
  Future<PrayerCalculationSettings> loadSettings() async {
    final saved = await _preferences.getString(_settingsKey);
    if (saved == null) return PrayerCalculationSettings();

    final fields = jsonDecode(saved) as Map<String, Object?>;
    final highLatitudeRule = fields['highLatitudeRule'] as String?;
    final offsets = fields['offsets'] as Map<String, Object?>;
    return PrayerCalculationSettings(
      method: PrayerMethod.values.byName(fields['method'] as String),
      asrRule: PrayerAsrRule.values.byName(fields['asrRule'] as String),
      highLatitudeRule: highLatitudeRule == null
          ? null
          : PrayerHighLatitudeRule.values.byName(highLatitudeRule),
      fajrAngle: (fields['fajrAngle'] as num?)?.toDouble(),
      ishaAngle: (fields['ishaAngle'] as num?)?.toDouble(),
      offsets: {
        for (final entry in offsets.entries)
          PrayerTime.values.byName(entry.key): entry.value as int,
      },
      hijriCorrection: fields['hijriCorrection'] as int,
    );
  }

  @override
  Future<void> saveSettings(PrayerCalculationSettings settings) async {
    await _preferences.setString(
      _settingsKey,
      jsonEncode({
        'method': settings.method.name,
        'asrRule': settings.asrRule.name,
        'highLatitudeRule': settings.highLatitudeRule?.name,
        'fajrAngle': settings.fajrAngle,
        'ishaAngle': settings.ishaAngle,
        'offsets': {
          for (final entry in settings.offsets.entries)
            entry.key.name: entry.value,
        },
        'hijriCorrection': settings.hijriCorrection,
      }),
    );
    await _onChanged?.call();
  }
}

DateTime _civilDate(DateTime instant, tz.Location zone) {
  final local = tz.TZDateTime.from(instant, zone);
  return DateTime.utc(local.year, local.month, local.day);
}

DateTime _inZone(DateTime civilDay, tz.Location zone, int minute) {
  return tz.TZDateTime(
    zone,
    civilDay.year,
    civilDay.month,
    civilDay.day,
    minute ~/ 60,
    minute % 60,
  ).toUtc();
}
