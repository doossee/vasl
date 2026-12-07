import 'prayer_timetable.dart';

const obligatoryPrayers = [
  PrayerTime.fajr,
  PrayerTime.dhuhr,
  PrayerTime.asr,
  PrayerTime.maghrib,
  PrayerTime.isha,
];

enum PrayerMark { onTime, late, missed }

enum PrayerDayStatus {
  onTime,
  late,
  missed,
  unrecorded,
  future,
  exempt,
  unavailable,
}

typedef PrayerTrend = ({int completed, int tracked});
typedef PrayerExemption = ({DateTime firstDay, DateTime? lastExemptDay});
typedef MissedFast = ({
  DateTime missedDay,
  String? reason,
  DateTime? makeUpDay,
});

class PrayerJournalDay {
  PrayerJournalDay({
    required this.day,
    required this.isExempt,
    required Map<PrayerTime, PrayerMark> marks,
    required Map<PrayerTime, PrayerDayStatus> prayers,
  }) : marks = Map.unmodifiable(marks),
       prayers = Map.unmodifiable(prayers);

  final DateTime day;
  final bool isExempt;
  final Map<PrayerTime, PrayerMark> marks;
  final Map<PrayerTime, PrayerDayStatus> prayers;
}

class PrayerJournalWeek {
  PrayerJournalWeek({
    required List<PrayerJournalDay> days,
    required this.streak,
    required Map<PrayerTime, PrayerTrend> trends,
  }) : days = List.unmodifiable(days),
       trends = Map.unmodifiable(trends);

  final List<PrayerJournalDay> days;
  final int streak;
  final Map<PrayerTime, PrayerTrend> trends;
}

class FastingLedger {
  FastingLedger(Iterable<MissedFast> entries)
    : entries = List.unmodifiable(entries);

  final List<MissedFast> entries;
  int get outstanding =>
      entries.where((entry) => entry.makeUpDay == null).length;
}

void checkJournalDate(DateTime day) {
  if (day != DateTime.utc(day.year, day.month, day.day)) {
    throw ArgumentError.value(
      day,
      'day',
      'Expected a civil date at UTC midnight.',
    );
  }
}

void checkJournalRange(DateTime firstDay, DateTime? lastDay) {
  checkJournalDate(firstDay);
  if (lastDay == null) return;
  checkJournalDate(lastDay);
  if (lastDay.isBefore(firstDay)) {
    throw ArgumentError.value(lastDay, 'lastDay', 'Precedes the first day.');
  }
}

void checkJournalPrayer(PrayerTime prayer) {
  if (!obligatoryPrayers.contains(prayer)) {
    throw ArgumentError.value(
      prayer,
      'prayer',
      'Expected an obligatory prayer.',
    );
  }
}

DateTime previousJournalDay(DateTime day) =>
    day.subtract(const Duration(days: 1));

class PrayerJournalCalendar {
  PrayerJournalCalendar({
    required this.now,
    required this.today,
    required this.prayerTimes,
  });

  final DateTime now;
  final DateTime today;
  final Map<PrayerTime, DateTime> prayerTimes;

  bool _isExempt(DateTime day, List<PrayerExemption> exemptions) =>
      exemptions.any(
        (entry) =>
            !day.isBefore(entry.firstDay) &&
            !(entry.lastExemptDay?.isBefore(day) ?? false),
      );

  PrayerDayStatus _status(DateTime day, PrayerTime prayer, PrayerMark? mark) {
    if (mark != null) {
      return switch (mark) {
        PrayerMark.onTime => PrayerDayStatus.onTime,
        PrayerMark.late => PrayerDayStatus.late,
        PrayerMark.missed => PrayerDayStatus.missed,
      };
    }
    if (day.isAfter(today)) return PrayerDayStatus.future;
    if (day.isBefore(today)) return PrayerDayStatus.unrecorded;
    final time = prayerTimes[prayer];
    if (time == null) return PrayerDayStatus.unavailable;
    return time.isAfter(now)
        ? PrayerDayStatus.future
        : PrayerDayStatus.unrecorded;
  }

  PrayerJournalDay day(
    DateTime date,
    Map<PrayerTime, PrayerMark> marks,
    List<PrayerExemption> exemptions,
  ) {
    final exempt = _isExempt(date, exemptions);
    return PrayerJournalDay(
      day: date,
      isExempt: exempt,
      marks: marks,
      prayers: {
        for (final prayer in obligatoryPrayers)
          prayer: exempt
              ? PrayerDayStatus.exempt
              : _status(date, prayer, marks[prayer]),
      },
    );
  }

  PrayerJournalWeek week(
    DateTime lastDay,
    Map<DateTime, Map<PrayerTime, PrayerMark>> marks,
    List<PrayerExemption> exemptions,
  ) {
    final days = [
      for (var offset = 6; offset >= 0; offset--)
        day(
          lastDay.subtract(Duration(days: offset)),
          marks[lastDay.subtract(Duration(days: offset))] ?? const {},
          exemptions,
        ),
    ];
    return PrayerJournalWeek(
      days: days,
      streak: _streak(marks, exemptions),
      trends: {
        for (final prayer in obligatoryPrayers) prayer: _trend(days, prayer),
      },
    );
  }

  int _streak(
    Map<DateTime, Map<PrayerTime, PrayerMark>> marks,
    List<PrayerExemption> exemptions,
  ) {
    if (marks.isEmpty) return 0;
    final first = marks.keys.reduce(
      (left, right) => left.isBefore(right) ? left : right,
    );
    var streak = 0;
    for (
      var date = today;
      !date.isBefore(first);
      date = previousJournalDay(date)
    ) {
      if (_isExempt(date, exemptions)) continue;
      final recorded = marks[date] ?? const <PrayerTime, PrayerMark>{};
      if (recorded.containsValue(PrayerMark.missed)) break;
      if (recorded.length == obligatoryPrayers.length) {
        streak++;
      } else if (date != today) {
        break;
      }
    }
    return streak;
  }

  PrayerTrend _trend(List<PrayerJournalDay> days, PrayerTime prayer) {
    var completed = 0;
    var tracked = 0;
    for (final day in days) {
      switch (day.prayers[prayer]!) {
        case PrayerDayStatus.onTime:
        case PrayerDayStatus.late:
          completed++;
          tracked++;
        case PrayerDayStatus.missed:
        case PrayerDayStatus.unrecorded:
          tracked++;
        case PrayerDayStatus.future:
        case PrayerDayStatus.exempt:
        case PrayerDayStatus.unavailable:
          break;
      }
    }
    return (completed: completed, tracked: tracked);
  }
}
