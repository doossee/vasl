# Prayer widget snapshot

Android home widgets in the Vasl app can read the string key `snapshot` from the private SharedPreferences file `vasl_prayer_widget`. A missing value means the timetable is unavailable. A successful replacement or removal sends the package-scoped `uz.vasl.app.PRAYER_WIDGET_SNAPSHOT_CHANGED` broadcast. Widget providers can handle that action to redraw. Rendering and handling the timetable destination belong to the consumer.

Version 1 is a single JSON object. `cityId`, `cityName`, `countryCode` and `timeZoneId` identify the confirmed city. `date` is its civil date encoded as ISO 8601 UTC midnight. `entries` maps prayer names to UTC epoch milliseconds. `nextPrayer` is nullable and has `prayer` and `at` fields. `validUntil` is UTC epoch milliseconds. At or after that instant the payload is stale until the app publishes again. The `destination` value is `timetable`. An unknown version should be treated as unavailable.

The app republishes on opening, resuming, confirmed-city or calculation-setting changes, and at the next obligatory prayer or the selected city's midnight while active. When the app is suspended, use the published expiry to detect stale data. System surface verification and setup for additional platforms are tracked in #64 and #65.

## Verification

From `app/` run `flutter test integration_test/prayer_widget_snapshot_device_test.dart -d <android-device>` to exercise the native publication, replacement and removal path.
