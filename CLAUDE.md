# Vasl: context for Claude Code

## About the project
A minimalist smart ring for Muslims: zikr is counted with thumb taps, zikr mode is switched on by touching the mark with the other hand, the ring reminds about prayers, and qibla comes later. Full spec: `docs/SPEC.md`. **Read it before any work.**

## Name
The product is called **Vasl** (ring and app). "Zikr Ring" is only the old working name (and someone else's product, by iQibla); do not use it in new code or text. Details: `docs/brand.md`.

## Language
- All repository files are in **English**: docs, code comments, commit messages, PR descriptions. The other developers do not read Russian (decision 2026-11-27).
- Reply to each person in their own language: the founder writes in Russian, so reply to him in Russian; reply to the other developers in English.
- App UI strings are localized (`uz`, `uz_Cyrl`, `ru`, `en`); that is product content, not repo language.

## About the founder
- Lives in Uzbekistan and communicates in Russian.
- Not an engineer: does not solder and has not programmed microcontrollers before. Explain steps simply, one at a time, with exact commands and what he should see on screen.
- Physical actions (flashing firmware, tests on the hand, recording data) are done by him or by the hardware developer. Ask for terminal output, a screenshot or a video.
- Since 2026-11-27 three more developers have access to the private repository. One of them builds Prototype A from his own parts (not ring-shaped); requirements: `docs/hardware/prototype-parts.md`.

## Roles (decision 2026-11-27)
- **Developers** write the code (app, firmware) and build the hardware. They set up their own tools.
- **The founder together with Claude** own tasks, architecture, specs, splitting the work and the process. Claude does not write product code in the founder's sessions; it plans, specifies and reviews.
- When working for a developer: follow the assigned task and its plan. Changes to the spec, architecture or scope go to the founder first.

## Rules
- The repository is private (trade secret). Do not suggest publishing code or data. No patent will be filed (decision 2026-11-22).
- Do not commit secrets or personal data. `data/` contains no names, only person codes (p01, p02…).
- Before changing thresholds or the algorithm, rely on recorded data (`data/`), not guesses. Measure the metrics from SPEC §4.3.
- Minimalism: do not add features that are not in the SPEC without agreement.
- Worship (zikr, prayer times) is never put behind a paywall.

## Parts of the project
- `firmware/xiao-proto/`: Arduino firmware for Prototype A (Seeed XIAO nRF52840 Sense), v0.1.1. Board package "Seeed nRF52 Boards" (not mbed), library "Seeed Arduino LSM6DS3". **Not yet compiled for the board or tested on hardware**: the first build may fail.
- `firmware/host-test/`: logic tests that compile the sketch on a computer with Arduino stubs. Run `firmware/host-test/run.sh`.
- `tools/r02-stream/` (planned): Python + `bleak`, accelerometer stream from Colmi R02. Protocol: project `tahnok/colmi_r02_client`.
- `tools/analysis/` (planned): CSV analysis, threshold tuning.
- `app/` (planned): Flutter, 5 tabs. Approved design: `docs/superpowers/specs/2026-11-23-vasl-app-design.md`.

## Current stage
M1: the hardware developer builds Prototype A and does the first firmware upload. App: plan 1 (`docs/superpowers/plans/2026-11-24-vasl-app-1-foundation-zikr.md`) is ready for the developers.
