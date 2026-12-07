import 'package:vasl/domain/models/prayer_city.dart';

enum PrayerTime { fajr, sunrise, dhuhr, asr, maghrib, isha }

enum PrayerMethod { localDefault, muslimWorldLeague, karachi, custom }

enum PrayerTimetableSource { calculated, muslimBoard, regionalSnapshot }

enum PrayerAsrRule { hanafi, standard }

enum PrayerHighLatitudeRule { middleOfNight, seventhOfNight, twilightAngle }

typedef HijriDate = ({int year, int month, int day});

typedef PrayerOccurrence = ({PrayerTime prayer, DateTime at});

typedef AdditionalPrayerTimes = ({
  DateTime? duha,
  DateTime? middleOfNight,
  DateTime? lastThird,
});

class PrayerCalculationSettings {
  PrayerCalculationSettings({
    this.method = PrayerMethod.localDefault,
    this.asrRule = PrayerAsrRule.hanafi,
    this.highLatitudeRule,
    this.fajrAngle,
    this.ishaAngle,
    Map<PrayerTime, int> offsets = const {},
    this.hijriCorrection = 0,
  }) : offsets = Map.unmodifiable(offsets) {
    RangeError.checkValueInInterval(hijriCorrection, -1, 1, 'hijriCorrection');
  }

  final PrayerMethod method;
  final PrayerAsrRule asrRule;
  final PrayerHighLatitudeRule? highLatitudeRule;
  final double? fajrAngle;
  final double? ishaAngle;
  final Map<PrayerTime, int> offsets;
  final int hijriCorrection;
}

class PrayerTimetable {
  PrayerTimetable({
    required this.city,
    required this.date,
    required Map<PrayerTime, DateTime> entries,
    this.source = PrayerTimetableSource.calculated,
    this.hijriDate,
    this.nextPrayer,
    this.additionalTimes,
  }) : entries = Map.unmodifiable(entries);

  final PrayerCity city;

  /// The selected city's civil date encoded as UTC midnight.
  final DateTime date;
  final PrayerTimetableSource source;
  final HijriDate? hijriDate;

  /// The available events for [date], represented as UTC instants.
  final Map<PrayerTime, DateTime> entries;
  final PrayerOccurrence? nextPrayer;
  final AdditionalPrayerTimes? additionalTimes;
}
