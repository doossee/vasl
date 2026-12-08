import 'prayer_timetable.dart';

sealed class PlannerStart {
  PlannerStart({required this.date}) {
    if (date != DateTime.utc(date.year, date.month, date.day) || !date.isUtc) {
      throw ArgumentError.value(
        date,
        'date',
        'Use UTC midnight for a civil date',
      );
    }
  }

  final DateTime date;
}

final class PlannerFixedStart extends PlannerStart {
  PlannerFixedStart({required super.date, required this.minuteOfDay}) {
    RangeError.checkValueInInterval(minuteOfDay, 0, 1439, 'minuteOfDay');
  }

  final int minuteOfDay;
}

final class PlannerPrayerStart extends PlannerStart {
  PlannerPrayerStart({
    required super.date,
    required this.prayer,
    required this.offset,
  }) {
    if (prayer == PrayerTime.sunrise) {
      throw ArgumentError.value(prayer, 'prayer', 'Use an obligatory prayer');
    }
  }

  final PrayerTime prayer;
  final Duration offset;
}

typedef PlannerActivityDraft = ({
  String title,
  String categoryKey,
  Duration duration,
  PlannerStart start,
});

typedef PlannerActivity = ({
  int id,
  PlannerActivityDraft draft,
  DateTime? completedStart,
});

void validatePlannerDraft(PlannerActivityDraft draft) {
  if (draft.categoryKey.trim().isEmpty) {
    throw ArgumentError.value(
      draft.categoryKey,
      'categoryKey',
      'Must be non-empty',
    );
  }
  if (draft.duration <= Duration.zero) {
    throw ArgumentError.value(draft.duration, 'duration', 'Must be positive');
  }
}
