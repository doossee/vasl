# Specs with OpenSpec

We write what the software must do with [OpenSpec](https://github.com/Fission-AI/OpenSpec) (CLI 2.x, MIT). It keeps behavior as plain Markdown that people and AI agents both read.

## Which document says what

| Document | Says | Changed by |
|---|---|---|
| `docs/SPEC.md` | the product: ring, hardware, tap algorithm, BLE protocol, data format | the founder with Claude |
| `docs/superpowers/specs/2026-11-23-vasl-app-design.md` | the approved app design: screens, phases, decisions | the founder with Claude |
| `docs/architecture.md` | how the app code is organized | the founder with Claude |
| `openspec/specs/<capability>/spec.md` | how the software behaves **now**: requirements and scenarios | only by archiving a change |
| `openspec/changes/<change>/` | work in progress: `proposal.md` (why), `design.md` (interfaces, decisions, owners), `tasks.md` (issues), `specs/` (requirement deltas) | the founder with Claude; developers tick boxes in `tasks.md` |

SPEC.md and the design document stay as they are: they are the background a change is written from. `openspec/specs/` grows one archived change at a time.

## The life of a change

1. **Propose** (founder with Claude): write `openspec/changes/<id>/` and run `openspec validate <id> --strict`. Merge it to `master`.
2. **Issues**: one GitHub issue per task group in `tasks.md`, assigned to the owner named there.
3. **Apply** (developers): implement your task group, test first, tick its boxes in `tasks.md` in the same pull request.
4. **Archive** (founder): when every group is merged, `openspec archive <id>` moves the change to `openspec/changes/archive/` and merges its deltas into `openspec/specs/`.

Found a problem in a spec or a design? Comment on the issue. Developers do not edit `openspec/specs/` or a change's `specs/`, `proposal.md` or `design.md`. To suggest new behavior, open an issue and describe it; the founder decides whether it becomes a change.

## When a change is needed

Needed: anything a person or another component can observe changing (a new screen, a new rule, a new BLE message, a new vibration).

Not needed (a plain issue and pull request is enough): a bug fix that restores specified behavior, refactoring, tests, tooling, CI, typos.

## Writing specs

- One requirement = one behavior, with `SHALL` or `MUST`, under 500 characters.
- Every requirement has at least one `#### Scenario:` with `- **WHEN**` and `- **THEN**` lines (`- **AND**` for more).
- Scenarios carry exact values (33, 400 ms, `#0B0B0B`, 2026-11-23); they become test cases one to one.
- No code, file names or class names in specs: those go in `design.md`.
- Deltas: `## ADDED Requirements`, `## MODIFIED Requirements` (the whole requirement, same title), `## REMOVED Requirements` (with **Reason** and **Migration**), `## RENAMED Requirements`.
- Change ids are verbs in kebab-case (`add-ring-layer`); capability names are nouns (`zikr-counting`).

## Commands

Install the CLI yourself (Node 22.20 or newer), the same version CI uses: `npm i -g @fission-ai/openspec@2.2.0`. Turn off its anonymous telemetry: `export OPENSPEC_TELEMETRY=0`.

```bash
openspec list                     # changes in progress and their task counts
openspec show add-zikr-foundation # read a change
openspec validate --all --strict  # what CI runs
```

`openspec init --tools <your agent>` (for example `claude` or `cursor`) installs OpenSpec skills such as `/openspec-apply-change` for your AI agent. It does not overwrite `openspec/config.yaml`. Agent setup is personal: do not commit files it creates outside `openspec/`.
