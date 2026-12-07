import 'package:vasl/domain/models/prayer_timetable.dart';

enum PrayerWidgetDestination { timetable }

enum PrayerWidgetFreshness { unavailable, current, stale }

class PrayerWidgetSnapshot {
  PrayerWidgetSnapshot({
    required this.cityId,
    required this.cityName,
    required this.countryCode,
    required this.timeZoneId,
    required this.date,
    required Map<PrayerTime, DateTime> entries,
    required this.nextPrayer,
    required this.validUntil,
  }) : entries = Map.unmodifiable(entries);

  final int cityId;
  final String cityName;
  final String countryCode;
  final String timeZoneId;

  /// The selected city's civil date encoded at UTC midnight.
  final DateTime date;
  final Map<PrayerTime, DateTime> entries;
  final PrayerOccurrence? nextPrayer;
  final DateTime validUntil;
}

class PrayerWidgetState {
  const PrayerWidgetState(this.freshness, this.snapshot);

  factory PrayerWidgetState.at(PrayerWidgetSnapshot? snapshot, DateTime now) {
    if (snapshot == null) {
      return const PrayerWidgetState(PrayerWidgetFreshness.unavailable, null);
    }
    final freshness = now.isBefore(snapshot.validUntil)
        ? PrayerWidgetFreshness.current
        : PrayerWidgetFreshness.stale;
    return PrayerWidgetState(freshness, snapshot);
  }

  final PrayerWidgetFreshness freshness;
  final PrayerWidgetSnapshot? snapshot;
  PrayerWidgetDestination get destination => PrayerWidgetDestination.timetable;
}
