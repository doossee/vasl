# Design

## Planner dates and travel

- A planner date identifies the civil date of its opening Maghrib in the confirmed city's timezone. The range includes that instant and ends immediately before Maghrib on the next civil date. Use UTC-midnight dates as civil labels, consistent with `PrayerTimetable.date`.
- Read adjacent dates from the existing timetable. Intervals start at Maghrib, Isha, Fajr, Dhuhr and Asr. Sunrise is a timetable marker and does not start an activity interval. Include available anchors in chronological order. Return unavailable if either Maghrib is missing, the dates resolve to different cities, or the closing boundary is at or before the opening boundary.
- A fixed-clock activity stores its civil date and local minute of day. A pending activity keeps those wall-clock fields in the new confirmed city's timezone. A prayer-relative activity stores the civil date of its anchor, the prayer and the offset. Recompute its start against that city's timetable. An unconfirmed travel suggestion has no effect.
- Derive timeline membership from the resolved start. Read candidates by civil date rather than storing the day bucket. Expose activities whose anchors are missing separately from timed activities. Do not substitute another prayer. Preserve the last resolved start when marking an activity complete so that travel cannot move a completed activity's start instant. Reopening the activity allows its start to resolve against the current timetable again.
- Cancelling an unsaved editor draft issues no repository mutation. Explicit cancellation of a saved one-off activity removes it. State changes are local and survive database reopen.
- Keep category as an opaque, non-empty key provided by the caller. The backend exposes the stored key without defining display labels. Validate positive duration, minute of day 0–1439, and the five obligatory prayer anchors. Use the existing timezone package and timetable repository.

## Contract files

`app/lib/domain/models/planner_activity.dart` defines these types.

```dart
sealed class PlannerStart {
  DateTime get date;
}
final class PlannerFixedStart extends PlannerStart {
  PlannerFixedStart({required DateTime date, required int minuteOfDay});
  final int minuteOfDay;
}
final class PlannerPrayerStart extends PlannerStart {
  PlannerPrayerStart({
    required DateTime date,
    required PrayerTime prayer,
    required Duration offset,
  });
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
```

`app/lib/data/repositories/planner_repository.dart` defines the storage interface. Civil bounds are encoded as UTC midnight. `startingOnDates` includes activities whose draft start date is within the half-open range, and completed activities whose stored instant is within the optional half-open UTC instant range. A missing ID returns null on read and leaves state unchanged on removal. Updates and completion require an existing ID.

```dart
abstract interface class PlannerRepository {
  Future<PlannerActivity> create(PlannerActivityDraft draft);
  Future<PlannerActivity?> find(int id);
  Future<PlannerActivity> update(int id, PlannerActivityDraft draft);
  Future<PlannerActivity> setCompletedStart(int id, DateTime? start);
  Future<void> remove(int id);
  Future<List<PlannerActivity>> startingOnDates(
    DateTime fromInclusive,
    DateTime untilExclusive, {
    ({DateTime start, DateTime end})? completedWithin,
  });
}
```

`app/lib/data/services/planner_timeline.dart` defines the read-only timeline interface. A null day means either boundary is unavailable. `activeInterval` is null when the injected clock is outside the requested day. Each resolved activity belongs to the interval containing its start.

```dart
typedef PlannerInterval = ({
  PrayerTime prayer,
  DateTime start,
  DateTime end,
});
typedef PlannerDay = ({
  DateTime date,
  List<PlannerInterval> intervals,
  PlannerInterval? activeInterval,
  List<({PlannerActivity activity, DateTime start})> activities,
  List<PlannerActivity> unresolved,
});
abstract interface class PlannerTimeline {
  Future<DateTime?> today();
  Future<PlannerDay?> load(DateTime openingCivilDate);
  Future<DateTime?> resolveStart(PlannerActivity activity);
}
```

#75 adds `plannerRepositoryProvider` and `plannerTimelineProvider` in `app/lib/config/dependencies.dart` and fakes in `app/testing/fakes/fake_planner_repository.dart` and `fake_planner_timeline.dart`. The first code PR provides the types, wiring points, fakes and contract tests. The implementation PR uses `app/lib/data/repositories/planner_repository_drift.dart`, `app/lib/data/services/planner_timeline_local.dart` and a versioned migration in the existing database. Run the same repository cases on the fake and a temporary SQLite file; use synthetic timetables for timezone and boundary tests. #56, #57, #60 and #62 consume the providers from the contract PR and own the screens.
