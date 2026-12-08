import 'dart:convert';
import 'dart:typed_data';

import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_journal_repository_stored.dart';

class DriftPrayerJournalRepository extends StoredPrayerJournalRepository {
  DriftPrayerJournalRepository(
    this._database, {
    required super.clock,
    required super.timetable,
    required this._protect,
    required this._unprotect,
  });

  final AppDatabase _database;
  final Future<Uint8List> Function(Uint8List) _protect;
  final Future<Uint8List?> Function(Uint8List) _unprotect;

  @override
  Future<PrayerJournalEntries> readEntries() async {
    final row = await _database
        .select(_database.prayerJournalVaults)
        .getSingleOrNull();
    if (row == null) return PrayerJournalEntries();
    final opened = await _unprotect(row.payload);
    if (opened == null) return PrayerJournalEntries();
    return _decode(opened);
  }

  @override
  Future<void> changeEntries(void Function(PrayerJournalEntries) change) =>
      _database.transaction(() async {
        final entries = await readEntries();
        change(entries);
        final sealed = await _protect(_encode(entries));
        await _database
            .into(_database.prayerJournalVaults)
            .insertOnConflictUpdate(PrayerJournalVault(id: 1, payload: sealed));
      });
}

Uint8List _encode(PrayerJournalEntries entries) => utf8.encode(
  jsonEncode({
    'marks': {
      for (final entry in entries.marks.entries)
        _dayKey(entry.key): {
          for (final mark in entry.value.entries)
            mark.key.name: mark.value.name,
        },
    },
    'exemptions': {
      for (final entry in entries.exemptions.values)
        _dayKey(entry.firstDay): _optionalDayKey(entry.lastExemptDay),
    },
    'missedFasts': {
      for (final entry in entries.missedFasts.values)
        _dayKey(entry.missedDay): {
          'reason': entry.reason,
          'makeUpDay': _optionalDayKey(entry.makeUpDay),
        },
    },
  }),
);

PrayerJournalEntries _decode(Uint8List data) {
  final json = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
  final entries = PrayerJournalEntries();
  for (final entry in (json['marks'] as Map<String, dynamic>).entries) {
    entries.marks[_readDay(entry.key)] = {
      for (final mark in (entry.value as Map<String, dynamic>).entries)
        PrayerTime.values.byName(mark.key): PrayerMark.values.byName(
          mark.value as String,
        ),
    };
  }
  for (final entry in (json['exemptions'] as Map<String, dynamic>).entries) {
    final day = _readDay(entry.key);
    entries.exemptions[day] = (
      firstDay: day,
      lastExemptDay: _readOptionalDay(entry.value as String?),
    );
  }
  for (final entry in (json['missedFasts'] as Map<String, dynamic>).entries) {
    final day = _readDay(entry.key);
    final value = entry.value as Map<String, dynamic>;
    entries.missedFasts[day] = (
      missedDay: day,
      reason: value['reason'] as String?,
      makeUpDay: _readOptionalDay(value['makeUpDay'] as String?),
    );
  }
  return entries;
}

String _dayKey(DateTime day) => day.toIso8601String();
String? _optionalDayKey(DateTime? day) => day == null ? null : _dayKey(day);
DateTime _readDay(String day) => DateTime.parse(day);
DateTime? _readOptionalDay(String? day) => day == null ? null : _readDay(day);
