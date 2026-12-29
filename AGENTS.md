# Rules for AI agents

For any AI coding agent working in this repository (Claude Code, Cursor, Codex, Copilot and others). People start with `CONTRIBUTING.md`.

## The project

**Vasl** is a minimalist smart ring for Muslims and its Flutter app: zikr is counted by thumb taps (ring) or by touching the screen (app), zikr mode is switched on by touching the mark with the other hand, the ring and the app remind about prayers, qibla comes later. "Zikr Ring" is an old working name and someone else's product; never use it. The repository is private and a trade secret.

| Path | What |
|---|---|
| `app/` | Flutter app (Android first, iOS must compile) |
| `firmware/xiao-proto/`, `firmware/host-test/` | Prototype A firmware (Seeed XIAO nRF52840 Sense) and its host tests |
| `openspec/` | specs: `specs/` is current behavior, `changes/` is work in progress |
| `docs/SPEC.md` | product, hardware, tap algorithm, BLE protocol |
| `docs/architecture.md` | app layers, folders, ownership, contracts |
| `docs/engineering/` | testing, git and releases, specs |
| `data/` | tap recordings, person codes only (p01, p02…) |

## Before you change anything, read

1. The GitHub issue you are working on.
2. Its OpenSpec change: `proposal.md`, `design.md` (exact interfaces and file paths), your group in `tasks.md`, and `specs/`.
3. `docs/architecture.md` and `docs/engineering/testing.md`; for any screen or widget, also `docs/design-profile.md`.
4. The SPEC.md sections the change names.

## How to work

1. Stay inside your issue's task group. Anything else you notice goes into a note for the person, not into the diff.
2. For anything larger than a few lines, show the person your plan before editing.
3. Test first: write the test from the scenario with its exact values, run it, show it failing, then implement.
4. Before you say "done", run the checks and show the last lines of their output:
   - app (in `app/`): after changing tables or ARB files, `dart run build_runner build --delete-conflicting-outputs` and `flutter gen-l10n`; then `dart format .`, `flutter analyze`, `flutter test`;
   - firmware: `firmware/host-test/run.sh` (must end with `ALL PASSED`);
   - specs: `OPENSPEC_TELEMETRY=0 openspec validate --all --strict`.
   No output, no claim.
5. Tick the boxes in `tasks.md` for the work you did, in the same pull request.
6. Work on the branch `<issue number>-<short-name>`; commit with Conventional Commits in English (`feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `chore:`, `ci:`). Never push to `master`, never merge.

## Never

- Edit `openspec/specs/`, a change's `proposal.md`, `design.md` or `specs/`, `docs/SPEC.md`, `docs/architecture.md`, or the app design document. If they look wrong, write a comment for the issue instead.
- Add a dependency, font, image or recording that the change's design does not list.
- Change tap thresholds or the tap algorithm; that needs recorded data in `data/` and the founder.
- Skip, weaken or delete a test, or add `// ignore:` to pass a check.
- Edit generated files (`*.g.dart`, `app_localizations*.dart`); regenerate them.
- Break the layer rules: Flutter, drift or plugins in `lib/domain/`; drift or plugins in `lib/ui/`.
- Import `package:flutter/material.dart` or `package:flutter/cupertino.dart` (deprecated since Flutter 3.50); Material widgets come from `package:material_ui/material_ui.dart`.
- Call `DateTime.now()` (use `clockProvider`), hardcode user-visible text (use `AppLocalizations`), colors (use `VaslColors`), or spacing, sizes and font sizes (use `vasl_tokens.dart` and the theme's text styles).
- Commit secrets, keystores, `key.properties`, `.env` files, or names of people.
- Send repository content anywhere except the person's own coding agent, or suggest publishing it.
- Invent a value the spec does not give. Ask.
- Add a GitHub Actions workflow on a macOS runner: one macOS minute uses ten of the account's included minutes. Check iOS on a Mac locally; a macOS workflow needs the founder's approval and runs only by hand (`workflow_dispatch`).

## Language

Everything in the repository is English. Reply to each person in their own language: the founder writes Russian, the developers write English. App UI strings are localized (uz, uz_Cyrl, ru, en).

## For the people driving agents

- You are the author of every line your agent writes. Read the whole diff before you commit.
- The code is a trade secret: turn off training on your data in your agent's privacy settings, and do not paste repository code into other chat assistants.
- Keep steps small: one checkbox of `tasks.md` at a time, tests run after each.
- With OpenSpec skills installed (`docs/engineering/specs.md`), `/openspec-apply-change add-zikr-foundation` works, but tell the agent your task group number so it does not start other groups.
- Before asking for review, have your agent review your branch against the change's specs and `docs/engineering/git-and-releases.md`.
