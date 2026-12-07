import 'package:vasl/domain/models/prayer_timetable.dart';

AdditionalPrayerTimes? additionalPrayerTimes({
  required DateTime? sunrise,
  required DateTime? dhuhr,
  required DateTime? sunset,
  required DateTime? dawn,
}) {
  final afterSunrise = sunrise?.add(const Duration(minutes: 20));
  final duha =
      afterSunrise != null && dhuhr != null && afterSunrise.isBefore(dhuhr)
      ? afterSunrise
      : null;

  if (sunset == null || dawn == null || !dawn.isAfter(sunset)) {
    return duha == null
        ? null
        : (duha: duha, middleOfNight: null, lastThird: null);
  }

  final night = dawn.difference(sunset).inMicroseconds;
  return (
    duha: duha,
    middleOfNight: sunset.add(Duration(microseconds: night ~/ 2)),
    lastThird: dawn.subtract(Duration(microseconds: night ~/ 3)),
  );
}
