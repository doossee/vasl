# Verify the lock-screen prayer countdown (#65)

Android has no lock-screen app widgets. The Android surface is an ongoing, silent, public notification on channel `vasl_prayer_countdown` (id `6501`) driven by the published `vasl_prayer_widget` snapshot. Tapping it opens the Prayer timetable through `WidgetNavigation`.

## Android check

| State | What to check |
|---|---|
| Current | With the 2026-12-07 Tashkent snapshot (next Isha at 13:12 UTC), the notification shows **Next prayer: Isha**, **Tashkent · 18:12**, a live Chronometer starting at 1:12:00 and content description **Next prayer: Isha at 18:12 in Tashkent. Open prayer timetable.** It is ongoing, silent, public on the lock screen and opens the timetable when tapped. |
| Stale | At 13:12 UTC the notification shows **Prayer times are out of date** / **Open Vasl to refresh.** and hides the Chronometer. |
| Unavailable | With no snapshot or an unknown version, it shows **Prayer times unavailable** / **Open Vasl to choose a city.** |
| Updates | Publishing a replacement snapshot (for example Isha 13:17 UTC) updates the text to **Tashkent · 18:17**; after Isha the refreshed snapshot shows **Next prayer: Fajr** / **Tashkent · 06:06**. App resume, snapshot publish and the native expiry alarm all refresh the notification. |
| Localization | `en`, `ru`, `uz` and `uz_Cyrl` titles, text, channel name and remaining-time description are localized. |
| Permission | Posting is skipped when notifications are disabled or Android 13+ notification permission is not granted; resuming after permission is granted posts it. |
| Layouts | The collapsed custom view is a compact two-line layout (13sp title and a 12sp text/18sp Chronometer row under 48dp) so the countdown stays visible; the expanded view uses the larger 16sp/14sp/24sp layout. |
| Language and precision | The notification resolves the saved app language (`flutter.settings.localeTag`) and refreshes when the language setting changes. When Android 12+ exact-alarm access is unavailable, it avoids a live Chronometer and shows the static remaining time instead so a delayed expiry cannot show a negative countdown. |

## Automated verification

From `app/`:

```sh
flutter test -d <android-emulator-id> integration_test/prayer_countdown_device_test.dart
```

The Android integration test publishes fixture snapshots through the real snapshot store, advances the native test clock, asserts current/stale/unavailable states, remaining milliseconds, all four locales, saved-locale resolution, live-countdown precision capability, the timetable destination and (when notification permission is granted) active notification properties.

On the Android 16 `flutter_api_36` emulator the integration test passed (`+1: All tests passed!`) and `dumpsys notification` showed id `6501`, channel `vasl_prayer_countdown`, `ONGOING_EVENT|ONLY_ALERT_ONCE`, `vis=PUBLIC`, `sound=null`, title **Next prayer: Isha**, text **Tashkent · 09:42**. The shade screenshot on `evidence/65-lock-screen-countdown` shows the unavailable state rendered by the real app.

## iPhone/iOS check

iOS lock-screen widgets (WidgetKit) and Live Activities (ActivityKit) need an App Group container, extension targets, macOS/Xcode and an iPhone/simulator. That check is not available on this Windows host: **then test** on an iPhone/macOS host when available. The Android countdown is implemented and verified here.

## Test-first record

The countdown integration test was written before the native presenter and notifier; before implementation the debug channel and notification code were absent. After implementation the focused Android test passes and the emulator notification check succeeded.

## Verification record

```text
Android emulator integration test: +1: All tests passed!
Strict OpenSpec: Totals: 26 passed, 0 failed (26 items)
```
