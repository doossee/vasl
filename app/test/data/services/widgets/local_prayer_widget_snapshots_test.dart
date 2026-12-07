import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshots_local.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

import '../../../../testing/fakes/fake_prayer_repository.dart';
import 'prayer_widget_snapshots_contract.dart';

void main() {
  group('Local widget snapshot contract', () {
    prayerWidgetSnapshotsContract((clock, load) {
      String? payload;
      return LocalPrayerWidgetSnapshots(
        clock: clock,
        load: load,
        readPayload: () async => payload,
        publish: (value) async => payload = value,
        reportError: (error, stack) => fail('$error'),
      );
    });
  });

  test('snapshot survives reopening and excludes coordinates', () async {
    String? payload;
    LocalPrayerWidgetSnapshots open() => LocalPrayerWidgetSnapshots(
      clock: () => widgetDay,
      load: () async => widgetSnapshot(),
      readPayload: () async => payload,
      publish: (value) async => payload = value,
      reportError: (error, stack) => fail('$error'),
    );
    await open().refresh();

    final decoded = jsonDecode(payload!) as Map<String, dynamic>;
    expect(decoded['version'], 1);
    expect(decoded['destination'], 'timetable');
    expect(decoded, isNot(contains('latitude')));
    expect(decoded, isNot(contains('longitude')));
    expect((await open().read()).snapshot!.cityName, 'Tashkent');
  });

  testWidgets('active refresh follows Isha and the selected city midnight', (
    tester,
  ) async {
    final midnight = widgetMidnight;
    var now = widgetIsha.subtract(const Duration(seconds: 1));
    final repository = FakePrayerRepository((date, settings) {
      final day = now.isBefore(midnight)
          ? widgetDay
          : DateTime.utc(2026, 12, 8);
      return PrayerTimetable(
        city: (
          id: 1512569,
          name: 'Tashkent',
          countryCode: 'UZ',
          administrativeCode: '13',
          latitude: 41.26465,
          longitude: 69.21627,
          timeZoneId: 'Asia/Tashkent',
        ),
        date: day,
        entries: {PrayerTime.isha: widgetIsha},
        nextPrayer: now.isBefore(widgetIsha)
            ? (prayer: PrayerTime.isha, at: widgetIsha)
            : (prayer: PrayerTime.fajr, at: widgetFajr),
      );
    });
    String? payload;
    final snapshots = LocalPrayerWidgetSnapshots(
      clock: () => now,
      load: () => loadPrayerWidgetSnapshot(repository),
      readPayload: () async => payload,
      publish: (value) async => payload = value,
      reportError: (error, stack) => fail('$error'),
    );
    addTearDown(snapshots.pause);
    await snapshots.resume();
    expect((await snapshots.read()).snapshot?.validUntil, widgetIsha);

    now = widgetIsha;
    await tester.pump(const Duration(seconds: 1));
    final afterIsha = await snapshots.read();
    expect(afterIsha.freshness, PrayerWidgetFreshness.current);
    expect(afterIsha.snapshot!.nextPrayer, (
      prayer: PrayerTime.fajr,
      at: widgetFajr,
    ));
    expect(afterIsha.snapshot!.validUntil, midnight);

    now = midnight;
    await tester.pump(midnight.difference(widgetIsha));
    expect((await snapshots.read()).snapshot!.date, DateTime.utc(2026, 12, 8));

    snapshots.pause();
  });
}
