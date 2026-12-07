import 'package:vasl/data/repositories/prayer_journal_repository.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

class FakePrayerJournalRepository extends PrayerJournalReadRepository {
  FakePrayerJournalRepository({required super.clock, super.timetable});

  final _marks = <DateTime, Map<PrayerTime, PrayerMark>>{};
  final _exemptions = <DateTime, PrayerExemption>{};
  final _missedFasts = <DateTime, MissedFast>{};

  @override
  Future<PrayerJournalHistory> readHistory({DateTime? onlyDay}) async => (
    marks: onlyDay == null ? _marks : {onlyDay: _marks[onlyDay] ?? {}},
    exemptions: await loadExemptions(),
  );

  @override
  Future<void> savePrayer(
    DateTime day,
    PrayerTime prayer,
    PrayerMark? mark,
  ) async {
    checkJournalDate(day);
    checkJournalPrayer(prayer);
    if (mark == null) {
      _marks[day]?.remove(prayer);
      if (_marks[day]?.isEmpty ?? false) _marks.remove(day);
      return;
    }
    (_marks[day] ??= {})[prayer] = mark;
  }

  @override
  Future<List<PrayerExemption>> loadExemptions() async => [
    for (final day in _exemptions.keys.toList()..sort()) _exemptions[day]!,
  ];

  @override
  Future<void> saveExemption(
    DateTime firstDay, {
    DateTime? lastExemptDay,
  }) async {
    checkJournalRange(firstDay, lastExemptDay);
    if (lastExemptDay == null &&
        _exemptions.values.any(
          (entry) => entry.lastExemptDay == null && entry.firstDay != firstDay,
        )) {
      throw StateError('Prayer tracking is already paused.');
    }
    _exemptions[firstDay] = (firstDay: firstDay, lastExemptDay: lastExemptDay);
  }

  @override
  Future<void> removeExemption(DateTime firstDay) async {
    checkJournalDate(firstDay);
    _exemptions.remove(firstDay);
  }

  @override
  Future<void> resumeTracking(DateTime firstTrackedDay) async {
    checkJournalDate(firstTrackedDay);
    final active = _exemptions.values.where(
      (entry) => entry.lastExemptDay == null,
    );
    if (active.isEmpty) return;
    final firstDay = active.single.firstDay;
    checkJournalRange(firstDay, firstTrackedDay);
    if (firstTrackedDay == firstDay) {
      await removeExemption(firstDay);
    } else {
      await saveExemption(
        firstDay,
        lastExemptDay: previousJournalDay(firstTrackedDay),
      );
    }
  }

  @override
  Future<FastingLedger> loadFastingLedger() async => FastingLedger([
    for (final day in _missedFasts.keys.toList()..sort()) _missedFasts[day]!,
  ]);

  @override
  Future<void> saveMissedFast(DateTime missedDay, {String? reason}) async {
    checkJournalDate(missedDay);
    _missedFasts[missedDay] = (
      missedDay: missedDay,
      reason: reason,
      makeUpDay: _missedFasts[missedDay]?.makeUpDay,
    );
  }

  @override
  Future<void> setMakeUpDay(DateTime missedDay, DateTime? makeUpDay) async {
    checkJournalRange(missedDay, makeUpDay);
    final entry = _missedFasts[missedDay];
    if (entry == null) {
      throw StateError('The missed fast has not been recorded.');
    }
    _missedFasts[missedDay] = (
      missedDay: missedDay,
      reason: entry.reason,
      makeUpDay: makeUpDay,
    );
  }

  @override
  Future<void> removeMissedFast(DateTime missedDay) async {
    checkJournalDate(missedDay);
    _missedFasts.remove(missedDay);
  }
}
