# Design

## Calendar and preview

Use UTC-midnight civil labels for range boundaries and the schedule's first eligible date. Daily and weekday schedules recur every day and Monday through Friday respectively. Weekly repeats on the anchor weekday. Custom accepts a non-empty set of ISO weekdays. Monthly repeats on the anchor day of month. Following [RFC 5545 §3.3.10](https://www.rfc-editor.org/rfc/rfc5545.html#section-3.3.10), skip months without that date and keep the original day for later months.

The preview is read-only. It returns the first eligible dated start on or after the requested date, the count in the selected civil month, and the activity duration. An occurrence keeps its fixed-clock minute or prayer and offset. Resolve it through the existing planner timeline in the confirmed city. Classify a timed occurrence against the inclusive opening Maghrib and exclusive closing Maghrib.

## Contract and storage

`app/lib/domain/models/planner_recurrence.dart` defines `PlannerRepeat`, `PlannerSeriesDraft`, `PlannerOccurrenceKey`, `PlannerOccurrence` and `PlannerRecurrencePreview`. A key combines the series ID with its nominal UTC civil date. Occurrences have chronological nominal dates and stable keys. A single edit retains the occurrence's nominal date. A series edit starts a new segment at the effective date, superseding later segments and overrides while preserving everything earlier.

`app/lib/data/repositories/planner_recurrence_repository.dart` defines `PlannerRecurrenceRepository` with `preview(draft, from, month)`, `create(draft)`, `occurrences(fromInclusive, untilExclusive)`, `editOccurrence(key, draft)`, and `editFrom(id, draft)`. The latter uses the replacement draft's start date as the effective date. Date-range reads are half-open. Editing an unknown series or non-occurring date fails without writing. The recurrence provider is `plannerRecurrenceRepositoryProvider` in `app/lib/config/dependencies.dart`, and the test fake is in `app/testing/fakes/fake_planner_recurrence_repository.dart`.

`app/lib/data/services/planner_recurrence_day.dart` exposes `PlannerRecurrenceDay.load(date)` through `plannerRecurrenceDayProvider`, returning a civil day's recurring timed and unresolved occurrences, or null when the planner day is unavailable. Query nominal candidates using the timetable bounds shifted by the activity's prayer offset, then resolve and filter by the actual instant. One-off callers retain their existing contract.

Store each series and its dated schedule segments and overrides in the existing AppDatabase in a single versioned table, one row per series. A repository mutation reads and updates one series in a transaction. Shared tests exercise the fake and Drift, including reopen. The migration preserves existing planner, journal and zikr rows.
