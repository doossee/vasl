# Vasl app architecture

Status: decided 2026-11-27 by the founder and Claude. Changes to this document go through the founder.

It follows the Flutter team's recommended app architecture (docs.flutter.dev/app-architecture), with Riverpod instead of ChangeNotifier. The goal: two developers work in parallel without stepping on each other, and the ring, prayer times and qibla are added as new folders, not rewrites.

## Layers

```
 ui/       widgets (what the person sees)  →  view models (screen state and actions)
              │ reads providers only
 data/     repositories (source of truth)  →  services (database, vibration, BLE, sensors)
              │ uses
 domain/   models and rules (pure Dart: stages, progress, validation, calendar math)
```

| Layer | Contains | May import | Must not import |
|---|---|---|---|
| `lib/domain/` | models, pure rules, content catalogs | Dart SDK, pure-Dart packages such as `collection`, other `domain/` files | Flutter, drift, plugins, `data/`, `ui/` |
| `lib/data/` | repository interfaces and implementations, services, the database | `domain/`, drift, plugins | `ui/` |
| `lib/ui/` | view models (Riverpod Notifiers) and widgets | `domain/`, repository and service **interfaces**, `config/`, Flutter | drift, plugins, `*_drift.dart`, `*_prefs.dart` and other implementations |
| `lib/config/` | providers that wire implementations to interfaces | everything | — |

`test/architecture_test.dart` enforces the "must not import" column; each change's design.md lists the exact packages and file patterns. A widget never calls a repository: it reads a view model. A view model never touches the database: it calls a repository.

## Folders

```
app/
  lib/
    main.dart, app.dart            start-up and MaterialApp
    config/dependencies.dart       providers: clock, repositories, services
    domain/
      models/                      zikr, progress, validation, calendar
      catalog/                     ready-made zikrs
    data/
      database/                    AppDatabase, tables, migrations
      repositories/                <name>_repository.dart (interface, pure Dart)
                                   <name>_repository_<technology>.dart (implementation: _drift, _prefs)
      services/                    <name>.dart (interface), <name>_<technology>.dart (implementation)
    ui/
      core/theme/, core/widgets/   palette, shared widgets
      shell/                       tabs
      <feature>/view_models/       one view model per screen
      <feature>/widgets/           the screen and its parts
    l10n/                          ARB files and generated AppLocalizations
  testing/fakes/                   in-memory fakes shared by all tests
  test/                            mirrors lib/
  integration_test/                tests on an emulator or phone
```

Later changes add folders, not layers:

| Change | domain/ | data/ | ui/ |
|---|---|---|---|
| Ring layer | tap detection (SPEC §4.1, for raw rings), gesture mapping | `services/ring/` (BLE transport, protocol), `repositories/ring_repository.dart` | `taps/`, `dev_mode/`, ring line on Home |
| Prayer | prayer-time rules, Hijri date | `services/location`, `services/notifications`, `repositories/prayer_repository.dart` | `prayer/` |
| Qibla | qibla bearing | `services/compass` | `qibla/` |

The ring feeds the same `ZikrController` with `ZikrSource.ring`, so the count screen does not change.

## Who owns what

| Area | Default author and reviewer |
|---|---|
| `domain/`, `data/`, `config/`, `testing/fakes/`, view models with heavy logic (named in the change's design.md), CI, release workflow | sisharpchi (backend) |
| `ui/` (other view models and all widgets), `l10n/`, theme | NodirbekXaydarov (frontend) |
| `firmware/`, `docs/hardware/`, `data/` recordings | whyTransistorExplode (hardware) |
| `docs/`, `openspec/`, `AGENTS.md`, `CLAUDE.md` | the founder with Claude |

Ownership says who writes by default and who must review, not who may touch the folder. A small piece across the line is fine when the change's design.md assigns it.

## Contracts between backend and frontend

The interfaces in a change's `design.md` are the contract. When the frontend needs something the backend has not built yet:

1. The backend opens a **contract pull request** first: the interface or the view model's public API (bodies may throw `UnimplementedError`), its provider, and a fake in `testing/fakes/`. It says `Part of #N` so the issue stays open. It is small, and reviewers take it before other pull requests.
2. The frontend builds the screen against the fake, using provider overrides in tests.
3. The backend implements behind the same interface. The fake and the real implementation run the same contract test suite, so they cannot drift apart.

Changing a contract after it is merged needs a comment on the issue and the other developer's agreement.

## Rules that hold everywhere

- **State:** Riverpod 3 with hand-written providers (no code generation). Screen state lives in a view model (`Notifier` / `AsyncNotifier`), never in a repository.
- **Storage:** one drift database, `AppDatabase`. Every schema change bumps `schemaVersion`, adds a step-by-step migration (`dart run drift_dev make-migrations`) and a migration test. A migration must never lose zikr taps.
- **The count never resets by itself** (SPEC §9a R1): a tap is written as its own row immediately; totals are computed, never stored as a single number.
- **Time:** read `clockProvider`; never call `DateTime.now()` directly.
- **Platform plugins** (vibration, BLE, location, notifications) sit behind a service interface in `data/services/`, with a fake in `testing/fakes/`.
- **Errors:** the data layer throws; the view model catches and turns the error into state the screen shows (for example `saveFailed`). No empty `catch` blocks.
- **Text:** every user-visible string comes from `AppLocalizations` (uz, uz_Cyrl, ru, en). Religious texts live in the catalog, with a `reviewed` flag.
- **Look:** colors come only from `VaslColors`; spacing, sizes, radius and motion from `vasl_tokens.dart`; text styles from the theme; no hex values or bare numbers in widgets. No filled cards, thin dividers, one accent color. Who the design is for and why: `docs/design-profile.md`.
- **Material widgets** come from `package:material_ui/material_ui.dart`. `package:flutter/material.dart` and `package:flutter/cupertino.dart` are deprecated since Flutter 3.50 and are not imported.
- **Privacy:** no network, accounts, analytics or ads. The release manifest has no INTERNET permission.
- **Generated code** (`*.g.dart`, `app_localizations*.dart`) is committed and never edited by hand; CI checks it is current.
- **Dependencies:** a new package, font or recording needs the founder's agreement first.
