import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_repository.dart';

/// Dates identify civil days and are represented as UTC midnight.
abstract interface class PrayerJournalRepository {
  Future<PrayerJournalDay> loadDay(DateTime day);

  /// Loads the seven days through [lastDay] and the current streak.
  Future<PrayerJournalWeek> loadWeek(DateTime lastDay);

  /// Replaces a mark, or clears it when [mark] is null.
  Future<void> savePrayer(DateTime day, PrayerTime prayer, PrayerMark? mark);

  Future<List<PrayerExemption>> loadExemptions();

  /// Replaces an exemption starting on [firstDay]. A null end starts a pause.
  Future<void> saveExemption(DateTime firstDay, {DateTime? lastExemptDay});
  Future<void> removeExemption(DateTime firstDay);
  Future<void> resumeTracking(DateTime firstTrackedDay);

  Future<FastingLedger> loadFastingLedger();

  /// Records a missed day or updates its reason while retaining any make-up.
  Future<void> saveMissedFast(DateTime missedDay, {String? reason});

  /// Clears the make-up when [makeUpDay] is null.
  Future<void> setMakeUpDay(DateTime missedDay, DateTime? makeUpDay);
  Future<void> removeMissedFast(DateTime missedDay);
}

typedef PrayerJournalHistory = ({
  Map<DateTime, Map<PrayerTime, PrayerMark>> marks,
  List<PrayerExemption> exemptions,
});

/// Shares read behavior across storage implementations.
abstract class PrayerJournalReadRepository implements PrayerJournalRepository {
  PrayerJournalReadRepository({required this._clock, this._timetable});

  final DateTime Function() _clock;
  final PrayerRepository? _timetable;

  Future<PrayerJournalHistory> readHistory({DateTime? onlyDay});

  Future<PrayerJournalCalendar> _calendar() async {
    final now = _clock();
    final timetable = await _timetable?.load();
    final local = now.toLocal();
    return PrayerJournalCalendar(
      now: now,
      today:
          timetable?.date ?? DateTime.utc(local.year, local.month, local.day),
      prayerTimes: timetable?.entries ?? const {},
    );
  }

  @override
  Future<PrayerJournalDay> loadDay(DateTime day) async {
    checkJournalDate(day);
    final calendar = await _calendar();
    final history = await readHistory(onlyDay: day);
    return calendar.day(
      day,
      history.marks[day] ?? const {},
      history.exemptions,
    );
  }

  @override
  Future<PrayerJournalWeek> loadWeek(DateTime lastDay) async {
    checkJournalDate(lastDay);
    final calendar = await _calendar();
    final history = await readHistory();
    return calendar.week(lastDay, history.marks, history.exemptions);
  }
}
