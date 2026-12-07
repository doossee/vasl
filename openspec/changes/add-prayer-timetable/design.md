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

`PrayerCalculationSettings` has a method (default `localDefault`), Asr rule (default `hanafi`), optional high-latitude rule and twilight angles, signed per-entry minute offsets, and Hijri correction (default zero). The settings and result maps are immutable. `PrayerTimetable` contains the confirmed city, civil date, optional Hijri date, daily entries, optional next prayer and optional additional times. Unavailable additional times are represented as null. Screens read settings, submit a complete replacement on confirmation and reload the timetable after a successful save. Fakes provide deterministic schedules keyed by date and settings for consumer tests.

The first PR adds the models, interface, `prayerRepositoryProvider` in `app/lib/config/dependencies.dart`, `app/testing/fakes/fake_prayer_repository.dart`, and contract tests in `app/test/data/repositories/`. Until implementation, the provider is used through test overrides. The production repository reads `prayerLocationRepositoryProvider` and uses `clockProvider`. Timing calculations live in pure Dart domain code; preferences I/O stays in the data layer. The production implementation runs the same contract scenarios.

## Timetable source selection

Use the local default table for an exact selected Uzbekistan city and a covered civil date when Hanafi Asr and unmodified calculation parameters are active. A complete published Muslim Board row takes priority. When absent, use the dated Namoz Vaqti regional snapshot selected in [issue #31](https://github.com/doossee/vasl/issues/31#issuecomment-7476247768). Apply one source to the complete day. Explicit methods, a different Asr rule, a high-latitude override, a twilight angle override, and missing city or date coverage use the astronomical calculator. Manual minute offsets apply after selecting the base day. Return the source for the displayed day as `PrayerTimetableSource`. The current next prayer may come from a different day's source.

Bundle a dated JSON snapshot under `app/assets/prayer/`. Regional rows are indexed by their exact GeoNames city ID and civil date. Store local minutes after midnight and convert them using the selected city's IANA zone. Store published Muslim Board rows separately so they retain precedence regardless of snapshot range. Load the snapshot lazily from the Flutter asset bundle. Keep the annual verification results and source attribution with the asset. The comparison validates the chosen annual fallback source. Full-year agreement with the Muslim.uz portal could not be verified from its available dated rows. The release keeps calculation for unsupported cities and dates.


Use the city's IANA zone from #73 to select its civil date and preserve precise instants across DST. Keep the Hijri correction within ±1 day. #33 requires religious review of Duha and night boundaries before setting expected times. Use the published Fatwa Center answer for night boundaries. The published Muslim Board guidance is the basis for the delegated Duha product decision.

## Offline implementation

Use the app design's approved `adhan` 2.0.0+1 for astronomical instants and the approved `timezone` 0.11.2 IANA database for selected-city civil dates. `app/lib/domain/models/prayer_calculation.dart` adapts the pure Dart calculation library. The local default uses Muslim World League with Hanafi Asr when the dated table cannot be used. Explicit presets use the named library method. Custom twilight angles override the corresponding base angles. An absent high-latitude override uses the library preset's rule.

`app/lib/data/repositories/prayer_repository_local.dart` reads the confirmed city and the injected clock. It applies the manual offsets to the daily rows and the upcoming obligatory prayer candidates, without changing their source civil day. Persist settings together in one `SharedPreferencesAsync` JSON value at `settings.prayerCalculation`. Storage errors reach the caller. Reopening loads the last successfully saved settings. The repository accepts an injected calculator to run deterministic contract scenarios and verify the repository's date and offset handling separately from the astronomical library.

## Hijri date

Use the tabular Islamic civil calendar described in [Explanatory Supplement to the Astronomical Almanac §15.6.3](https://aa.usno.navy.mil/downloads/c15_usb_online.pdf#page=23), with the Friday epoch and a 30-year leap cycle. The Islamic civil calendar is an offline calculation. Apply the user's ±1 day correction to account for local announcements.

For the current date in the selected city, advance to the following Hijri date at the unadjusted Maghrib instant, following the [Muslim Board's sunset boundary](https://www.muslim.uz/uz/e/post/39068-hijriy-yil-tarixi?page=3&per-page=1). A manual prayer offset affects the prayer schedule only. For a different civil date, show its daytime Hijri date. If the current day's sunset is unavailable, use its civil date for the conversion. Values before the Islamic civil epoch are unavailable. Implement the arithmetic in `app/lib/domain/models/hijri_calendar.dart`.

## Night times and approximate Duha start

The [Muslim Board's Fatwa Center](https://fatvo.uz/uz/answers/tahajjud-vaqti-4958) defines the night for the last third from sunset to true dawn. Use the selected date's unadjusted Maghrib and the following date's unadjusted Fajr. The midpoint is halfway through that interval. The last third begins one third of the interval before dawn. Use UTC duration arithmetic, including nights that span a DST change. If either boundary cannot be calculated or dawn is at or before sunset, the derived night times are unavailable.

Vasl estimates Duha for Uzbekistan at 20 minutes after unadjusted sunrise, following [published Muslim Board guidance](https://muslim.uz/uz/e/post/20354-zuho-choshgoh-namozi-va-uni-o-qish-tartibi-3?page=1&per-page=1). Treat the value as an approximation. Return it only when sunrise and Dhuhr are available and the resulting instant is before Dhuhr. Manual sunrise offsets affect the displayed sunrise row. The estimate is separate from obligatory prayers and reminders. Outside Uzbekistan it is unavailable under this rule.
