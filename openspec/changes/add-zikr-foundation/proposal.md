# Proposal: app foundation and zikr by touching the screen

## Why

The first ring is weeks away, and the founder wants acquaintances to test the app before it arrives. This change gives them a working zikr counter on the phone and lays the foundation that the ring layer (next change), prayer times and qibla build on. It implements the approved app design (`docs/superpowers/specs/2026-11-23-vasl-app-design.md`) and SPEC.md §3.1 (vibration), §7 (app) and §9a R1 (the count never resets by itself).

## What Changes

- New Flutter app in `app/` with the layered structure from `docs/architecture.md`, strict analysis and CI checks on every pull request.
- Zikr by touching the screen: ready-made sequences, custom zikr, stages, vibration, −1, and a count that survives closing the app, the system killing it and a phone reboot.
- History by day, week and month.
- Home, Zikr and Settings tabs; dark and light themes; four interface languages.
- Unreviewed religious texts are hidden from builds for acquaintances.
- A release workflow that builds the APK from a version tag, and a phone check the founder runs on his Android phone.

## Capabilities

### New Capabilities

- `zikr-counting`: counting taps into stages and sequences, vibration, −1, and saving every tap so the count never resets by itself.
- `zikr-library`: the zikrs a person can pick: ready-made sequences, custom zikr, hiding unreviewed texts.
- `zikr-history`: totals by day, week and month.
- `app-shell`: tabs, the home screen, and app-wide guarantees such as no network access.
- `app-settings`: theme and interface language.

### Modified Capabilities

None (first change).

## Impact

- New code: `app/` (Flutter), `.github/workflows/` (CI and release).
- New content: `docs/content/zikr-texts.md` (texts for the reviewer), `docs/testing/plan-1-phone-check.md`.
- Dependencies (agreed in the approved design): flutter_riverpod 3.5.0, drift 2.35.4, drift_flutter 0.3.1, drift_dev 2.35.3, build_runner 2.17.1, shared_preferences 2.5.6, intl 0.20.3, vibration 3.2.1, flutter_lints. Added by this change: collection (pure-Dart equality), material_ui 1.11.1 (Material widgets; Flutter 3.50 deprecates the SDK's own Material library) and the Flutter SDK packages flutter_localizations and integration_test.
- Asset needing the founder's consent in issue #2: the Amiri 1.003 Arabic font (OFL, about 1 MB).
- No network permission, no accounts, no analytics.
