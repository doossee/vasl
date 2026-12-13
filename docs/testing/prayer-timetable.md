# Verify the prayer timetable

Open **Prayer** in the main tab bar. If no city is selected, choose Tashkent with the offline city picker. With the device offline, verify the city, civil and Hijri dates, and the six rows from Fajr through Isha. Check that the next prayer and countdown are clear. After Isha, the next prayer is the following day's Fajr.

Use the date arrows to browse tomorrow and yesterday. Use **Today** to return to the live countdown. Change **Hijri correction** to **+1 day** and verify that the Hijri date advances while the civil date and prayer rows stay the same. Restore the prior correction after checking.

From `app/`, run the focused tests for the fixed Tashkent clock cases, date navigation, saved correction and error recovery.

```sh
flutter test test/ui/prayer/widgets/prayer_timetable_test.dart
```

The focused tests also exercise the date controls at 320 × 568 dp with 2× text in both themes and all four app locales.
