import 'dart:convert';

import 'package:vasl/domain/models/calendar.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

const regionalPrayerTimetableAsset = 'assets/prayer/uzbekistan-2026-2027.json';

typedef RegionalPrayerDay = ({
  PrayerTimetableSource source,
  List<int> localMinutes,
});

class RegionalPrayerTable {
  RegionalPrayerTable._(this._start, this._board, this._regional);

  factory RegionalPrayerTable.decode(String content) {
    final data = jsonDecode(content) as Map<String, Object?>;
    return RegionalPrayerTable._(
      DateTime.parse('${data['start']}T00:00:00Z'),
      data['board'] as Map<String, Object?>,
      data['regional'] as Map<String, Object?>,
    );
  }

  final DateTime _start;
  final Map<String, Object?> _board;
  final Map<String, Object?> _regional;

  RegionalPrayerDay? find(int cityId, DateTime civilDate) {
    final id = cityId.toString();
    final board = _board[id] as Map<String, Object?>?;
    final boardMinutes = _completeRow(board?[dayKey(civilDate)]);
    if (boardMinutes != null) {
      return (
        source: PrayerTimetableSource.muslimBoard,
        localMinutes: boardMinutes,
      );
    }

    final index = civilDate.difference(_start).inDays;
    final rows = _regional[id] as List<Object?>?;
    if (rows == null || index < 0 || index >= rows.length) return null;
    final regionalMinutes = _completeRow(rows[index]);
    if (regionalMinutes == null) return null;

    return (
      source: PrayerTimetableSource.regionalSnapshot,
      localMinutes: regionalMinutes,
    );
  }
}

List<int>? _completeRow(Object? value) {
  if (value is! List<Object?> || value.length != PrayerTime.values.length) {
    return null;
  }
  var previous = -1;
  for (final minute in value) {
    if (minute is! int || minute <= previous || minute >= 24 * 60) return null;
    previous = minute;
  }
  return List.unmodifiable(value.cast<int>());
}
