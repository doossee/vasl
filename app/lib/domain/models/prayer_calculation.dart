import 'package:adhan/adhan.dart' as adhan;
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

typedef DailyPrayerCalculator = Map<PrayerTime, DateTime> Function(
  PrayerCity city,
  DateTime date,
  PrayerCalculationSettings settings,
);

Map<PrayerTime, DateTime> calculatePrayerTimes(
  PrayerCity city,
  DateTime date,
  PrayerCalculationSettings settings,
) {
  final method = switch (settings.method) {
    PrayerMethod.karachi => adhan.CalculationMethod.karachi,
    PrayerMethod.localDefault ||
    PrayerMethod.muslimWorldLeague ||
    PrayerMethod.custom => adhan.CalculationMethod.muslim_world_league,
  };
  final parameters = method.getParameters()
    ..madhab = switch (settings.asrRule) {
      PrayerAsrRule.hanafi => adhan.Madhab.hanafi,
      PrayerAsrRule.standard => adhan.Madhab.shafi,
    };

  final fajrAngle = settings.fajrAngle;
  if (fajrAngle != null) parameters.fajrAngle = fajrAngle;
  final ishaAngle = settings.ishaAngle;
  if (ishaAngle != null) parameters.ishaAngle = ishaAngle;

  parameters.highLatitudeRule = switch (settings.highLatitudeRule) {
    null => parameters.highLatitudeRule,
    PrayerHighLatitudeRule.middleOfNight =>
      adhan.HighLatitudeRule.middle_of_the_night,
    PrayerHighLatitudeRule.seventhOfNight =>
      adhan.HighLatitudeRule.seventh_of_the_night,
    PrayerHighLatitudeRule.twilightAngle =>
      adhan.HighLatitudeRule.twilight_angle,
  };

  final adhan.PrayerTimes times;
  try {
    times = adhan.PrayerTimes.utc(
      adhan.Coordinates(city.latitude, city.longitude),
      adhan.DateComponents(date.year, date.month, date.day),
      parameters,
    );
  } on ArgumentError catch (error) {
    // Adhan cannot construct the day's timetable when solar events are absent.
    if (error.message != 'value should not be infinite or NaN') rethrow;
    return const {};
  }

  return {
    PrayerTime.fajr: times.fajr.toUtc(),
    PrayerTime.sunrise: times.sunrise.toUtc(),
    PrayerTime.dhuhr: times.dhuhr.toUtc(),
    PrayerTime.asr: times.asr.toUtc(),
    PrayerTime.maghrib: times.maghrib.toUtc(),
    PrayerTime.isha: times.isha.toUtc(),
  };
}
