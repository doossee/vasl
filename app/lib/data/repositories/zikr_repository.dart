import 'package:vasl/domain/models/zikr.dart';

class ZikrSessionRow {
  const ZikrSessionRow({
    required this.id,
    required this.sequence,
    required this.total,
    required this.endedAt,
  });

  final int id;
  final ZikrSequence sequence;
  final int total;
  final DateTime? endedAt;

  @override
  bool operator ==(Object other) =>
      other is ZikrSessionRow &&
      other.id == id &&
      other.sequence == sequence &&
      other.total == total &&
      other.endedAt == endedAt;

  @override
  int get hashCode => Object.hash(id, sequence, total, endedAt);
}

abstract interface class ZikrRepository {
  Future<ZikrSessionRow?> openSession();
  Future<ZikrSessionRow> startSession(ZikrSequence s, DateTime now);

  /// Creates a new session and saves its first tap as one atomic write.
  Future<ZikrSessionRow> startSessionWithTap(
    ZikrSequence sequence,
    DateTime now,
    ZikrSource source,
  );
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source);
  Future<bool> undoLastTap(int sessionId);
  Future<void> endSession(int sessionId, DateTime now);
  Future<ZikrSessionRow> session(int id);
  Stream<int> watchDayTotal(String day);
  Future<Map<String, int>> dayTotals(String fromDay, String toDay);
  Future<void> saveCustom(ZikrSequence s);
  Future<List<ZikrSequence>> customSequences();
  Future<void> deleteCustom(String id);
}
