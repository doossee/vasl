import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/data/services/widgets/prayer_widget_launch_channel.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshot_channel.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

const _testChannel = MethodChannel('uz.vasl.app/prayer_widget_test');

Map<String, Object?> _payload({
  String cityName = 'Tashkent',
  String? isha,
  String? nextPrayer = 'isha',
  String? nextAt,
  required String validUntil,
}) => {
  'version': 1,
  'destination': 'timetable',
  'cityId': 1512569,
  'cityName': cityName,
  'countryCode': 'UZ',
  'timeZoneId': 'Asia/Tashkent',
  'date': '2026-12-07T00:00:00.000Z',
  'entries': {
    'fajr': DateTime.utc(2026, 12, 7, 1, 6).millisecondsSinceEpoch,
    'sunrise': DateTime.utc(2026, 12, 7, 2, 29).millisecondsSinceEpoch,
    'dhuhr': DateTime.utc(2026, 12, 7, 7, 19).millisecondsSinceEpoch,
    'asr': DateTime.utc(2026, 12, 7, 10, 12).millisecondsSinceEpoch,
    'maghrib': DateTime.utc(2026, 12, 7, 11, 57).millisecondsSinceEpoch,
    'isha': DateTime.utc(2026, 12, 7, 13, 12).millisecondsSinceEpoch,
  },
  'nextPrayer': nextPrayer == null
      ? null
      : {
          'prayer': nextPrayer,
          'at': DateTime.parse(nextAt!).millisecondsSinceEpoch,
        },
  'validUntil': DateTime.parse(validUntil).millisecondsSinceEpoch,
};

String _json(Map<String, Object?> value) => jsonEncode(value);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final snapshots = PrayerWidgetSnapshotChannel(supported: true);

  Future<Map<String, Object?>> describe(
    String kind,
    String locale,
    DateTime now,
  ) async {
    final result = await _testChannel.invokeMapMethod<String, Object?>(
      'describe',
      {'kind': kind, 'locale': locale, 'now': now.millisecondsSinceEpoch},
    );
    return result!;
  }

  Future<Map<String, Object?>> measure(
    String kind,
    String locale,
    DateTime now,
    int width,
    int height, {
    double fontScale = 1,
  }) async {
    final result = await _testChannel.invokeMapMethod<String, Object?>(
      'measure',
      {
        'kind': kind,
        'locale': locale,
        'now': now.millisecondsSinceEpoch,
        'width': width,
        'height': height,
        'fontScale': fontScale,
      },
    );
    return result!;
  }

  testWidgets(
    'Android home widgets render states, locales and open the timetable',
    (tester) async {
      final original = await snapshots.read();
      addTearDown(() async {
        await _testChannel.invokeMethod<void>('setClock', {'now': null});
        await snapshots.publish(original);
      });
      final current = _payload(
        isha: '2026-12-07T13:12:00Z',
        nextAt: '2026-12-07T13:12:00Z',
        validUntil: '2026-12-07T13:12:00Z',
      );
      final noon = DateTime.utc(2026, 12, 7, 12);
      final expiry = DateTime.utc(2026, 12, 7, 13, 12);
      await _testChannel.invokeMethod<void>('setClock', {
        'now': noon.millisecondsSinceEpoch,
      });

      await snapshots.publish(null);
      final unavailable = await describe('next', 'en', noon);
      expect(unavailable['state'], 'unavailable');
      expect(unavailable['texts'], [
        'Prayer times unavailable. Open Vasl to choose a city.',
      ]);
      expect(
        unavailable['contentDescription'],
        'Prayer times unavailable. Open prayer timetable.',
      );
      expect(unavailable['clickable'], isTrue);

      await snapshots.publish(_json({...current, 'version': 2}));
      final unknownVersion = await describe('list', 'en', noon);
      expect(unknownVersion['state'], 'unavailable');
      expect(unknownVersion['texts'], [
        'Prayer times unavailable. Open Vasl to choose a city.',
      ]);

      await _testChannel.invokeMethod<void>('resetUpdateRequests');
      await snapshots.publish(_json(current));
      expect(await _testChannel.invokeMethod<int>('updateRequests'), 1);
      expect(
        await _testChannel.invokeMethod<int>('scheduledExpiry'),
        expiry.millisecondsSinceEpoch,
      );

      final next = await describe('next', 'en', noon);
      expect(next['state'], 'current');
      expect(next['texts'], ['Tashkent', 'Next prayer', 'Isha', '18:12']);
      expect(
        next['contentDescription'],
        'Next prayer: Isha at 18:12 in Tashkent. Open prayer timetable.',
      );
      expect(next['clickable'], isTrue);
      expect((await measure('next', 'en', noon, 180, 70))['clipped'], isFalse);
      expect(
        (await measure('next', 'en', noon, 267, 104, fontScale: 2))['clipped'],
        isFalse,
      );

      final list = await describe('list', 'en', noon);
      expect(list['state'], 'current');
      expect(list['texts'], [
        'Tashkent',
        'Fajr',
        '06:06',
        'Sunrise',
        '07:29',
        'Dhuhr',
        '12:19',
        'Asr',
        '15:12',
        'Maghrib',
        '16:57',
        'Isha',
        '18:12',
      ]);
      expect(
        list['contentDescription'],
        'Prayer times for Tashkent. Next prayer Isha at 18:12. Open prayer timetable.',
      );
      expect((await measure('list', 'en', noon, 250, 250))['clipped'], isFalse);
      expect(
        (await measure('list', 'en', noon, 360, 458, fontScale: 2))['clipped'],
        isFalse,
      );

      final beforeExpiry = await describe(
        'next',
        'en',
        DateTime.utc(2026, 12, 7, 13, 11, 59),
      );
      expect(beforeExpiry['state'], 'current');
      expect(beforeExpiry['texts'], contains('Isha'));

      final stale = await describe(
        'next',
        'en',
        DateTime.utc(2026, 12, 7, 13, 12),
      );
      expect(stale['state'], 'stale');
      expect(stale['texts'], [
        'Tashkent',
        'Out of date. Open Vasl to refresh.',
      ]);
      expect(stale['texts'], isNot(contains('Isha')));
      expect(
        stale['contentDescription'],
        'Prayer times are out of date for Tashkent. Open prayer timetable.',
      );
      expect(stale['clickable'], isTrue);

      final staleList = await describe(
        'list',
        'en',
        DateTime.utc(2026, 12, 7, 13, 12),
      );
      expect(staleList['state'], 'stale');
      expect(staleList['texts'], [
        'Tashkent',
        'Out of date. Open Vasl to refresh.',
        'Fajr',
        '06:06',
        'Sunrise',
        '07:29',
        'Dhuhr',
        '12:19',
        'Asr',
        '15:12',
        'Maghrib',
        '16:57',
        'Isha',
        '18:12',
      ]);
      expect(
        (await measure('list', 'en', expiry, 250, 250))['clipped'],
        isFalse,
      );
      expect(
        (await measure(
          'list',
          'en',
          expiry,
          360,
          458,
          fontScale: 2,
        ))['clipped'],
        isFalse,
      );

      await _testChannel.invokeMethod<void>('resetUpdateRequests');
      await _testChannel.invokeMethod<void>('setClock', {
        'now': expiry.millisecondsSinceEpoch,
      });
      await _testChannel.invokeMethod<void>('simulateExpiry');
      expect(await _testChannel.invokeMethod<int>('updateRequests'), 1);
      expect(await _testChannel.invokeMethod<int>('scheduledExpiry'), isNull);
      await _testChannel.invokeMethod<void>('setClock', {
        'now': noon.millisecondsSinceEpoch,
      });

      await snapshots.publish(
        _json(
          _payload(
            cityName: 'Samarkand',
            isha: '2026-12-07T13:17:00Z',
            nextAt: '2026-12-07T13:17:00Z',
            validUntil: '2026-12-07T13:17:00Z',
          ),
        ),
      );
      final updated = await describe('next', 'en', noon);
      expect(updated['texts'], ['Samarkand', 'Next prayer', 'Isha', '18:17']);

      await snapshots.publish(
        _json({
          ...current,
          'date': '2026-12-07T00:00:00.000Z',
          'nextPrayer': {
            'prayer': 'fajr',
            'at': DateTime.utc(2026, 12, 8, 1, 6).millisecondsSinceEpoch,
          },
          'validUntil': DateTime.utc(2026, 12, 7, 19).millisecondsSinceEpoch,
        }),
      );
      final afterIsha = await describe(
        'next',
        'en',
        DateTime.utc(2026, 12, 7, 13, 12),
      );
      expect(afterIsha['state'], 'current');
      expect(afterIsha['texts'], ['Tashkent', 'Next prayer', 'Fajr', '06:06']);

      await snapshots.publish(_json(current));
      final localized = await Future.wait([
        describe('next', 'ru', noon),
        describe('next', 'uz', noon),
        describe('next', 'uz_Cyrl', noon),
        describe('list', 'ru', noon),
      ]);
      expect(localized[0]['texts'], [
        'Tashkent',
        'Следующий намаз',
        'Иша',
        '18:12',
      ]);
      expect(
        localized[0]['contentDescription'],
        'Следующий намаз: Иша, 18:12, Tashkent. Открыть расписание намазов.',
      );
      expect(localized[1]['texts'], [
        'Tashkent',
        'Keyingi namoz',
        'Xufton',
        '18:12',
      ]);
      expect(localized[2]['texts'], [
        'Tashkent',
        'Кейинги намоз',
        'Хуфтон',
        '18:12',
      ]);
      expect(localized[3]['texts'], contains('Восход солнца'));

      expect(
        await _testChannel.invokeMethod<String>('tapDestination'),
        'timetable',
      );

      final launches = PrayerWidgetLaunchChannel(supported: true);
      addTearDown(launches.dispose);
      final opened = Completer<PrayerWidgetDestination>();
      final subscription = launches.watch().listen(opened.complete);
      addTearDown(subscription.cancel);
      await _testChannel.invokeMethod<void>('simulateWidgetTap');
      expect(
        await opened.future.timeout(const Duration(seconds: 10)),
        PrayerWidgetDestination.timetable,
      );
    },
  );
}
