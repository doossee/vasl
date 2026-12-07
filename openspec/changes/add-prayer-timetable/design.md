# Offline prayer timetable design

## Contract

Define the API in `app/lib/domain/models/prayer_timetable.dart` and `app/lib/data/repositories/prayer_repository.dart`. Reuse `PrayerCity` from #73. Dates supplied to `load` are selected-city civil calendar dates encoded as UTC midnight. All actual prayer times are UTC instants. The daily lookup returns null if no city has been confirmed. A schedule may omit unavailable solar events. The next prayer is the first future obligatory prayer and can belong to the following day. Sunrise is a separate daily entry.

```dart
enum PrayerTime { fajr, sunrise, dhuhr, asr, maghrib, isha }
enum PrayerMethod { localDefault, muslimWorldLeague, karachi, custom }
enum PrayerAsrRule { hanafi, standard }
enum PrayerHighLatitudeRule { middleOfNight, seventhOfNight, twilightAngle }

typedef HijriDate = ({int year, int month, int day});
typedef PrayerOccurrence = ({PrayerTime prayer, DateTime at});
typedef AdditionalPrayerTimes = ({
  DateTime? duha,
  DateTime? middleOfNight,
  DateTime? lastThird,
});

abstract interface class PrayerRepository {
  Future<PrayerTimetable?> load({DateTime? date});
  Future<PrayerCalculationSettings> loadSettings();
  Future<void> saveSettings(PrayerCalculationSettings settings);
}
```

`PrayerCalculationSettings` has a method (default `localDefault`), Asr rule (default `hanafi`), optional high-latitude rule and twilight angles, signed per-entry minute offsets, and Hijri correction (default zero). The settings and result maps are immutable. `PrayerTimetable` contains the confirmed city, civil date, optional Hijri date, daily entries, optional next prayer and optional additional times. Missing additional times are represented as null until reviewed and supported. Screens read settings, submit a complete replacement on confirmation and reload the timetable after a successful save. Fakes provide deterministic schedules keyed by date and settings for consumer tests.

The first PR adds the models, interface, `prayerRepositoryProvider` in `app/lib/config/dependencies.dart`, `app/testing/fakes/fake_prayer_repository.dart`, and contract tests in `app/test/data/repositories/`. Until implementation, the provider is used through test overrides. The production repository reads `prayerLocationRepositoryProvider` and uses `clockProvider`. Timing calculations live in pure Dart domain code; preferences I/O stays in the data layer. The production implementation runs the same contract scenarios.

## Calculation and remaining decisions

App design §9 selects the `adhan` library and requires comparison to the Muslim Board of Uzbekistan timetable in Tashkent and two or three other cities, within the documented 1–2 minute tolerance over a full year. Compare against a reproducible dated official source. If tuning cannot meet that requirement, bundle the official regional tables and keep calculations for other countries. Muslim.uz is the confirmed reference, following app design §9. The portal publishes a daily Tashkent row. The independently published Namoz Vaqti data differs from this row by up to five minutes for Tashkent on 2026-12-06. Use the Muslim Board portal as the reference. Record a verified annual export from the Board and the redistribution basis before using a regional fallback. Keep the comparison source, date range, cities and maximum deviations with the verification evidence.

Use the city's IANA zone from #73 to select its civil date and preserve precise instants across DST. Keep the Hijri correction within ±1 day. #33 requires religious review of Duha and night boundaries before setting expected times. Use the published Fatwa Center answer for night boundaries. The published Muslim Board guidance is the basis for the delegated Duha product decision.

## Offline implementation

Use the app design's approved `adhan` 2.0.0+1 for astronomical instants and the approved `timezone` 0.11.2 IANA database for selected-city civil dates. `app/lib/domain/models/prayer_calculation.dart` adapts the pure Dart calculation library. Use Muslim World League as the initial library preset when evaluating the local default, with Hanafi Asr. The Uzbekistan default and any necessary official fallback remain subject to task 1.3. Explicit presets use the named library method. Custom twilight angles override the corresponding base angles. An absent high-latitude override uses the library preset's rule.

`app/lib/data/repositories/prayer_repository_local.dart` reads the confirmed city and the injected clock. It applies the manual offsets to the daily rows and the upcoming obligatory prayer candidates, without changing their source civil day. Persist settings together in one `SharedPreferencesAsync` JSON value at `settings.prayerCalculation`. Storage errors reach the caller. Reopening loads the last successfully saved settings. The repository accepts an injected calculator to run deterministic contract scenarios and verify the repository's date and offset handling separately from the astronomical library.

## Hijri date

Use the tabular Islamic civil calendar described in [Explanatory Supplement to the Astronomical Almanac §15.6.3](https://aa.usno.navy.mil/downloads/c15_usb_online.pdf#page=23), with the Friday epoch and a 30-year leap cycle. The Islamic civil calendar is an offline calculation. Apply the user's ±1 day correction to account for local announcements.

For the current date in the selected city, advance to the following Hijri date at the unadjusted Maghrib instant, following the [Muslim Board's sunset boundary](https://www.muslim.uz/uz/e/post/39068-hijriy-yil-tarixi?page=3&per-page=1). A manual prayer offset affects the prayer schedule only. For a different civil date, show its daytime Hijri date. If the current day's sunset is unavailable, use its civil date for the conversion. Values before the Islamic civil epoch are unavailable. Implement the arithmetic in `app/lib/domain/models/hijri_calendar.dart`.

## Night times and approximate Duha start

The [Muslim Board's Fatwa Center](https://fatvo.uz/uz/answers/tahajjud-vaqti-4958) defines the night for the last third from sunset to true dawn. Use the selected date's unadjusted Maghrib and the following date's unadjusted Fajr. The midpoint is halfway through that interval. The last third begins one third of the interval before dawn. Use UTC duration arithmetic, including nights that span a DST change. If either boundary cannot be calculated or dawn is at or before sunset, the derived night times are unavailable.

Vasl estimates Duha for Uzbekistan at 20 minutes after unadjusted sunrise, following [published Muslim Board guidance](https://muslim.uz/uz/e/post/20354-zuho-choshgoh-namozi-va-uni-o-qish-tartibi-3?page=1&per-page=1). Treat the value as an approximation. Return it only when sunrise and Dhuhr are available and the resulting instant is before Dhuhr. Manual sunrise offsets affect the displayed sunrise row. The estimate is separate from obligatory prayers and reminders. Outside Uzbekistan it is unavailable under this rule.
