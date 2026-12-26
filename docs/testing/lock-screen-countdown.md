# Lock screen and live countdown surface inventory (#65)

Issue #65 depends on the snapshot contract from #79, which is merged on `master` (`PrayerWidgetSnapshots`, `FakePrayerWidgetSnapshots`, the Android `vasl_prayer_widget` store and the `timetable` destination). This inventory records which platform surfaces can be implemented and verified before choosing the presentation.

## Android

- Native lock-screen app widgets were removed after Android 5.0 (API 21); the launcher widget path from #64 cannot be placed on the lock screen.
- The Android 16 emulator (`vasl_frontend_verify_20261222`) supports promoted ongoing notifications (Live Updates) and lock-screen notifications. A countdown presentation would be an ongoing/Live Update notification backed by the published snapshot, showing the next prayer countdown, rollover, stale/unavailable states and opening the Prayer timetable on tap. It needs notification permission handling and Android 16 emulator verification.
- The #79 snapshot publisher is Android-only and already refreshes on city/settings changes and at the next prayer or city midnight while active; #64 added a native expiry alarm for inactive redraws.

## iOS

- Lock-screen widgets use WidgetKit accessory families (iOS 16+) and live countdowns use ActivityKit Live Activities (iOS 16.1+).
- Both require a new WidgetKit/ActivityKit extension target, App Group container setup and shared snapshot publication; #79 explicitly left App Group setup to follow-up surface verification.
- Building and verifying these requires macOS with Xcode and an iPhone or iOS simulator. This Windows host has neither Xcode nor an iPhone, so this surface is blocked on platform tooling and device verification.

## Decision needed

Should #65 implement the Android ongoing/Live Update notification countdown against the published snapshot and leave iOS WidgetKit/Live Activities as a blocked iPhone/macOS verification item, or wait for iOS/macOS surface approval? The branch is preserved with this inventory while the decision is pending; the issue remains open.
