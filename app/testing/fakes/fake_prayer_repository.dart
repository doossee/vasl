import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

typedef PrayerTimetableFixture = PrayerTimetable? Function(
  DateTime? date,
  PrayerCalculationSettings settings,
);

class FakePrayerRepository implements PrayerRepository {
  FakePrayerRepository(this._timetable);

  final PrayerTimetableFixture _timetable;
  PrayerCalculationSettings _settings = PrayerCalculationSettings();

  @override
  Future<PrayerTimetable?> load({DateTime? date}) async {
    return _timetable(date, _settings);
  }

  @override
  Future<PrayerCalculationSettings> loadSettings() async {
    return _settings;
  }

  @override
  Future<void> saveSettings(PrayerCalculationSettings settings) async {
    _settings = settings;
  }
}
