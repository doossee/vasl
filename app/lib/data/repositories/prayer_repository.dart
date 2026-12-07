import 'package:vasl/domain/models/prayer_timetable.dart';

abstract interface class PrayerRepository {
  /// Loads the confirmed city's timetable. With no [date], uses today in
  /// that city. A supplied civil [date] is encoded as UTC midnight.
  Future<PrayerTimetable?> load({DateTime? date});

  Future<PrayerCalculationSettings> loadSettings();

  /// Persists a complete replacement of the active calculation settings.
  Future<void> saveSettings(PrayerCalculationSettings settings);
}
