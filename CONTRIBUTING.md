# Working on Vasl

Start here. Then read `docs/SPEC.md`, `docs/architecture.md` and the OpenSpec change your issue links to.

## Team and roles

| Who | Does |
|---|---|
| The founder (with Claude) | tasks, specs, architecture, scope, process; releases |
| sisharpchi (backend) | app `domain/`, `data/`, `config/`, fakes, view models with heavy logic (such as the zikr counter), CI, releases |
| NodirbekXaydarov (frontend) | app `ui/` (screens and their view models), `l10n/`, theme |
| whyTransistorExplode (hardware) | Prototype A hardware and firmware bring-up |

Found a problem in a plan, a spec or the architecture? Comment on the issue. Do not change specs, the architecture or the scope on your own.

## Flow

1. Take an issue assigned to you and comment that you started.
2. Branch from the latest `master`: `<issue number>-<short-name>`, for example `4-counting-rules`.
3. If your task group starts with a contract task, open that small pull request first (`docs/architecture.md`, "Contracts").
4. Work through your group in the change's `tasks.md`, test first (`docs/engineering/testing.md`).
5. Before the pull request:
   - app (in `app/`): after changing tables or ARB files, regenerate (`dart run build_runner build --delete-conflicting-outputs`, `flutter gen-l10n`); then `dart format .`, `flutter analyze` (no issues), `flutter test` (all pass);
   - firmware: `firmware/host-test/run.sh` ends with `ALL PASSED`.
6. Open a pull request into `master` using the template; tick your boxes in `tasks.md`. Write `Closes #N` only in the pull request that finishes the issue; a contract pull request says `Part of #N`.
7. Merge: CI green → you squash-merge. No approval is required; the other developer's review is requested and welcome, and any review thread is resolved before merging. The founder approves only releases.

You cannot push to `master`; GitHub enforces this.

## Guides

- `docs/architecture.md`: layers, folders, ownership, contracts.
- `docs/engineering/testing.md`: kinds of tests and how to write them.
- `docs/engineering/git-and-releases.md`: branches, commits, reviews, versions, releases.
- `docs/engineering/specs.md`: OpenSpec, which document says what.
- `AGENTS.md`: rules for AI coding agents and for the people driving them.

## Rules

- Everything in the repository is in English.
- The repository is private (trade secret). Do not share code, docs or data outside the team.
- No secrets and no personal data. Files in `data/` use person codes (p01, p02…), never names.
- No new dependency or asset (package, font, recording) beyond the change's design without the founder's agreement.
- Tap thresholds and the tap algorithm change only on the basis of recorded data (`data/`, SPEC §4.3).
- Worship features (zikr, prayer times) are never behind a paywall.
