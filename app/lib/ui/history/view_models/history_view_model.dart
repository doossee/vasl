import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/calendar.dart';

typedef HistoryDay = ({DateTime date, int count});

final historyRangeProvider =
    NotifierProvider.autoDispose<HistoryRangeNotifier, HistoryRange>(
      HistoryRangeNotifier.new,
    );

class HistoryRangeNotifier extends Notifier<HistoryRange> {
  @override
  HistoryRange build() => HistoryRange.week;

  void pick(HistoryRange range) => state = range;
}

/// Every day of the picked range; days without zikr have 0.
final historyProvider = FutureProvider.autoDispose<List<HistoryDay>>((
  ref,
) async {
  final range = ref.watch(historyRangeProvider);
  ref.watch(todayProvider);
  final now = ref.watch(clockProvider)().toLocal();
  final (from, to) = rangeFor(range, now);
  final totals = await ref.watch(zikrRepositoryProvider).dayTotals(from, to);

  // Calendar days in UTC, so daylight saving cannot skip or repeat one.
  final last = DateTime.parse('${to}T00:00:00Z');
  final days = <HistoryDay>[];
  for (
    var date = DateTime.parse('${from}T00:00:00Z');
    !date.isAfter(last);
    date = date.add(const Duration(days: 1))
  ) {
    days.add((date: date, count: totals[dayKey(date)] ?? 0));
  }
  return days;
});
