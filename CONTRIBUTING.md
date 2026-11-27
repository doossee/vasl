# Working on Vasl

Read first: `CLAUDE.md`, `docs/SPEC.md`, and the plan or document your issue links to.

## Roles

- **Developers** write the code (app, firmware) and build the hardware.
- **The founder** owns tasks, architecture, specs and scope, and approves merges. Reviews are prepared with Claude.
- Found a problem in a plan or the spec? Comment on the issue. Do not change the spec, the architecture or the scope on your own.

## Flow

1. Take an issue assigned to you and comment that you started.
2. Create a branch from `master`: `<issue number>-<short-name>`, for example `4-counting-logic`.
3. Follow the steps of the linked plan task in order. Tests come first: write the test, watch it fail, then implement.
4. Before the pull request:
   - app: `cd app && flutter test` passes and `flutter analyze` reports no issues;
   - firmware: `firmware/host-test/run.sh` ends with `ALL PASSED`.
5. Open a pull request into `master`:
   - title: the issue title;
   - body: `Closes #<issue>`, what changed, how you tested it (paste the last lines of the test output), screenshots or a video for UI and hardware.
6. Never push to `master` directly. The founder merges after review.

## Rules

- Everything in the repository is in English: code, comments, docs, commit messages.
- The repository is private (trade secret). Do not share code, docs or data outside the team.
- No secrets and no personal data. Files in `data/` use person codes (p01, p02…), never names.
- No new dependency or asset (package, font, recording) beyond the plan without the founder's agreement.
- Tap thresholds and the tap algorithm change only on the basis of recorded data (`data/`, SPEC §4.3).
- Worship features (zikr, prayer times) are never behind a paywall.
- Commit messages: short, with a type prefix: `feat:`, `fix:`, `docs:`, `test:`, `chore:`.
