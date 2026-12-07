import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

void prayerRepositoryContract({
  required PrayerRepository Function() withoutCity,
  required PrayerRepository Function(DateTime now) withTashkentFixture,
}) {
  test('returns no timetable without a confirmed city', () async {
    final repository = withoutCity();

    expect(await repository.load(date: DateTime.utc(2026, 12, 6)), isNull);
  });

  test('defaults to Hanafi Asr and zero Hijri correction', () async {
    final settings = await withoutCity().loadSettings();

    expect(settings.asrRule, PrayerAsrRule.hanafi);
    expect(settings.hijriCorrection, 0);
  });

  test('reads today in Tashkent at its civil midnight', () async {
    final timetable = await withTashkentFixture(DateTime.utc(2026, 12, 6, 19))
        .load();

    expect(timetable?.city.name, 'Tashkent');
    expect(timetable?.date, DateTime.utc(2026, 12, 7));
  });

  test('returns next-day Fajr after Isha', () async {
    final timetable = await withTashkentFixture(
      DateTime.utc(2026, 12, 6, 13, 16),
    ).load(date: DateTime.utc(2026, 12, 6));

    expect(timetable?.nextPrayer, (
      prayer: PrayerTime.fajr,
      at: DateTime.utc(2026, 12, 7, 1, 10),
    ));
  });

  test('applies saved method, offset and Hijri correction', () async {
    final repository = withTashkentFixture(DateTime.utc(2026, 12, 6, 10, 13));
    await repository.saveSettings(
      PrayerCalculationSettings(method: PrayerMethod.muslimWorldLeague),
    );
    expect(
      (await repository.loadSettings()).method,
      PrayerMethod.muslimWorldLeague,
    );

    await repository.saveSettings(
      PrayerCalculationSettings(
        method: PrayerMethod.karachi,
        offsets: {PrayerTime.asr: 2},
        hijriCorrection: 1,
      ),
    );

    final settings = await repository.loadSettings();
    final timetable = await repository.load();
    final asr = DateTime.utc(2026, 12, 6, 10, 14);
    expect(settings.method, PrayerMethod.karachi);
    expect(settings.hijriCorrection, 1);
    expect(timetable?.entries[PrayerTime.asr], asr);
    expect(timetable?.nextPrayer, (prayer: PrayerTime.asr, at: asr));
  });
}
