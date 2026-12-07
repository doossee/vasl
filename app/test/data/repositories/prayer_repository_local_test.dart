import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/data/repositories/prayer_repository_local.dart';
import 'package:vasl/data/repositories/prayer_timetable_asset.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_location_repository_contract.dart' show tashkent;
import 'prayer_repository_contract.dart';

const PrayerCity _berlin = (
  id: 2950159,
  name: 'Berlin',
  countryCode: 'DE',
  administrativeCode: '16',
  latitude: 52.52437,
  longitude: 13.41053,
  timeZoneId: 'Europe/Berlin',
);

Map<PrayerTime, DateTime> _calculateFixture(
  PrayerCity city,
  DateTime date,
  PrayerCalculationSettings settings,
) {
  if (date == DateTime.utc(2026, 12, 7)) {
    return {
      PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10),
      PrayerTime.maghrib: DateTime.utc(2026, 12, 7, 11, 57),
    };
  }
  if (date == DateTime.utc(2026, 12, 6)) {
    return {
      PrayerTime.sunrise: DateTime.utc(2026, 12, 6, 2, 29),
      PrayerTime.dhuhr: DateTime.utc(2026, 12, 6, 7, 19),
      PrayerTime.asr: DateTime.utc(
        2026,
        12,
        6,
        10,
        settings.method == PrayerMethod.muslimWorldLeague ? 15 : 12,
      ),
      PrayerTime.maghrib: DateTime.utc(2026, 12, 6, 11, 57),
      PrayerTime.isha: DateTime.utc(2026, 12, 6, 13, 15),
    };
  }
  return {};
}

LocalPrayerRepository _open(
  DateTime now, {
  PrayerCity? city,
  _MemoryPreferences? preferences,
}) => LocalPrayerRepository(
  loadCity: () async => city,
  clock: () => now,
  preferences: preferences ?? _MemoryPreferences({}),
  calculate: _calculateFixture,
);

void main() {
  const sourceFixture = '''
{
  "start": "2026-12-07",
  "board": {"1512569": {"2026-12-07": [370,450,740,912,1016,1095]}},
  "regional": {"1512569": [[370,455,734,913,1018,1099],
                           [371,456,734,913,1018,1099]]}
}
''';

  test(
    'the Board day wins and the next prayer can use the following regional day',
    () async {
      final repository = LocalPrayerRepository(
        loadCity: () async => tashkent,
        clock: () => DateTime.utc(2026, 12, 7, 13, 16),
        preferences: _MemoryPreferences({}),
        loadRegionalTable: () async =>
            RegionalPrayerTable.decode(sourceFixture),
        calculate: _calculateFixture,
      );
      await repository.saveSettings(
        PrayerCalculationSettings(offsets: {PrayerTime.sunrise: 5}),
      );

      final day = await repository.load();

      expect(day?.source, PrayerTimetableSource.muslimBoard);
      expect(
        day?.entries[PrayerTime.sunrise],
        DateTime.utc(2026, 12, 7, 2, 35),
      );
      expect(day?.additionalTimes?.duha, DateTime.utc(2026, 12, 7, 2, 50));
      expect(day?.nextPrayer, (
        prayer: PrayerTime.fajr,
        at: DateTime.utc(2026, 12, 8, 1, 11),
      ));
      final regional = await repository.load(date: DateTime.utc(2026, 12, 8));
      expect(regional?.source, PrayerTimetableSource.regionalSnapshot);
      expect(
        regional?.entries[PrayerTime.fajr],
        DateTime.utc(2026, 12, 8, 1, 11),
      );
      expect(
        (await repository.load(date: DateTime.utc(2026, 12, 9)))?.source,
        PrayerTimetableSource.calculated,
      );
    },
  );

  test('explicit calculation overrides bypass the regional table', () async {
    final repository = LocalPrayerRepository(
      loadCity: () async => tashkent,
      clock: () => DateTime.utc(2026, 12, 7),
      preferences: _MemoryPreferences({}),
      loadRegionalTable: () async => RegionalPrayerTable.decode(sourceFixture),
      calculate: _calculateFixture,
    );
    for (final settings in [
      PrayerCalculationSettings(method: PrayerMethod.karachi),
      PrayerCalculationSettings(asrRule: PrayerAsrRule.standard),
      PrayerCalculationSettings(fajrAngle: 18),
    ]) {
      await repository.saveSettings(settings);
      final day = await repository.load();

      expect(day?.source, PrayerTimetableSource.calculated);
      expect(day?.entries[PrayerTime.fajr], DateTime.utc(2026, 12, 7, 1, 10));
    }
  });

  test('Uzbekistan Duha starts 20 minutes after base sunrise', () async {
    final repository = _open(DateTime.utc(2026, 12, 6), city: tashkent);
    await repository.saveSettings(
      PrayerCalculationSettings(offsets: {PrayerTime.sunrise: 5}),
    );

    final day = await repository.load();

    expect(day?.entries[PrayerTime.sunrise], DateTime.utc(2026, 12, 6, 2, 34));
    expect(day?.additionalTimes?.duha, DateTime.utc(2026, 12, 6, 2, 49));
    expect(day?.nextPrayer?.prayer, isNot(PrayerTime.sunrise));
  });

  test(
    'Duha is unavailable outside the reviewed rule or without sunrise',
    () async {
      final abroad = _open(DateTime.utc(2026, 12, 6), city: _berlin);
      final withoutSunrise = _open(DateTime.utc(2026, 12, 7), city: tashkent);

      expect((await abroad.load())?.additionalTimes?.duha, isNull);
      expect((await withoutSunrise.load())?.additionalTimes?.duha, isNull);
    },
  );

  test('night times use unadjusted sunset and the following dawn', () async {
    final repository = _open(DateTime.utc(2026, 12, 6, 11), city: tashkent);
    await repository.saveSettings(
      PrayerCalculationSettings(offsets: {PrayerTime.maghrib: 2}),
    );

    final times = (await repository.load())?.additionalTimes;

    expect(times?.middleOfNight, DateTime.utc(2026, 12, 6, 18, 33, 30));
    expect(times?.lastThird, DateTime.utc(2026, 12, 6, 20, 45, 40));
  });

  test('night times are unavailable when following dawn is absent', () async {
    final repository = _open(DateTime.utc(2026, 12, 7, 11), city: tashkent);

    expect((await repository.load())?.additionalTimes, isNull);
  });

  test(
    'the Hijri day advances at sunset and stays the same at midnight',
    () async {
      final before = _open(
        DateTime.utc(2026, 12, 6, 11, 56, 59),
        city: tashkent,
      );
      final atSunset = _open(DateTime.utc(2026, 12, 6, 11, 57), city: tashkent);
      final midnight = _open(DateTime.utc(2026, 12, 6, 19), city: tashkent);

      expect((await before.load())?.hijriDate, (year: 1448, month: 6, day: 25));
      expect((await atSunset.load())?.hijriDate, (
        year: 1448,
        month: 6,
        day: 26,
      ));
      final midnightTimetable = await midnight.load();
      expect(midnightTimetable?.date, DateTime.utc(2026, 12, 7));
      expect(midnightTimetable?.hijriDate, (year: 1448, month: 6, day: 26));
    },
  );

  test('the manual prayer offset does not change the Hijri boundary', () async {
    final repository = _open(DateTime.utc(2026, 12, 6, 11, 57), city: tashkent);
    await repository.saveSettings(
      PrayerCalculationSettings(
        offsets: {PrayerTime.maghrib: 2},
        hijriCorrection: 1,
      ),
    );

    final timetable = await repository.load();

    expect(timetable?.hijriDate, (year: 1448, month: 6, day: 27));
    expect(
      timetable?.entries[PrayerTime.maghrib],
      DateTime.utc(2026, 12, 6, 11, 59),
    );
  });

  test(
    'explicit daytime dates span the end of a civil Islamic leap year',
    () async {
      final repository = _open(DateTime.utc(2026, 12, 6), city: tashkent);
      final endOfYear = await repository.load(date: DateTime.utc(2026, 6, 16));
      final startOfYear = await repository.load(
        date: DateTime.utc(2026, 6, 17),
      );

      expect(endOfYear?.hijriDate, (year: 1447, month: 12, day: 30));
      expect(startOfYear?.hijriDate, (year: 1448, month: 1, day: 1));
      await repository.saveSettings(
        PrayerCalculationSettings(hijriCorrection: -1),
      );
      expect(
        (await repository.load(date: DateTime.utc(2026, 6, 17)))?.hijriDate,
        (year: 1447, month: 12, day: 30),
      );
    },
  );

  test(
    'saving a method refreshes both the daily list and the next prayer',
    () async {
      final repository = _open(
        DateTime.utc(2026, 12, 6, 10, 13),
        city: tashkent,
      );
      await repository.saveSettings(
        PrayerCalculationSettings(method: PrayerMethod.muslimWorldLeague),
      );
      final before = await repository.load();

      await repository.saveSettings(
        PrayerCalculationSettings(method: PrayerMethod.karachi),
      );
      final after = await repository.load();

      expect(
        before?.entries[PrayerTime.asr],
        DateTime.utc(2026, 12, 6, 10, 15),
      );
      expect(before?.nextPrayer?.prayer, PrayerTime.asr);
      expect(after?.entries[PrayerTime.asr], DateTime.utc(2026, 12, 6, 10, 12));
      expect(after?.nextPrayer, (
        prayer: PrayerTime.maghrib,
        at: DateTime.utc(2026, 12, 6, 11, 57),
      ));
    },
  );

  prayerRepositoryContract(
    withoutCity: () => _open(DateTime.utc(2026, 12, 6)),
    withTashkentFixture: (now) => _open(now, city: tashkent),
  );

  test('the selected city civil day honors daylight saving', () async {
    final repository = _open(DateTime.utc(2026, 3, 29, 22, 30), city: _berlin);

    expect((await repository.load())?.date, DateTime.utc(2026, 3, 30));
  });

  test(
    'settings survive reopening and failed writes retain prior values',
    () async {
      final storage = <String, String>{};
      final now = DateTime.utc(2026, 12, 6, 10, 13);
      LocalPrayerRepository reopen({bool failWrite = false}) => _open(
        now,
        city: tashkent,
        preferences: _MemoryPreferences(storage, failWrite: failWrite),
      );
      await reopen().saveSettings(
        PrayerCalculationSettings(
          method: PrayerMethod.custom,
          asrRule: PrayerAsrRule.standard,
          highLatitudeRule: PrayerHighLatitudeRule.seventhOfNight,
          fajrAngle: 18,
          ishaAngle: 17,
          offsets: {PrayerTime.asr: 2},
          hijriCorrection: -1,
        ),
      );

      await expectLater(
        reopen(failWrite: true).saveSettings(PrayerCalculationSettings()),
        throwsStateError,
      );

      final saved = await reopen().loadSettings();
      expect(saved.method, PrayerMethod.custom);
      expect(saved.asrRule, PrayerAsrRule.standard);
      expect(saved.highLatitudeRule, PrayerHighLatitudeRule.seventhOfNight);
      expect(saved.fajrAngle, 18);
      expect(saved.ishaAngle, 17);
      expect(saved.offsets, {PrayerTime.asr: 2});
      expect(saved.hijriCorrection, -1);
    },
  );
}

class _MemoryPreferences implements SharedPreferencesAsync {
  _MemoryPreferences(this._strings, {this.failWrite = false});

  final Map<String, String> _strings;
  final bool failWrite;

  @override
  Future<String?> getString(String key) async => _strings[key];

  @override
  Future<void> setString(String key, String value) async {
    if (failWrite) throw StateError('Write failed');
    _strings[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
