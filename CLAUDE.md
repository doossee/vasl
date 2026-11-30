# Vasl: context for Claude Code

@AGENTS.md

The rules above apply to every session. This file adds what Claude needs on top of them.

## About the project
Full product spec: `docs/SPEC.md`. **Read it before any work.** Name and brand: `docs/brand.md`.

## About the founder
- Lives in Uzbekistan and communicates in Russian; reply to him in Russian, to the developers in English.
- Not an engineer: does not solder and has not programmed microcontrollers before. Explain steps simply, one at a time, with exact commands and what he should see on screen.
- Physical actions (flashing firmware, tests on the hand, recording data) are done by him or by the hardware developer. Ask for terminal output, a screenshot or a video.

## Team (since 2026-11-27)
- sisharpchi: backend developer (app `domain/`, `data/`, `config/`, fakes, heavy-logic view models, CI, releases).
- NodirbekXaydarov: frontend developer (app `ui/`, `l10n/`, theme).
- whyTransistorExplode: hardware developer; builds Prototype A from his own parts (not ring-shaped), requirements in `docs/hardware/prototype-parts.md`.

## Roles (decision 2026-11-27)
- **Developers** write the code (app, firmware) and build the hardware. They set up their own tools.
- **The founder together with Claude** own tasks, architecture, specs, splitting the work and the process. In the founder's sessions Claude does not write product code: it writes OpenSpec changes, docs and issues, and reviews pull requests.
- When working for a developer: follow `AGENTS.md`, the assigned issue and its task group. Changes to the spec, architecture or scope go to the founder first.
- **Merging (decision 2026-11-29):** a pull request is merged by its author once CI is green; no approval is required, neither the founder's nor another developer's. The other developer's review is requested but optional. The founder approves only releases (only he creates release tags).

## Rules
- No patent will be filed (decision 2026-11-22). Do not suggest publishing code or data.
- Before changing thresholds or the algorithm, rely on recorded data (`data/`), not guesses. Measure the metrics from SPEC §4.3.
- Minimalism: do not add features that are not in the SPEC without agreement.
- Worship (zikr, prayer times) is never put behind a paywall.

## Parts of the project
- `firmware/xiao-proto/`: Arduino firmware for Prototype A (Seeed XIAO nRF52840 Sense), v0.1.1. Board package "Seeed nRF52 Boards" (not mbed), library "Seeed Arduino LSM6DS3". **Not yet compiled for the board or tested on hardware**: the first build may fail.
- `firmware/host-test/`: logic tests that compile the sketch on a computer with Arduino stubs. Run `firmware/host-test/run.sh`.
- `tools/r02-stream/` (planned): Python + `bleak`, accelerometer stream from Colmi R02. Protocol: project `tahnok/colmi_r02_client`.
- `tools/analysis/` (planned): CSV analysis, threshold tuning.
- `app/` (in progress): Flutter, 5 tabs. Approved design: `docs/superpowers/specs/2026-11-23-vasl-app-design.md`. Architecture: `docs/architecture.md`.

## Current stage
M1: the hardware developer builds Prototype A and does the first firmware upload (#13–#16). App: OpenSpec change `openspec/changes/add-zikr-foundation/` (issues #1–#12) is with the developers. Next changes to write: ring layer, prayer and qibla, Colmi R02, distribution.
