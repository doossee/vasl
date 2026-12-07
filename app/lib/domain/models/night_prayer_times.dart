import 'package:vasl/domain/models/prayer_timetable.dart';

AdditionalPrayerTimes? nightPrayerTimes(DateTime? sunset, DateTime? dawn) {
  if (sunset == null || dawn == null || !dawn.isAfter(sunset)) return null;

  final night = dawn.difference(sunset).inMicroseconds;
  return (
    duha: null,
    middleOfNight: sunset.add(Duration(microseconds: night ~/ 2)),
    lastThird: dawn.subtract(Duration(microseconds: night ~/ 3)),
  );
}
