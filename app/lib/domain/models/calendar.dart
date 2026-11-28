enum HistoryRange { day, week, month }

String dayKey(DateTime local) {
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

(String from, String to) rangeFor(HistoryRange range, DateTime now) {
  // Normalize calendar fields in UTC so daylight saving cannot shift a boundary.
  final year = now.year;
  final month = now.month;
  final monday = now.day - (now.weekday - DateTime.monday);
  return switch (range) {
    HistoryRange.day => (dayKey(now), dayKey(now)),
    HistoryRange.week => (
      dayKey(DateTime.utc(year, month, monday)),
      dayKey(DateTime.utc(year, month, monday + 6)),
    ),
    HistoryRange.month => (
      dayKey(DateTime.utc(year, month, 1)),
      dayKey(DateTime.utc(year, month + 1, 0)),
    ),
  };
}
