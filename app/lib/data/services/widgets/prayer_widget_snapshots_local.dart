import 'dart:async';
import 'dart:convert';

import 'package:timezone/timezone.dart' as tz;
import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/domain/models/prayer_civil_time.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

import 'prayer_widget_snapshots.dart';

Future<PrayerWidgetSnapshot?> loadPrayerWidgetSnapshot(
  PrayerRepository source,
) async {
  final timetable = await source.load();
  if (timetable == null) return null;

  final city = timetable.city;
  final date = timetable.date;
  final midnight = tz.TZDateTime(
    prayerTimeZone(city.timeZoneId),
    date.year,
    date.month,
    date.day + 1,
  ).toUtc();
  final next = timetable.nextPrayer;
  return PrayerWidgetSnapshot(
    cityId: city.id,
    cityName: city.name,
    countryCode: city.countryCode,
    timeZoneId: city.timeZoneId,
    date: date,
    entries: timetable.entries,
    nextPrayer: next,
    validUntil: next != null && next.at.isBefore(midnight) ? next.at : midnight,
  );
}

class LocalPrayerWidgetSnapshots implements PrayerWidgetSnapshots {
  LocalPrayerWidgetSnapshots({
    required this._clock,
    required this._load,
    required this._readPayload,
    required this._publish,
    required this._reportError,
  });

  final DateTime Function() _clock;
  final Future<PrayerWidgetSnapshot?> Function() _load;
  final Future<String?> Function() _readPayload;
  final Future<void> Function(String?) _publish;
  final void Function(Object, StackTrace) _reportError;
  Future<void> _previous = Future.value();
  Timer? _timer;
  bool _active = false;

  @override
  Future<PrayerWidgetState> read() async {
    final payload = await _readPayload();
    return PrayerWidgetState.at(
      payload == null ? null : _decode(payload),
      _clock(),
    );
  }

  @override
  Future<void> refresh() => _previous = _previous.then(
    (_) => _refresh(),
    onError: (Object _, StackTrace _) => _refresh(),
  );

  Future<void> resume() {
    _active = true;
    return refresh();
  }

  void pause() {
    _active = false;
    _timer?.cancel();
  }

  Future<void> _refresh() async {
    final snapshot = await _load();
    await _publish(snapshot == null ? null : _encode(snapshot));

    _timer?.cancel();
    if (_active && snapshot != null) {
      _timer = Timer(snapshot.validUntil.difference(_clock()), () {
        unawaited(refresh().catchError(_reportError));
      });
    }
  }
}

String _encode(PrayerWidgetSnapshot snapshot) {
  final next = snapshot.nextPrayer;
  return jsonEncode({
    'version': 1,
    'destination': PrayerWidgetDestination.timetable.name,
    'cityId': snapshot.cityId,
    'cityName': snapshot.cityName,
    'countryCode': snapshot.countryCode,
    'timeZoneId': snapshot.timeZoneId,
    'date': snapshot.date.toIso8601String(),
    'entries': snapshot.entries.map(
      (prayer, at) => MapEntry(prayer.name, at.millisecondsSinceEpoch),
    ),
    'nextPrayer': next == null
        ? null
        : {'prayer': next.prayer.name, 'at': next.at.millisecondsSinceEpoch},
    'validUntil': snapshot.validUntil.millisecondsSinceEpoch,
  });
}

PrayerWidgetSnapshot? _decode(String payload) {
  final json = jsonDecode(payload) as Map<String, Object?>;
  if (json['version'] != 1) return null;
  final entries = json['entries'] as Map<String, Object?>;
  final next = json['nextPrayer'] as Map<String, Object?>?;
  DateTime instant(Object? value) =>
      DateTime.fromMillisecondsSinceEpoch(value as int, isUtc: true);
  return PrayerWidgetSnapshot(
    cityId: json['cityId'] as int,
    cityName: json['cityName'] as String,
    countryCode: json['countryCode'] as String,
    timeZoneId: json['timeZoneId'] as String,
    date: DateTime.parse(json['date'] as String),
    entries: entries.map(
      (prayer, at) => MapEntry(PrayerTime.values.byName(prayer), instant(at)),
    ),
    nextPrayer: next == null
        ? null
        : (
            prayer: PrayerTime.values.byName(next['prayer'] as String),
            at: instant(next['at']),
          ),
    validUntil: instant(json['validUntil']),
  );
}
