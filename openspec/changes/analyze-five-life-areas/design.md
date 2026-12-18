# Life-area analysis design

## Entry and load

Add a localized Analysis action to the existing Habits app bar in `app/lib/ui/habits/widgets/habit_calendar_screen.dart`. On the same navigator, it opens `HabitAnalysisScreen extends ConsumerWidget` with constructor `const HabitAnalysisScreen({super.key})` in `app/lib/ui/habits/widgets/habit_analysis_screen.dart`. Back returns to Habits.

In `app/lib/ui/habits/view_models/habit_analysis_view_model.dart`, expose `habitAnalysisViewModelProvider` as an auto-disposed `AsyncNotifierProvider<HabitAnalysisViewModel, ActivityTotals>` with explicit retry. `HabitAnalysisViewModel.build()` calls `habitAnalyticsProvider.load(lastClosedDate, AnalyticsPeriod.week)` and returns `snapshot.current`. Share the last-closed-date calculation with the calendar view model so both use the confirmed city's civil date and fall back to the device's local date. Read time through `clockProvider`. Each load, including retry and reopening, derives the date again. Show localized loading and error states and reuse the Habits retry wording.

## Metric and presentation

The metric is duration of completed one-off and recurring planner activities from `current.durationByCategory`. Display minutes and label the inclusive start and last closed dates from `current.range`, which has a half-open end. Preserve smaller recorded durations in the numeric labels. Use existing localized date and number formatting.

Use physical, social, financial, educational and spiritual in that order. Match those five stored keys by exact lowercase spelling. Include the planner's demonstrated `learning` key under educational and `health` under physical. Sum synonymous keys when both occur. Missing keys represent zero. Display duration under any other keys as a single localized Other time row below the five chart values. Keep the extra duration outside the chart to preserve its five axes.

Draw the chart in Flutter using the existing Vasl theme and spacing tokens. Use one radial scale across the five axes, with zero at the center and the largest displayed area total at the outer guide. The chart and corresponding value rows share the same order. The rows pair each localized area label with its localized duration and supply the chart's screen-reader equivalent. Keep the graphic out of the semantics tree. Show a localized empty message when none of the five areas have a positive duration, and keep any Other time visible.

## Verification and ownership

The frontend task covers the Habits action, Analysis view model and screen, four ARBs, provider-override tests in `app/test/ui/habits/widgets/habit_analysis_test.dart`, and the Android test in `app/integration_test/habit_analysis_device_test.dart`. Test both themes, the four locales, and 320 × 568 dp at 2× text. Run the December 2026 fixture through the Android app with the SQLite analytics service. Capture the populated and empty states and record the steps and evidence in `docs/testing/habit-analysis.md`.
