# Reference device walkthrough evidence (#70)

## Available evidence

The 6 December 2026 Android walkthrough is recorded in `docs/planning/reference-app-backlog.md` (Pillars 3.0.13 and Mindful 1.0.3 on an already configured device and account): entry points, visible controls and reference observations for prayer, settings, qibla, tracker, books, planner and widgets, with gated flows marked as drafts.

A physical reference Android phone is now connected: Xiaomi `2201116PG`, Android 13 (API 33), 1080 x 2400 at density 440, with Pillars **3.0.20** (versionCode 194) and Mindful **1.0.3** (versionCode 12) installed. Its screen is locked with a pattern/fingerprint prompt (`NotificationShade` / `Draw pattern or use fingerprint to unlock`), so the interactive screen-by-screen walkthrough cannot proceed until the owner unlocks the phone and leaves it on the home screen. There is no macOS/Xcode or iPhone/iOS simulator for iOS-only surfaces.

## Remaining checks

- Unlock the connected reference Android phone and keep it awake on the home screen with test data available.
- Walk Pillars 3.0.20 and Mindful 1.0.3 screens with test data: entry point, controls, back behavior, empty/denied/paid states and screenshots (the 6 December observations cover the earlier versions).
- Mark gated flows (premium/supporter, account, widgets not placed, notifications) and iOS-only surfaces explicitly.
- Record unresolved decisions and recommended next action in issue #70 for the founder.

## Decision needed

Unlock the connected reference Android phone (pattern/fingerprint) and leave it on the home screen so the Pillars 3.0.20 and Mindful 1.0.3 walkthrough can run; iPhone/iOS surfaces need an iPhone/macOS host or should be recorded as "then test" unverified.

The branch `70-reference-device-walkthrough` is preserved with this evidence note; issue #70 remains open until the phone is unlocked for the device walkthrough (or the founder confirms the 6 December observations are final evidence).
