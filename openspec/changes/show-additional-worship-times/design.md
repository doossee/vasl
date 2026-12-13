# Additional worship times design

## Timetable integration

Add `PrayerAdditionalTimesSection` in `app/lib/ui/prayer/widgets/prayer_additional_times_section.dart`. `PrayerTimetableScreen` supplies the currently displayed `PrayerTimetable` after its scheduled rows. Sunrise remains in the daily schedule. The timetable screen owns loading, missing-city and retry states.

| Row | Timetable value |
| --- | --- |
| Approximate Duha start | `additionalTimes?.duha` |
| Middle of the night | `additionalTimes?.middleOfNight` |
| Start of the last third | `additionalTimes?.lastThird` |

Convert the UTC instants using the selected city's IANA time zone. Show minute-level local times and include a localized date when a night value falls after midnight. Retain each row's label and show unavailable for missing values. Expose the semantic heading and each label with its value.

## Reviewed boundaries

The #31 contract uses unadjusted sunset to true dawn for the night interval, based on the published Fatwa Center answer. Approximate Duha in Uzbekistan follows the published Muslim Board guidance and uses the unadjusted sunrise. The project requester confirmed the boundary review. The view uses the provider's reviewed values, including any independent offset applied to the sunrise row.

## Verification

Use the Prayer tab with the `prayerRepositoryProvider` overridden in `app/test/ui/prayer/widgets/prayer_additional_times_test.dart`. Check the reviewed date, the following day with missing values, and retry after a repository error. Verify accessible labels in all four locales and both themes at 320 × 568 dp and 2× text.
