import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshot_channel.dart';

const _countdownChannel = MethodChannel('uz.vasl.app/prayer_countdown_test');
const _widgetChannel = MethodChannel('uz.vasl.app/prayer_widget_test');

Map<String, Object?> _payload({
  String? nextPrayer = 'isha',
  String? nextAt,
  required String validUntil,
}) => {
  'version': 1,
  'destination': 'timetable',
  'cityId': 1512569,
  'cityName': 'Tashkent',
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final snapshots = PrayerWidgetSnapshotChannel(supported: true);

  Future<Map<String, Object?>> describe(String locale, DateTime now) async {
    final result = await _countdownChannel.invokeMapMethod<String, Object?>(
      'describe',
      {'locale': locale, 'now': now.millisecondsSinceEpoch},
    );
    return result!;
  }

  testWidgets('Android countdown notification presents and updates states', (
    tester,
  ) async {
    final original = await snapshots.read();
    addTearDown(() async {
      await _countdownChannel.invokeMethod<void>('cancel');
      await _countdownChannel.invokeMethod<void>('setStoredLocale', {
        'locale': null,
      });
      await _widgetChannel.invokeMethod<void>('setClock', {'now': null});
      await snapshots.publish(original);
    });
    final canScheduleExact =
        await _countdownChannel.invokeMethod<bool>('canScheduleExact') ?? false;
    final noon = DateTime.utc(2026, 12, 7, 12);
    final expiry = DateTime.utc(2026, 12, 7, 13, 12);
    await _widgetChannel.invokeMethod<void>('setClock', {
      'now': noon.millisecondsSinceEpoch,
    });
    final current = _payload(
      nextAt: '2026-12-07T13:12:00Z',
      validUntil: '2026-12-07T13:12:00Z',
    );

    await snapshots.publish(null);
    final unavailable = await describe('en', noon);
    expect(unavailable['state'], 'unavailable');
    expect(unavailable['title'], 'Prayer times unavailable');
    expect(unavailable['text'], 'Open Vasl to choose a city.');
    expect(unavailable['remainingMillis'], isNull);

    await snapshots.publish(jsonEncode(current));
    final next = await describe('en', noon);
    expect(next['state'], 'current');
    expect(next['title'], 'Next prayer: Isha');
    expect(next['text'], 'Tashkent · 18:12');
    expect(next['remainingMillis'], 72 * 60 * 1000);
    expect(next['chronometerDescription'], 'Time remaining');
    expect(next['liveCountdown'], canScheduleExact);
    if (canScheduleExact) {
      expect(next['fallbackText'], isNull);
      expect(
        next['contentDescription'],
        'Next prayer: Isha at 18:12 in Tashkent. Open prayer timetable. '
        'Time remaining: 1:12:00',
      );
    } else {
      expect(next['fallbackText'], '1:12:00 left');
      expect(
        next['contentDescription'],
        'Next prayer: Isha at 18:12 in Tashkent. Open prayer timetable. '
        '1:12:00 left',
      );
    }

    await _countdownChannel.invokeMethod<void>('setStoredLocale', {
      'locale': 'ru',
    });
    final storedRu = await _countdownChannel.invokeMapMethod<String, Object?>(
      'describeStored',
      {'now': noon.millisecondsSinceEpoch},
    );
    expect(storedRu!['title'], 'Следующий намаз: Иша');
    await _countdownChannel.invokeMethod<void>('setStoredLocale', {
      'locale': null,
    });
    final storedDefault = await _countdownChannel
        .invokeMapMethod<String, Object?>('describeStored', {
          'now': noon.millisecondsSinceEpoch,
        });
    expect(storedDefault!['title'], 'Next prayer: Isha');

    final stale = await describe('en', expiry);
    expect(stale['state'], 'stale');
    expect(stale['title'], 'Prayer times are out of date');
    expect(stale['text'], 'Open Vasl to refresh.');
    expect(stale['remainingMillis'], isNull);

    final ru = await describe('ru', noon);
    expect(ru['title'], 'Следующий намаз: Иша');
    expect(ru['text'], 'Tashkent · 18:12');
    expect(ru['chronometerDescription'], 'Осталось времени');
    final uz = await describe('uz', noon);
    expect(uz['title'], 'Keyingi namoz: Xufton');
    expect(uz['text'], 'Tashkent · 18:12');
    final uzCyrl = await describe('uz_Cyrl', noon);
    expect(uzCyrl['title'], 'Кейинги намоз: Хуфтон');

    await snapshots.publish(
      jsonEncode(
        _payload(
          nextAt: '2026-12-07T13:17:00Z',
          validUntil: '2026-12-07T13:17:00Z',
        ),
      ),
    );
    final updated = await describe('en', noon);
    expect(updated['text'], 'Tashkent · 18:17');

    await snapshots.publish(
      jsonEncode({
        ...current,
        'nextPrayer': {
          'prayer': 'fajr',
          'at': DateTime.utc(2026, 12, 8, 1, 6).millisecondsSinceEpoch,
        },
        'validUntil': DateTime.utc(2026, 12, 7, 19).millisecondsSinceEpoch,
      }),
    );
    final afterIsha = await describe('en', expiry);
    expect(afterIsha['state'], 'current');
    expect(afterIsha['title'], 'Next prayer: Fajr');
    expect(afterIsha['text'], 'Tashkent · 06:06');

    await snapshots.publish(jsonEncode(current));
    expect(
      await _countdownChannel.invokeMethod<String>('tapDestination'),
      'timetable',
    );
    final canNotify =
        await _countdownChannel.invokeMethod<bool>('canNotify') ?? false;
    final posted =
        await _countdownChannel.invokeMethod<bool>('update') ?? false;
    expect(posted, canNotify);
    final active = await _countdownChannel.invokeMapMethod<String, Object?>(
      'activeNotification',
    );
    if (canNotify) {
      expect(active!['exists'], isTrue);
      expect(active['title'], 'Next prayer: Isha');
      expect(active['text'], 'Tashkent · 18:12');
      expect(active['ongoing'], isTrue);
      expect(active['visibility'], 1);
      expect(active['channelId'], 'vasl_prayer_countdown');
      expect(active['silent'], isTrue);
      expect(active['hasContentIntent'], isTrue);
    } else {
      expect(active!['exists'], isFalse);
    }
  });
}
