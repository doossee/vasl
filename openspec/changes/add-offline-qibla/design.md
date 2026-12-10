## Context

Issue #78 follows #73. See the approved app design, sections 5 and 9, and SPEC sections 3.3 and 7. The confirmed city is the offline origin. Selecting a city neither starts a compass nor requests location permission.

## Decisions

- `app/lib/data/services/compass/qibla.dart`: `Qibla.loadBearing()` returns `Future<double?>` in degrees clockwise from true north. `Qibla.watchGuidance()` returns `Stream<QiblaGuidance>`. Each call reads the current confirmed city; reopen the stream when the city changes or the screen resumes. A standalone bearing read does not start sensors.
- `app/lib/domain/models/qibla.dart`: `QiblaGuidance` exposes `status`, nullable `bearing` and nullable `turn`. `QiblaStatus` contains `locationUnavailable`, `headingUnavailable`, `calibrationNeeded`, `turning` and `aligned`. Positive turn means clockwise, and the half-turn tie is -180°. Retain the bearing when heading is unavailable or needs calibration.
- Export `qiblaProvider` from `app/lib/config/dependencies.dart`; provide `app/testing/fakes/fake_qibla.dart` for test overrides. Run the common contract suite against the fake and the local service.
- Compute the initial great-circle bearing to 21.42250° N, 39.82618° E using the [German Archaeological Institute gazetteer](https://gazetteer.dainst.org/doc/1008211.html). Treat coincident and antipodal origins as unavailable because they have no unique initial bearing.
- Implement under `app/lib/data/services/compass/`. Use an event channel with native Android and iOS compass adapters and no new package. Android converts a magnetic azimuth to true north with the OS geomagnetic model and confirmed city. iOS uses Core Location true heading when it is available under existing foreground authorization. If true heading is unavailable, keep the numeric bearing independently. Use the OS invalid or unreliable accuracy signal for calibration.
- Use only active foreground readings and stop the native subscription on cancellation. The frontend owns screen haptics and presentation.
