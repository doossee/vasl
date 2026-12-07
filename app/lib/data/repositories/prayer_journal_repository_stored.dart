import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import 'prayer_journal_repository.dart';

class PrayerJournalEntries {
  final marks = <DateTime, Map<PrayerTime, PrayerMark>>{};
  final exemptions = <DateTime, PrayerExemption>{};
  final missedFasts = <DateTime, MissedFast>{};
}

abstract class StoredPrayerJournalRepository
    extends PrayerJournalReadRepository {
  StoredPrayerJournalRepository({required super.clock, super.timetable});

  Future<PrayerJournalEntries> readEntries();
  Future<void> changeEntries(void Function(PrayerJournalEntries) change);

  @override
  Future<PrayerJournalHistory> readHistory({DateTime? onlyDay}) async {
    final state = await readEntries();
    return (
      marks: onlyDay == null
          ? state.marks
          : {onlyDay: state.marks[onlyDay] ?? {}},
      exemptions: _sortedExemptions(state),
    );
  }

  @override
  Future<void> savePrayer(DateTime day, PrayerTime prayer, PrayerMark? mark) {
    checkJournalDate(day);
    checkJournalPrayer(prayer);
    return changeEntries((state) {
      if (mark == null) {
        state.marks[day]?.remove(prayer);
        if (state.marks[day]?.isEmpty ?? false) state.marks.remove(day);
        return;
      }
      (state.marks[day] ??= {})[prayer] = mark;
    });
  }

  List<PrayerExemption> _sortedExemptions(PrayerJournalEntries state) => [
    for (final day in state.exemptions.keys.toList()..sort())
      state.exemptions[day]!,
  ];

  @override
  Future<List<PrayerExemption>> loadExemptions() async =>
      _sortedExemptions(await readEntries());

  @override
  Future<void> saveExemption(DateTime firstDay, {DateTime? lastExemptDay}) {
    checkJournalRange(firstDay, lastExemptDay);
    return changeEntries((state) {
      if (lastExemptDay == null &&
          state.exemptions.values.any(
            (entry) =>
                entry.lastExemptDay == null && entry.firstDay != firstDay,
          )) {
        throw StateError('Prayer tracking is already paused.');
      }
      state.exemptions[firstDay] = (
        firstDay: firstDay,
        lastExemptDay: lastExemptDay,
      );
    });
  }

  @override
  Future<void> removeExemption(DateTime firstDay) {
    checkJournalDate(firstDay);
    return changeEntries((state) => state.exemptions.remove(firstDay));
  }

  @override
  Future<void> resumeTracking(DateTime firstTrackedDay) {
    checkJournalDate(firstTrackedDay);
    return changeEntries((state) {
      final active = state.exemptions.values.where(
        (entry) => entry.lastExemptDay == null,
      );
      if (active.isEmpty) return;
      final firstDay = active.single.firstDay;
      checkJournalRange(firstDay, firstTrackedDay);
      if (firstTrackedDay == firstDay) {
        state.exemptions.remove(firstDay);
      } else {
        state.exemptions[firstDay] = (
          firstDay: firstDay,
          lastExemptDay: previousJournalDay(firstTrackedDay),
        );
      }
    });
  }

  @override
  Future<FastingLedger> loadFastingLedger() async {
    final state = await readEntries();
    return FastingLedger([
      for (final day in state.missedFasts.keys.toList()..sort())
        state.missedFasts[day]!,
    ]);
  }

  @override
  Future<void> saveMissedFast(DateTime missedDay, {String? reason}) {
    checkJournalDate(missedDay);
    return changeEntries((state) {
      state.missedFasts[missedDay] = (
        missedDay: missedDay,
        reason: reason,
        makeUpDay: state.missedFasts[missedDay]?.makeUpDay,
      );
    });
  }

  @override
  Future<void> setMakeUpDay(DateTime missedDay, DateTime? makeUpDay) {
    checkJournalRange(missedDay, makeUpDay);
    return changeEntries((state) {
      final entry = state.missedFasts[missedDay];
      if (entry == null) {
        throw StateError('The missed fast has not been recorded.');
      }
      state.missedFasts[missedDay] = (
        missedDay: missedDay,
        reason: entry.reason,
        makeUpDay: makeUpDay,
      );
    });
  }

  @override
  Future<void> removeMissedFast(DateTime missedDay) {
    checkJournalDate(missedDay);
    return changeEntries((state) => state.missedFasts.remove(missedDay));
  }
}
