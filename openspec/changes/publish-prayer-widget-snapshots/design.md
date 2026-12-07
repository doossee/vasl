# Prayer widget snapshot design

Use the existing timetable repository as the source of truth. Add an immutable `PrayerWidgetSnapshot` in `app/lib/domain/models/prayer_widget_snapshot.dart` with city metadata, civil date, timetable entries, next prayer and `DateTime validUntil`. Expose `PrayerWidgetDestination.timetable` and `PrayerWidgetState` with unavailable, current and stale freshness. Freshness at the validity boundary is stale. A snapshot expires at the earlier of the next obligatory prayer and the selected city's next midnight. If the app cannot refresh a past snapshot, a surface must present it as stale.

## Contract

Add `PrayerWidgetSnapshots` in `app/lib/data/services/widgets/prayer_widget_snapshots.dart` exposing `Future<PrayerWidgetState> read()` and `Future<void> refresh()`. Define `prayerWidgetSnapshotsProvider` in dependencies, `FakePrayerWidgetSnapshots` in testing/fakes, and shared tests in test/data/services/widgets. The contract PR exposes the provider for override. Its implementation is supplied by the follow-up.

## Publication

The local implementation reads the current timetable, uses the injected clock, and derives expiry in the confirmed city's IANA time zone with the existing timezone dependency. It serializes refreshes, stores one versioned payload atomically, and clears it if there is no confirmed city. The payload includes only the city ID, name, country code, time zone, civil date, available UTC timetable entries, next obligatory prayer, validity and timetable destination. Exclude coordinates from the native payload. Use Android preferences private to the app, exposed by a method channel; notify registered Android widgets in the same app after a change. Use in-process storage for unsupported consumers. App Group setup and support for additional OS surfaces follow the surface verification and presentation issues.

Wire refresh on app entry/resume and after confirmed city or calculation settings change. Schedule refresh at the expiry from the published snapshot while the Flutter app is active. The platform reader uses the published expiry when the app cannot run. Document the Android storage contract and the checks for consumer issues.