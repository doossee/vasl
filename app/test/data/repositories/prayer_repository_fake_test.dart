import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../testing/fakes/fake_prayer_repository.dart';
import 'prayer_repository_contract.dart';

const PrayerCity _tashkent = (
  id: 1512569,
  name: 'Tashkent',
  countryCode: 'UZ',
  administrativeCode: '13',
  latitude: 41.26465,
  longitude: 69.21627,
  timeZoneId: 'Asia/Tashkent',
);

FakePrayerRepository _tashkentFixture(DateTime now) {
  return FakePrayerRepository((date, settings) {
    final sunday = DateTime.utc(2026, 12, 6);
    final monday = DateTime.utc(2026, 12, 7);
    final mondayFajr = DateTime.utc(2026, 12, 7, 1, 10);
    final sundayIsha = DateTime.utc(2026, 12, 6, 13, 15);
    if (date == sunday && now.isAfter(sundayIsha)) {
      return PrayerTimetable(
        city: _tashkent,
        date: sunday,
        entries: {PrayerTime.isha: sundayIsha},
        nextPrayer: (prayer: PrayerTime.fajr, at: mondayFajr),
      );
    }
    if (settings.method == PrayerMethod.karachi) {
      final asr = DateTime.utc(
        2026,
        12,
        6,
        10,
        12,
      ).add(Duration(minutes: settings.offsets[PrayerTime.asr] ?? 0));
      return PrayerTimetable(
        city: _tashkent,
        date: sunday,
        entries: {PrayerTime.asr: asr},
        nextPrayer: (prayer: PrayerTime.asr, at: asr),
      );
    }
    return PrayerTimetable(
      city: _tashkent,
      date: date ?? monday,
      entries: {PrayerTime.fajr: mondayFajr},
      nextPrayer: (prayer: PrayerTime.fajr, at: mondayFajr),
    );
  });
}

void main() {
  prayerRepositoryContract(
    withoutCity: () => FakePrayerRepository((_, _) => null),
    withTashkentFixture: _tashkentFixture,
  );

  test('the timetable provider can be overridden by consumers', () async {
    final fake = _tashkentFixture(DateTime.utc(2026, 12, 6, 19));
    final container = ProviderContainer(
      overrides: [prayerRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    final repository = container.read(prayerRepositoryProvider);

    expect(identical(repository, fake), isTrue);
    expect((await repository.load())?.city.name, 'Tashkent');
  });
}
