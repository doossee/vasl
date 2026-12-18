# Habit consistency design

## Entry and layout

Open Habits from Home through the existing route. In `app/lib/ui/habits/widgets/habit_calendar_screen.dart`, show the summary in the successful state above the calendar and its empty message. Use the existing localized streak range to identify the summary's 90 closed days. Use a vertical layout at narrow widths and existing typography and spacing tokens.

Render each metric as a localized, readable label and value, announced together once. Use `intl` to format numbers and percentages in the selected locale, and add strings to all four ARBs in `app/lib/l10n/`. Keep the existing calendar loading, failure and retry states.

## Metrics

Use the snapshot already loaded by `habitCalendarViewModelProvider`. Active habit count is `snapshot.habits.length`. The contract includes only recurring series with a scheduled occurrence in the streak range. Longest streak is the maximum `bestStreak` across those habits, or zero for an empty list. The unit is completed scheduled days. A day without an occurrence leaves a streak intact.

Display `snapshot.completionPercent` as supplied. It is weighted by scheduled days across all active habits over the same range. A missing percentage is shown as a localized message that no days were scheduled. A returned zero percent is valid and is displayed numerically.

## Verification

Extend `app/test/ui/habits/widgets/habit_calendar_test.dart` with provider overrides for the summary, empty and retry states. Check that labels and values are readable at 320 × 568 dp and 2× text in English, Russian, Uzbek Latin and Uzbek Cyrillic. Extend `app/integration_test/habit_calendar_device_test.dart` to verify the summary on Android using the existing December fixture. Exercise a stored recurring series with zero scheduled days in the range. Capture screenshots in the populated and empty states and document the steps in `docs/testing/habit-consistency.md`.
