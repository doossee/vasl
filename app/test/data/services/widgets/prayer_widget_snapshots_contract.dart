import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshots.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

final widgetDay = DateTime.utc(2026, 12, 7);
final widgetMidnight = DateTime.utc(2026, 12, 7, 19);
final widgetIsha = DateTime.utc(2026, 12, 7, 13, 12);
final widgetFajr = DateTime.utc(2026, 12, 8, 1, 6);

PrayerWidgetSnapshot widgetSnapshot({
  DateTime? day,
  DateTime? isha,
  DateTime? validUntil,
  PrayerOccurrence? next,
}) => PrayerWidgetSnapshot(
  cityId: 1512569,
  cityName: 'Tashkent',
  countryCode: 'UZ',
  timeZoneId: 'Asia/Tashkent',
  date: day ?? widgetDay,
  entries: {PrayerTime.isha: isha ?? widgetIsha},
  nextPrayer: next ?? (prayer: PrayerTime.isha, at: isha ?? widgetIsha),
  validUntil: validUntil ?? widgetIsha,
);

void prayerWidgetSnapshotsContract(
  PrayerWidgetSnapshots Function(
    DateTime Function() clock,
    Future<PrayerWidgetSnapshot?> Function() load,
  )
  create,
) {
  late DateTime now;
  late PrayerWidgetSnapshot? source;
  late PrayerWidgetSnapshots snapshots;

  setUp(() {
    now = DateTime.utc(2026, 12, 7, 12);
    source = null;
    snapshots = create(() => now, () async => source);
  });

  test(
    'without a confirmed city the timetable destination is unavailable',
    () async {
      await snapshots.refresh();

      final state = await snapshots.read();
      expect(state.freshness, PrayerWidgetFreshness.unavailable);
      expect(state.destination, PrayerWidgetDestination.timetable);
      expect(state.snapshot, isNull);
    },
  );

  test('a settings refresh replaces the entry and next prayer', () async {
    source = widgetSnapshot();
    await snapshots.refresh();

    final adjusted = DateTime.utc(2026, 12, 7, 13, 17);
    source = widgetSnapshot(isha: adjusted, validUntil: adjusted);
    await snapshots.refresh();

    final state = await snapshots.read();
    expect(state.freshness, PrayerWidgetFreshness.current);
    expect(state.destination, PrayerWidgetDestination.timetable);
    expect(state.snapshot!.entries[PrayerTime.isha], adjusted);
    expect(state.snapshot!.nextPrayer, (prayer: PrayerTime.isha, at: adjusted));
  });

  test('last prayer expires at Isha and next refresh points to Fajr', () async {
    source = widgetSnapshot();
    await snapshots.refresh();

    now = widgetIsha;
    expect((await snapshots.read()).freshness, PrayerWidgetFreshness.stale);

    source = widgetSnapshot(
      next: (prayer: PrayerTime.fajr, at: widgetFajr),
      validUntil: widgetMidnight,
    );
    await snapshots.refresh();
    final state = await snapshots.read();
    expect(state.freshness, PrayerWidgetFreshness.current);
    expect(state.snapshot!.date, widgetDay);
    expect(state.snapshot!.nextPrayer, (
      prayer: PrayerTime.fajr,
      at: widgetFajr,
    ));
    expect(state.snapshot!.validUntil, widgetMidnight);
  });

  test(
    'city midnight expires the old table and refresh publishes the new day',
    () async {
      source = widgetSnapshot(
        next: (prayer: PrayerTime.fajr, at: widgetFajr),
        validUntil: widgetMidnight,
      );
      await snapshots.refresh();

      now = widgetMidnight;
      expect((await snapshots.read()).freshness, PrayerWidgetFreshness.stale);
      final nextDay = DateTime.utc(2026, 12, 8);
      source = widgetSnapshot(
        day: nextDay,
        next: (prayer: PrayerTime.fajr, at: widgetFajr),
        validUntil: widgetFajr,
      );
      await snapshots.refresh();

      final state = await snapshots.read();
      expect(state.freshness, PrayerWidgetFreshness.current);
      expect(state.snapshot!.date, nextDay);
    },
  );

  test('losing the confirmed city clears the published timetable', () async {
    source = widgetSnapshot();
    await snapshots.refresh();
    expect((await snapshots.read()).snapshot!.cityName, 'Tashkent');

    source = null;
    await snapshots.refresh();
    final state = await snapshots.read();
    expect(state.freshness, PrayerWidgetFreshness.unavailable);
    expect(state.snapshot, isNull);
  });
}
