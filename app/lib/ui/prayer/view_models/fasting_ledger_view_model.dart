import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/repositories/prayer_journal_repository.dart';
import '../../../domain/models/prayer_journal.dart';
import 'prayer_week_view_model.dart';

final fastingLedgerProvider =
    AsyncNotifierProvider.autoDispose<
      FastingLedgerViewModel,
      FastingLedgerState
    >(FastingLedgerViewModel.new, retry: (_, _) => null);

class FastingLedgerState {
  FastingLedgerState({
    required this.ledger,
    required this.today,
    this.saving,
    this.failed,
  });

  final FastingLedger ledger;
  final DateTime today;
  final String? saving;
  final String? failed;

  bool get busy => saving != null;
}

class FastingLedgerViewModel extends AsyncNotifier<FastingLedgerState> {
  Future<void> Function()? _retryAction;

  @override
  Future<FastingLedgerState> build() async {
    final lifecycle = ref;
    final repository = lifecycle.watch(prayerJournalRepositoryProvider);
    final timetable = lifecycle.watch(prayerRepositoryProvider);
    final clock = lifecycle.watch(clockProvider);

    var today = _localDate(clock());
    try {
      final data = await timetable.load();
      if (data != null) today = data.date;
    } catch (_) {
      // The ledger still opens with ordinary civil dates if prayer times fail.
    }
    final ledger = await repository.loadFastingLedger();
    return FastingLedgerState(ledger: ledger, today: today);
  }

  void retryLoad() => ref.invalidateSelf();

  Future<void> addMissedFast(DateTime day, {String? reason}) => _run(
    'add',
    (repository) => repository.saveMissedFast(day, reason: reason),
  );

  Future<void> recordMakeUp(DateTime missedDay, DateTime makeUpDay) => _run(
    'makeup:${fastingDayKey(missedDay)}',
    (repository) => repository.setMakeUpDay(missedDay, makeUpDay),
  );

  Future<void> undoMakeUp(DateTime missedDay) => _run(
    'undo:${fastingDayKey(missedDay)}',
    (repository) => repository.setMakeUpDay(missedDay, null),
  );

  Future<void> retry() async {
    final action = _retryAction;
    if (action != null && state.asData?.value.failed != null) await action();
  }

  Future<void> _run(
    String key,
    Future<void> Function(PrayerJournalRepository repository) operation,
  ) async {
    final data = state.asData?.value;
    if (data == null || data.busy) return;

    final lifecycle = ref;
    final repository = lifecycle.read(prayerJournalRepositoryProvider);
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData(
        FastingLedgerState(ledger: data.ledger, today: data.today, saving: key),
      );
      try {
        await operation(repository);
        ref.invalidate(prayerWeekProvider);
        if (!lifecycle.mounted) return;
        final ledger = await repository.loadFastingLedger();
        if (!lifecycle.mounted) return;
        _retryAction = null;
        state = AsyncData(
          FastingLedgerState(ledger: ledger, today: data.today),
        );
      } catch (_) {
        if (!lifecycle.mounted) return;
        _retryAction = () => _run(key, operation);
        state = AsyncData(
          FastingLedgerState(
            ledger: data.ledger,
            today: data.today,
            failed: key,
          ),
        );
      }
    } finally {
      lease.close();
    }
  }
}

String fastingDayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

DateTime _localDate(DateTime instant) {
  final local = instant.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}
