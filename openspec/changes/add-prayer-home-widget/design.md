# Prayer home-widget design

## Data and states

Both Android widgets read the `snapshot` value from the app-private SharedPreferences file `vasl_prayer_widget` documented by #79. A missing, unreadable or unknown-version payload is unavailable. A snapshot is stale at or after `validUntil`; before that instant it is current. Times render as 24-hour `HH:mm` in the snapshot's `timeZoneId`. Entries follow the canonical order Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha.

## Presentation

`app/android/app/src/main/kotlin/uz/vasl/app/PrayerWidgetPresenter.kt` parses the payload and produces the localized text for a widget kind, instant and locale. `PrayerWidgetNextProvider` renders the 2x1 next-prayer widget and `PrayerWidgetListProvider` renders the resizable day-list widget through `PrayerWidgetViews`. Both use `@drawable/widget_background` and color resources matching the Vasl palette. Missing and stale states show localized guidance inside the widget. Root views expose a localized content description and open the timetable when tapped.

Strings live in Android resources for `en`, `ru`, `uz` and `uz-Cyrl`, including prayer names. Layouts and content descriptions carry the same state and action to TalkBack.

## Navigation

`WidgetNavigation` builds the launch intent with action `uz.vasl.app.action.OPEN_PRAYER_TIMETABLE` and extra destination `timetable`. `MainActivity` exposes `uz.vasl.app/prayer_widget_launch` to Flutter: `takeInitial` returns the pending destination from the launch intent and native calls `open` when a new intent arrives in the running activity.

`app/lib/data/services/widgets/prayer_widget_launch.dart` defines `PrayerWidgetLaunches` with `takeInitial()` and `watch()`, implemented by `PrayerWidgetLaunchChannel`, overridden in tests with `FakePrayerWidgetLaunches` at `prayerWidgetLaunchesProvider`. `VaslShell` selects the Prayer tab for a `timetable` destination and keeps its existing tab state otherwise.

## Updates and verification

`PrayerWidgetSnapshotStore` calls `PrayerWidgetUpdater.updateAll` after a successful publish. The updater schedules a native alarm at `validUntil` so widgets redraw into the stale state while the app is inactive, and `PrayerWidgetNextProvider` and `PrayerWidgetListProvider` handle the snapshot broadcast and periodic update. `docs/testing/prayer-home-widget.md` records the emulator check, screenshots and the state/accessibility matrix. A debug test channel exposes the presenter output and rendered RemoteViews texts to the device integration test; it is registered only in debug builds.
