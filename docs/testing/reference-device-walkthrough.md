# Reference device walkthrough evidence (#70)

## Available evidence

The 6 December 2026 Android walkthrough is recorded in `docs/planning/reference-app-backlog.md` (Pillars 3.0.13 and Mindful 1.0.3 on an already configured device and account): entry points, visible controls and reference observations for prayer, settings, qibla, tracker, books, planner and widgets, with gated flows marked as drafts.

The current host has only the `flutter_api_36` Android emulator, with no installed Pillars or Mindful reference packages or signed-in test accounts. There is no connected physical Android reference phone and no macOS/Xcode or iPhone/iOS simulator for iOS-only surfaces. The walkthrough therefore cannot record new app version, platform, back behavior, empty/denied/paid state evidence per screen from this environment.

## Remaining checks

- Record app version and platform for each reference app on the connected reference Android phone.
- Walk every screen with test data: entry point, controls, back behavior, empty/denied/paid states and screenshots.
- Mark gated flows (premium/supporter, account, widgets not placed, notifications) and iOS-only surfaces explicitly.
- Record unresolved decisions and recommended next action in issue #70 for the founder.

## Decision needed

Connect the reference Android phone with Pillars and Mindful test data (and provide an iPhone/iOS device, or confirm iOS-only surfaces should be marked unverified), or confirm that the 6 December 2026 observations above are the final evidence for #70.

The branch `70-reference-device-walkthrough` is preserved with this evidence note; issue #70 remains open until the device walkthrough or founder decision is available.
