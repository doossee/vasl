import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/domain/models/calendar.dart';
import 'package:vasl/domain/models/zikr.dart';

import 'zikr_repository.dart';

class DriftZikrRepository implements ZikrRepository {
  const DriftZikrRepository(this._database);

  final AppDatabase _database;

  @override
  Future<ZikrSessionRow?> openSession() {
    return _database.transaction(() async {
      final record =
          await (_database.zikrSessions.select()
                ..where((session) => session.endedAtUtcMs.isNull())
                ..orderBy([(session) => OrderingTerm.desc(session.id)])
                ..limit(1))
              .getSingleOrNull();
      return record == null ? null : _readRow(record);
    });
  }

  @override
  Future<ZikrSessionRow> startSession(ZikrSequence s, DateTime now) async {
    final snapshot = jsonEncode(s.toJson());
    final id = await _database.zikrSessions.insertOne(
      ZikrSessionsCompanion.insert(
        sequenceId: s.id,
        sequenceJson: snapshot,
        startedAtUtcMs: now.millisecondsSinceEpoch,
      ),
    );
    return ZikrSessionRow(
      id: id,
      sequence: _decodeSequence(snapshot),
      total: 0,
      endedAt: null,
    );
  }

  @override
  Future<ZikrSessionRow> startSessionWithTap(
    ZikrSequence sequence,
    DateTime now,
    ZikrSource source,
  ) {
    return _database.transaction(() async {
      final round = await startSession(sequence, now);
      await _insertTap(round.id, now, source);
      return ZikrSessionRow(
        id: round.id,
        sequence: round.sequence,
        total: 1,
        endedAt: null,
      );
    });
  }

  @override
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source) {
    return _database.transaction(() async {
      final session = await _requireSession(sessionId);
      if (session.endedAtUtcMs != null) {
        throw StateError('Session $sessionId has ended.');
      }
      await _insertTap(sessionId, now, source);
    });
  }

  @override
  Future<bool> undoLastTap(int sessionId) {
    return _database.transaction(() async {
      final session = await _requireSession(sessionId);
      final lastTap =
          await (_database.zikrTaps.select()
                ..where((tap) => tap.sessionId.equals(sessionId))
                ..orderBy([(tap) => OrderingTerm.desc(tap.id)])
                ..limit(1))
              .getSingleOrNull();
      if (lastTap == null) return false;

      await _database.zikrTaps.deleteWhere((tap) => tap.id.equals(lastTap.id));
      if (session.endedAtUtcMs != null) {
        await _setEndedAt(sessionId, null);
      }
      return true;
    });
  }

  @override
  Future<void> endSession(int sessionId, DateTime now) {
    return _database.transaction(() async {
      final session = await _requireSession(sessionId);
      if (session.endedAtUtcMs != null) return;

      if (await _sessionTapCount(sessionId) == 0) {
        await _database.zikrSessions.deleteWhere(
          (row) => row.id.equals(sessionId),
        );
      } else {
        await _setEndedAt(sessionId, now.millisecondsSinceEpoch);
      }
    });
  }

  @override
  Future<ZikrSessionRow> session(int id) =>
      _database.transaction(() async => _readRow(await _requireSession(id)));

  @override
  Stream<int> watchDayTotal(String day) => _database.zikrTaps
      .count(where: (tap) => tap.day.equals(day))
      .watchSingle()
      .distinct();

  @override
  Future<Map<String, int>> dayTotals(String fromDay, String toDay) async {
    final day = _database.zikrTaps.day;
    final count = countAll();
    final query = _database.zikrTaps.selectOnly()
      ..addColumns([day, count])
      ..where(day.isBetweenValues(fromDay, toDay))
      ..groupBy([day]);
    final rows = await query.get();
    return {for (final row in rows) row.read(day)!: row.read(count)!};
  }

  @override
  Future<void> saveCustom(ZikrSequence s) async {
    await _database.customSequences.insertOnConflictUpdate(
      CustomSequencesCompanion.insert(id: s.id, json: jsonEncode(s.toJson())),
    );
  }

  @override
  Future<List<ZikrSequence>> customSequences() async {
    final records =
        await (_database.customSequences.select()
              ..orderBy([(sequence) => OrderingTerm.asc(sequence.id)]))
            .get();
    return [for (final record in records) _decodeSequence(record.json)];
  }

  @override
  Future<void> deleteCustom(String id) async {
    await _database.customSequences.deleteWhere(
      (sequence) => sequence.id.equals(id),
    );
  }

  Future<int> _insertTap(int sessionId, DateTime now, ZikrSource source) =>
      _database.zikrTaps.insertOne(
        ZikrTapsCompanion.insert(
          sessionId: sessionId,
          atUtcMs: now.millisecondsSinceEpoch,
          day: dayKey(now.toLocal()),
          source: source.name,
        ),
      );

  Future<ZikrSessionRecord> _requireSession(int id) async {
    final record =
        await (_database.zikrSessions.select()
              ..where((session) => session.id.equals(id)))
            .getSingleOrNull();
    return record ?? (throw StateError('Session $id does not exist.'));
  }

  Future<ZikrSessionRow> _readRow(ZikrSessionRecord record) async {
    final endedAtUtcMs = record.endedAtUtcMs;
    return ZikrSessionRow(
      id: record.id,
      sequence: _decodeSequence(record.sequenceJson),
      total: await _sessionTapCount(record.id),
      endedAt: endedAtUtcMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(endedAtUtcMs, isUtc: true),
    );
  }

  Future<int> _sessionTapCount(int id) => _database.zikrTaps
      .count(where: (tap) => tap.sessionId.equals(id))
      .getSingle();

  Future<int> _setEndedAt(int id, int? utcMs) =>
      (_database.zikrSessions.update()
            ..where((session) => session.id.equals(id)))
          .write(ZikrSessionsCompanion(endedAtUtcMs: Value(utcMs)));

  ZikrSequence _decodeSequence(String json) =>
      ZikrSequence.fromJson(jsonDecode(json) as Map<String, Object?>);
}
