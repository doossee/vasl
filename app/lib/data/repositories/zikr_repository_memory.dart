import 'dart:async';

import 'package:collection/collection.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/domain/models/calendar.dart';
import 'package:vasl/domain/models/zikr.dart';

/// Keeps everything in memory: tests, and the browser during development,
/// where drift has no database. Everything is lost when the page closes.
class MemoryZikrRepository implements ZikrRepository {
  final _sessions = <int, _Session>{};
  final _customSequences = <String, ZikrSequence>{};
  final _tapChanges = StreamController<void>.broadcast();
  var _nextId = 1;

  @override
  Future<ZikrSessionRow?> openSession() async =>
      _sessions.values.lastWhereOrNull((entry) => entry.endedAt == null)?.row;

  @override
  Future<ZikrSessionRow> startSession(ZikrSequence s, DateTime now) async {
    final entry = _newSession(s);
    _sessions[entry.id] = entry;
    return entry.row;
  }

  @override
  Future<ZikrSessionRow> startSessionWithTap(
    ZikrSequence sequence,
    DateTime now,
    ZikrSource source,
  ) async {
    final entry = _newSession(sequence);
    entry.taps.add((day: dayKey(now.toLocal()), source: source));
    _sessions[entry.id] = entry;
    _tapChanges.add(null);
    return entry.row;
  }

  @override
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source) async {
    final entry = _requireSession(sessionId);
    if (entry.endedAt != null) {
      throw StateError('Session $sessionId has ended.');
    }
    entry.taps.add((day: dayKey(now.toLocal()), source: source));
    _tapChanges.add(null);
  }

  @override
  Future<bool> undoLastTap(int sessionId) async {
    final entry = _requireSession(sessionId);
    if (entry.taps.isEmpty) return false;
    entry.taps.removeLast();
    entry.endedAt = null;
    _tapChanges.add(null);
    return true;
  }

  @override
  Future<void> endSession(int sessionId, DateTime now) async {
    final entry = _requireSession(sessionId);
    if (entry.taps.isEmpty) {
      _sessions.remove(sessionId);
    } else {
      entry.endedAt ??= DateTime.fromMillisecondsSinceEpoch(
        now.millisecondsSinceEpoch,
        isUtc: true,
      );
    }
  }

  @override
  Future<ZikrSessionRow> session(int id) async => _requireSession(id).row;

  @override
  Stream<int> watchDayTotal(String day) {
    final changes = Stream<int>.multi((listener) {
      listener.add(_countDay(day));
      final subscription = _tapChanges.stream.listen(
        (_) => listener.add(_countDay(day)),
        onDone: listener.close,
      );
      listener.onCancel = subscription.cancel;
    });
    return changes.distinct();
  }

  @override
  Future<Map<String, int>> dayTotals(String fromDay, String toDay) async {
    final counts = <String, int>{};
    for (final entry in _sessions.values) {
      for (final tap in entry.taps) {
        final day = tap.day;
        if (day.compareTo(fromDay) >= 0 && day.compareTo(toDay) <= 0) {
          counts.update(day, (count) => count + 1, ifAbsent: () => 1);
        }
      }
    }
    return counts;
  }

  @override
  Future<void> saveCustom(ZikrSequence s) async {
    _customSequences[s.id] = ZikrSequence.fromJson(s.toJson());
  }

  @override
  Future<List<ZikrSequence>> customSequences() async =>
      _customSequences.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  @override
  Future<void> deleteCustom(String id) async {
    _customSequences.remove(id);
  }

  Future<void> close() => _tapChanges.close();

  _Session _newSession(ZikrSequence sequence) =>
      _Session(_nextId++, ZikrSequence.fromJson(sequence.toJson()));

  _Session _requireSession(int id) =>
      _sessions[id] ?? (throw StateError('Session $id does not exist.'));

  int _countDay(String day) => _sessions.values
      .expand((entry) => entry.taps)
      .where((tap) => tap.day == day)
      .length;
}

class _Session {
  _Session(this.id, this.sequence);

  final int id;
  final ZikrSequence sequence;
  final taps = <({String day, ZikrSource source})>[];
  DateTime? endedAt;

  ZikrSessionRow get row => ZikrSessionRow(
    id: id,
    sequence: sequence,
    total: taps.length,
    endedAt: endedAt,
  );
}
