# Git, reviews and releases

We use **GitHub flow**: one long-lived branch, `master`, which is always green and releasable. Every piece of work is a short branch merged through a pull request. Releases are tags on `master`.

## Where you may push

| Where | Who | How |
|---|---|---|
| `master` | nobody directly | only through a pull request with green checks (enforced by a GitHub ruleset); no approval is required. The founder may push docs and specs directly. |
| your branch `<issue>-<short-name>` | its author | push freely; `git push --force-with-lease` is fine on your own branch |
| someone else's branch | nobody | suggest changes in the review instead |
| tags `app-v*`, `fw-v*` | the founder | created with a GitHub Release (enforced by a ruleset) |

## Branches and commits

- One issue = one branch = one pull request. A contract task (see `docs/architecture.md`) is a second, earlier pull request for the same issue.
- Branch name: `<issue number>-<short-name>`, for example `6-zikr-repository`, `6-zikr-repository-contract`.
- Branch from the latest `master`. Before asking for review, update it: `git fetch && git rebase origin/master`.
- Commit messages use Conventional Commits in English: `feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `chore:`, `ci:`, with an optional scope, e.g. `feat(zikr): persist taps`.
- Keep pull requests small: aim for under 400 changed lines, not counting generated files.
- Never commit secrets, keystores, `key.properties`, or personal data; `data/` uses person codes (p01, p02…).

## Pull requests

1. Open it as a draft early if you want feedback.
2. Title: Conventional Commits format, because it becomes the commit on `master` (squash merge). Example: `feat(zikr): add count screen`.
3. Fill in the template: `Closes #<issue>` for the pull request that finishes the issue, `Part of #<issue>` for a contract pull request or when the founder still has to check something (the phone check); what changed; how you tested it (paste the last lines of the test output); screenshots or a video for UI and hardware; the checked boxes in `tasks.md`.
4. Mark it ready for review when CI is green.

## Review

Order: **CI green → the author squash-merges.** No approval is required, neither the founder's nor another developer's (decision 2026-11-29). The founder approves only releases: only the founder creates release tags. A review by the other developer is still requested and is welcome; the founder and Claude may comment on any pull request.

| Pull request | Review requested from |
|---|---|
| app, written by sisharpchi | NodirbekXaydarov |
| app, written by NodirbekXaydarov | sisharpchi |
| firmware, hardware, `data/` recordings | sisharpchi |

GitHub requests the review automatically (`.github/CODEOWNERS`). The reviewer is the other app developer, whichever folders the pull request touches. The author does not have to wait for it, but a reviewer's comments are answered before merging: every review thread must be resolved (enforced). A change to specs, architecture, scope, tap thresholds or the tap algorithm still goes to the founder first, as an issue comment, before anyone writes it.

The reviewer checks:
- every scenario in the change's specs that this task covers has a test, and the test would fail without the code;
- the code matches the interfaces in the change's `design.md` and the layer rules in `docs/architecture.md`;
- no new dependency or asset without the founder's agreement; no thresholds changed without recorded data;
- strings come from `AppLocalizations`, colors from `VaslColors`, spacing and sizes from `vasl_tokens.dart`, text styles from the theme, time from `clockProvider`;
- errors reach the person (no empty `catch`), large text and screen readers work;
- no secrets, no personal data, generated files regenerated rather than edited.

Comment prefixes: `blocking:` (must change before merge), `question:`, `nit:` (optional). The author answers every comment; the reviewer resolves the thread. Review within one working day.

Merging: the author merges once the checks are green and every review thread is resolved; **squash merge only**; the branch is deleted automatically; `Closes #N` closes the issue.

## Versions

- App: SemVer in `app/pubspec.yaml`, `version: MAJOR.MINOR.PATCH+BUILD`. While testing with acquaintances, MAJOR is 0; each finished OpenSpec change raises MINOR; a fix raises PATCH. BUILD goes up by one on every release and is never reused (it is Android's versionCode).
- Firmware: `FW_VERSION` in the sketch.
- Tags carry the component: `app-v0.1.0`, `fw-v0.1.1`.
- `app/CHANGELOG.md` and `firmware/CHANGELOG.md`: one line per user-visible change, newest first.

## Releasing the app

1. The founder decides to release.
2. sisharpchi opens a release pull request `chore(release): app 0.1.0`: bumps `version` and BUILD, adds the `CHANGELOG.md` entry.
3. After it is merged, the founder publishes a GitHub Release on `master` with a new tag `app-v0.1.0`. Publishing starts the release workflow, which builds the signed APK and uploads it to that release within a few minutes.
4. sisharpchi runs `integration_test/` on a phone; the founder runs the phone check from `docs/testing/` and reports in the release.
5. The founder sends the APK to testers through the private Telegram group. The repository and its releases stay private.

A fix to a released version follows the same steps with a PATCH bump.

## The signing key

Android accepts an update only if it is signed with the same key as the installed app. A tester whose app was signed with a different key must uninstall it, and that deletes their zikr history.

- The founder creates the release key once, before the first APK reaches anyone other than himself.
- It is kept in two offline places (for example an encrypted USB drive and a password manager) and in the repository's Actions secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
- It is never committed and never sent in chat.
