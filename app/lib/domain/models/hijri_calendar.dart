import 'dart:math' as math;

import 'package:vasl/domain/models/prayer_timetable.dart';

final _unixEpoch = DateTime.utc(1970);
const _unixEpochJulianDay = 2440588;
const _islamicCivilEpochJulianDay = 1948440;
const _daysInThirtyIslamicYears = 10631;

HijriDate? islamicCivilDate(DateTime civilDay) {
  final days =
      civilDay.difference(_unixEpoch).inDays +
      _unixEpochJulianDay -
      _islamicCivilEpochJulianDay;
  if (days < 0) return null;

  // The tabular civil calendar has 11 leap years in each 30-year cycle.
  final year = (30 * days + 10646) ~/ _daysInThirtyIslamicYears;
  final firstDayOfYear = 354 * (year - 1) + (3 + 11 * year) ~/ 30;
  final dayOfYear = days - firstDayOfYear;
  final month = math.min(12, (2 * dayOfYear) ~/ 59 + 1);
  final firstDayOfMonth = (59 * (month - 1) + 1) ~/ 2;
  return (year: year, month: month, day: dayOfYear - firstDayOfMonth + 1);
}
