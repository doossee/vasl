# Verify additional worship times

Open the **Prayer** tab, choose Tashkent if needed, and scroll below the daily timetable. Sunrise appears in the timetable. The additional section shows the approximate Duha start, the middle of the night, and the start of the last third. A night time past local midnight includes its civil date.

Browse another day and confirm the section follows it. When a time is unavailable, its row remains labeled. The tests exercise an unavailable date and retry after a load error.

From `app/`, run the reviewed Tashkent fixture and UI coverage.

```sh
flutter test test/ui/prayer/widgets/prayer_additional_times_test.dart
```

The display fixture uses the prayer timetable values reviewed in #31 and confirmed for #33. The widget tests cover both themes, all four locales, and 2× text on a 320 × 568 dp screen.
