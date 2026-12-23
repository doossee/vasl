import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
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
    this.saving,
    Map<PrayerTime, PrayerMark> failed = const {},
  }) : failed = Map.unmodifiable(failed);

  final PrayerJournalDay day;
  final DateTime today;
  final PrayerTime? saving;
  final Map<PrayerTime, PrayerMark> failed;

  bool get followingToday => day.day == today;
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
    if (!lifecycle.mounted) {
      return PrayerJournalState(day: day, today: today);
    }
    _selectedDay = selected == today ? null : selected;
    return PrayerJournalState(day: day, today: today);
  }

  void browseBy(int days) {
    final data = state.asData?.value;
    if (data == null || data.saving != null) return;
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
    if (data == null || data.saving != null || data.followingToday) return;
    _selectedDay = null;
    ref.invalidateSelf();
  }

  void retryLoad() => ref.invalidateSelf();

  Future<void> selectMark(PrayerTime prayer, PrayerMark mark) async {
    final data = state.asData?.value;
    if (data == null || data.saving != null) return;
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
          saving: prayer,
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
            failed: current.failed,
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
