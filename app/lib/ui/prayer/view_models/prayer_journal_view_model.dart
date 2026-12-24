import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../data/repositories/prayer_journal_repository.dart';
import '../../../domain/models/prayer_journal.dart';
import '../../../domain/models/prayer_timetable.dart';
import 'prayer_week_view_model.dart';

final prayerJournalProvider =
    AsyncNotifierProvider.autoDispose<
      PrayerJournalViewModel,
      PrayerJournalState
    >(PrayerJournalViewModel.new, retry: (_, _) => null);

class PrayerJournalState {
  PrayerJournalState({
    required this.day,
    required this.today,
    this.pausedSince,
    this.saving,
    this.savingPause = false,
    this.pauseFailed = false,
    Map<PrayerTime, PrayerMark> failed = const {},
  }) : failed = Map.unmodifiable(failed);

  final PrayerJournalDay day;
  final DateTime today;

  /// Start of an open pause, or of the exemption covering the selected day.
  final DateTime? pausedSince;
  final PrayerTime? saving;
  final bool savingPause;
  final bool pauseFailed;
  final Map<PrayerTime, PrayerMark> failed;

  bool get followingToday => day.day == today;

  bool get pausedThisDay => pausedSince != null;

  bool get busy => saving != null || savingPause;
}

bool prayerJournalMarkEditable(PrayerDayStatus? status) => switch (status) {
  PrayerDayStatus.onTime ||
  PrayerDayStatus.late ||
  PrayerDayStatus.missed ||
  PrayerDayStatus.unrecorded => true,
  PrayerDayStatus.future ||
  PrayerDayStatus.exempt ||
  PrayerDayStatus.unavailable ||
  null => false,
};

class PrayerJournalViewModel extends AsyncNotifier<PrayerJournalState> {
  DateTime? _selectedDay;

  @override
  Future<PrayerJournalState> build() async {
    final lifecycle = ref;
    final repository = lifecycle.watch(prayerJournalRepositoryProvider);
    final timetable = lifecycle.watch(prayerRepositoryProvider);
    final clock = lifecycle.watch(clockProvider);

    var today = _localDate(clock());
    try {
      final data = await timetable.load();
      if (data != null) today = data.date;
    } catch (_) {
      // The journal still opens with ordinary civil dates if prayer times fail.
    }

    final requested = _selectedDay;
    final selected = requested != null && !requested.isAfter(today)
        ? requested
        : today;
    final day = await repository.loadDay(selected);
    final exemptions = await repository.loadExemptions();
    if (!lifecycle.mounted) {
      return PrayerJournalState(day: day, today: today);
    }
    _selectedDay = selected == today ? null : selected;
    return PrayerJournalState(
      day: day,
      today: today,
      pausedSince: _pausedSince(exemptions, selected),
    );
  }

  void browseBy(int days) {
    final data = state.asData?.value;
    if (data == null || data.busy) return;
    final candidate = DateTime.utc(
      data.day.day.year,
      data.day.day.month,
      data.day.day.day + days,
    );
    if (candidate.isAfter(data.today)) return;
    _selectedDay = candidate == data.today ? null : candidate;
    ref.invalidateSelf();
  }

  void showToday() {
    final data = state.asData?.value;
    if (data == null || data.busy || data.followingToday) return;
    _selectedDay = null;
    ref.invalidateSelf();
  }

  void retryLoad() => ref.invalidateSelf();

  Future<void> selectMark(PrayerTime prayer, PrayerMark mark) async {
    final data = state.asData?.value;
    if (data == null || data.busy) return;
    if (!prayerJournalMarkEditable(data.day.prayers[prayer])) return;
    if (data.day.marks[prayer] == mark) return;

    final lifecycle = ref;
    final repository = lifecycle.read(prayerJournalRepositoryProvider);
    final lease = lifecycle.keepAlive();
    try {
      final failed = {...data.failed}..remove(prayer);
      state = AsyncData(
        PrayerJournalState(
          day: data.day,
          today: data.today,
          pausedSince: data.pausedSince,
          saving: prayer,
          pauseFailed: data.pauseFailed,
          failed: failed,
        ),
      );
      try {
        await repository.savePrayer(data.day.day, prayer, mark);
        ref.invalidate(prayerWeekProvider);
        if (!lifecycle.mounted) return;
        final current = state.asData?.value;
        if (current == null) return;
        state = AsyncData(
          PrayerJournalState(
            day: PrayerJournalDay(
              day: current.day.day,
              isExempt: current.day.isExempt,
              marks: {...current.day.marks, prayer: mark},
              prayers: {...current.day.prayers, prayer: _statusFor(mark)},
            ),
            today: current.today,
            pausedSince: current.pausedSince,
            failed: current.failed,
            pauseFailed: current.pauseFailed,
          ),
        );
      } catch (_) {
        if (!lifecycle.mounted) return;
        final current = state.asData?.value;
        if (current == null) return;
        state = AsyncData(
          PrayerJournalState(
            day: current.day,
            today: current.today,
            pausedSince: current.pausedSince,
            pauseFailed: current.pauseFailed,
            failed: {...current.failed, prayer: mark},
          ),
        );
      }
    } finally {
      lease.close();
    }
  }

  Future<void> retrySave(PrayerTime prayer) async {
    final mark = state.asData?.value.failed[prayer];
    if (mark != null) await selectMark(prayer, mark);
  }

  Future<void> pauseTracking() async {
    final data = state.asData?.value;
    if (data == null || data.busy || data.pausedThisDay) return;

    final lifecycle = ref;
    final repository = lifecycle.read(prayerJournalRepositoryProvider);
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData(
        PrayerJournalState(
          day: data.day,
          today: data.today,
          pausedSince: data.pausedSince,
          savingPause: true,
          failed: data.failed,
        ),
      );
      try {
        await repository.saveExemption(data.today);
        ref.invalidate(prayerWeekProvider);
        if (!lifecycle.mounted) return;
        ref.invalidateSelf();
      } catch (_) {
        if (!lifecycle.mounted) return;
        final current = state.asData?.value;
        if (current == null) return;
        state = AsyncData(
          PrayerJournalState(
            day: current.day,
            today: current.today,
            pausedSince: current.pausedSince,
            pauseFailed: true,
            failed: current.failed,
          ),
        );
      }
    } finally {
      lease.close();
    }
  }

  Future<void> retryPause() async {
    if (state.asData?.value.pauseFailed ?? false) await pauseTracking();
  }

  Future<void> resumeTracking(DateTime firstTrackedDay) async {
    final data = state.asData?.value;
    if (data == null || data.busy) return;
    final exemptions = await ref
        .read(prayerJournalRepositoryProvider)
        .loadExemptions();
    final open = exemptions.where((entry) => entry.lastExemptDay == null);
    if (open.isNotEmpty) {
      await _runPauseChange(
        (repository) => repository.resumeTracking(firstTrackedDay),
      );
      return;
    }
    final firstDay = data.pausedSince;
    if (firstDay == null) return;
    final lastExemptDay = previousJournalDay(firstTrackedDay);
    if (lastExemptDay.isBefore(firstDay)) {
      await _runPauseChange(
        (repository) => repository.removeExemption(firstDay),
      );
      return;
    }
    await _runPauseChange(
      (repository) =>
          repository.saveExemption(firstDay, lastExemptDay: lastExemptDay),
    );
  }

  Future<void> _runPauseChange(
    Future<void> Function(PrayerJournalRepository repository) change,
  ) async {
    final data = state.asData?.value;
    if (data == null) return;
    final lifecycle = ref;
    final repository = lifecycle.read(prayerJournalRepositoryProvider);
    final lease = lifecycle.keepAlive();
    try {
      state = AsyncData(
        PrayerJournalState(
          day: data.day,
          today: data.today,
          pausedSince: data.pausedSince,
          savingPause: true,
          failed: data.failed,
        ),
      );
      try {
        await change(repository);
        ref.invalidate(prayerWeekProvider);
        if (!lifecycle.mounted) return;
        ref.invalidateSelf();
      } catch (_) {
        if (!lifecycle.mounted) return;
        final current = state.asData?.value;
        if (current == null) return;
        state = AsyncData(
          PrayerJournalState(
            day: current.day,
            today: current.today,
            pausedSince: current.pausedSince,
            pauseFailed: true,
            failed: current.failed,
          ),
        );
      }
    } finally {
      lease.close();
    }
  }
}

DateTime? _pausedSince(List<PrayerExemption> exemptions, DateTime selected) {
  for (final entry in exemptions) {
    if (!selected.isBefore(entry.firstDay) &&
        !(entry.lastExemptDay?.isBefore(selected) ?? false)) {
      return entry.firstDay;
    }
  }
  for (final entry in exemptions) {
    if (entry.lastExemptDay == null) return entry.firstDay;
  }
  return null;
}

PrayerDayStatus _statusFor(PrayerMark mark) => switch (mark) {
  PrayerMark.onTime => PrayerDayStatus.onTime,
  PrayerMark.late => PrayerDayStatus.late,
  PrayerMark.missed => PrayerDayStatus.missed,
};

DateTime _localDate(DateTime instant) {
  final local = instant.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}
