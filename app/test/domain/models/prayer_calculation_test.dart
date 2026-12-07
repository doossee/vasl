import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/prayer_calculation.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

void main() {
  test('a polar day with no sunrise returns unavailable events', () {
    final city = (
      id: 3133895,
      name: 'Tromso',
      countryCode: 'NO',
      administrativeCode: '19',
      latitude: 69.65,
      longitude: 18.96,
      timeZoneId: 'Europe/Oslo',
    );
    final times = calculatePrayerTimes(
      city,
      DateTime.utc(2026, 6, 21),
      PrayerCalculationSettings(
        highLatitudeRule: PrayerHighLatitudeRule.middleOfNight,
      ),
    );

    expect(times, isEmpty);
  });

  test('Hanafi Asr occurs later and calculation methods change twilight', () {
    final date = DateTime.utc(2026, 12, 6);
    final hanafi = calculatePrayerTimes(
      tashkent,
      date,
      PrayerCalculationSettings(method: PrayerMethod.muslimWorldLeague),
    );
    final standardKarachi = calculatePrayerTimes(
      tashkent,
      date,
      PrayerCalculationSettings(
        method: PrayerMethod.karachi,
        asrRule: PrayerAsrRule.standard,
      ),
    );

    expect(hanafi.keys, unorderedEquals(PrayerTime.values));
    expect(
      hanafi.values,
      everyElement(isA<DateTime>().having((at) => at.isUtc, 'isUtc', isTrue)),
    );
    expect(
      hanafi[PrayerTime.asr]!.isAfter(standardKarachi[PrayerTime.asr]!),
      isTrue,
    );
    expect(hanafi[PrayerTime.isha], isNot(standardKarachi[PrayerTime.isha]));
  });
}
