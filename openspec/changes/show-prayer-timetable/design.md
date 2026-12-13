# Prayer timetable screen design

## Entry and files

Add the Prayer tab between Zikr and Settings in `app/lib/ui/shell/tabs.dart`. Build `PrayerTimetableScreen` in `app/lib/ui/prayer/widgets/prayer_timetable_screen.dart` and its Riverpod view model in `app/lib/ui/prayer/view_models/prayer_timetable_view_model.dart`. Keep the day details on this screen so #33 can contribute its separate section after the daily rows.

Use `prayerRepositoryProvider` for schedule and settings and `clockProvider` for time. Watch confirmed-city changes and refresh on resume. Use the selected city's IANA zone for instants and UTC midnight for civil date lookup. The active day follows that city's midnight. Date arrows browse explicit civil dates and Today restores live mode. The next-prayer countdown is shown for today and uses the returned occurrence, including the following day's Fajr. Refresh the schedule at prayer boundaries, unadjusted Maghrib and city midnight. Compare time using the injected clock.

Show six labeled schedule rows, preserving the labels when values are unavailable. Show the city picker when no city is confirmed, and a localized retry action if the schedule fails to load. Format the civil date, Hijri date, countdown and row values using the app locale. Expose date controls, row labels and countdown to assistive technology.

The Hijri correction choices are minus one, zero and plus one. Save a full replacement of the loaded settings, preserving the remaining fields. Reload the persisted correction after an update. Show an error if writing or refreshing related services fails.

Use the current Vasl theme and tokens for the tab. Test the main entry with fake repositories and clock in `app/test/ui/prayer/widgets/prayer_timetable_test.dart`.
