# Habit calendar design

## Entry and layout

Add a localized Habits action to `app/lib/ui/home/widgets/home_screen.dart`. It opens `HabitCalendarScreen` from `app/lib/ui/habits/widgets/habit_calendar_screen.dart` on the existing navigator. Back returns to Home.

- `HabitCalendarScreen extends ConsumerWidget` has the constructor `const HabitCalendarScreen({super.key})`.
- `HabitCalendarViewModel extends AsyncNotifier<HabitAnalyticsSnapshot>` exposes `Future<HabitAnalyticsSnapshot> build()`.
- Register `habitCalendarViewModelProvider` with `AsyncNotifierProvider.autoDispose<HabitCalendarViewModel, HabitAnalyticsSnapshot>(HabitCalendarViewModel.new)`.

Keep the provider and view model in `app/lib/ui/habits/view_models/habit_calendar_view_model.dart`. Read `habitAnalyticsProvider` and call `load(lastClosedDate, AnalyticsPeriod.week)`. The period selects the comparison payload. The calendar and streak ranges come from the snapshot.

Derive the last closed day from the previous civil date at the confirmed city's time zone. Use the device's local date when no city is confirmed. Read time through `clockProvider` and pass the date as a UTC-midnight label. Each load, including retry and reopening, uses the current date and confirmed city.

Render the snapshot's habits in service order, with dates increasing from left to right. Each row shows the habit title and its complete 60-cell strip. Let the strips scroll horizontally at narrow widths. Show both range lengths from the snapshot and label the streak period with its localized start and last closed dates. Render a check for completed, a cross for missed and an outline for unscheduled. Reuse those marks in the legend and use existing Vasl spacing, theme roles and colors. Keep the legend, headings and messages readable at 320 × 568 dp and 2× text.

Expose each cell once to accessibility services with its habit title, full localized date and state. Use localized strings in all four ARBs. A successful empty snapshot shows an empty message. A failed load shows a retry action that reloads through the view model.

## Verification and ownership

NodirbekXaydarov owns the Home entry, view model, widgets, localization and tests. Use app-shell widget tests in `app/test/ui/habits/widgets/habit_calendar_test.dart` with the published fake and clock override. Use the #91 December 2026 fixture dates and exercise retry, the confirmed-city date boundary, large text, accessibility and all four locale variants. On Android, verify the fixture before and after clearing December 3 and capture screenshots. Record steps and evidence in `docs/testing/habit-calendar.md`.
