# Vasl: product and prototype specification

Version: 0.3 · Date: 2026-11-22 · Name: **Vasl** (see `docs/brand.md`) · Status: draft, concept locked, prototypes not built

> The repository is **private**: firmware, algorithm, data and plans are trade secrets. We are not filing a patent (Decision 2026-11-22): we protect ourselves through brand, reliability and service.

---

## 1. The product in brief

A thin, minimalist smart ring without a screen, for Muslim men and women.

- **Zikr (dhikr, tasbih)** is counted with light taps of the thumb on the palm side of the ring.
- Zikr mode is **switched on deliberately with the other hand**: touch and hold the small sensor mark on the back of the ring.
- The ring **reminds you of prayer (salah)** with vibration and a flash of the mark.
- In the second version, **qibla** arrives: a flat-palm gesture turns on the compass, and the ring guides you toward the direction by blinking and vibrating.
- All settings (gestures, vibration, light) are made in a minimalist app, modeled on Nothing X.

Audience: men and women, practicing Muslims. First Uzbekistan and Central Asia, then global.

### Principles
1. **Minimalism.** No screen, no extra features. The app contains only what people actually use.
2. **Discretion.** Zikr with one hand, invisible to others.
3. **Counting reliability matters most.** A missed or extra count during worship is psychologically unpleasant.
4. **Worship is free.** Zikr and prayer times are never put behind a subscription.

---

## 2. Terms

| Term | Meaning |
|---|---|
| Mark | A small zone on the back (top) side of the ring: touch sensor + LED. Its shape is set by the case design (dot, line, crescent, etc.) |
| Tap | A light strike of the thumb on the palm side of the ring |
| Zikr mode | The state in which taps are counted. Outside this mode, taps are ignored |
| Sequence | A set of stages with targets, e.g. 33 / 33 / 34 |
| Jerk | Magnitude of the difference between acceleration vectors of adjacent samples, g |
| Motion level | Smoothed jerk; shows that the hand is moving |

---

## 3. Interaction (functional specification)

### 3.1 Ring states

```
              hold mark ≥ HOLD_MS              tap (passed filters)
  ┌──────┐ ─────────────────────────────▶ ┌────────────┐ ──────────┐
  │ IDLE │                                │ ZIKR_ACTIVE│ ◀─────────┘ (+1, feedback)
  └──────┘ ◀───────────────────────────── └────────────┘
     ▲        hold mark / timeout IDLE_TIMEOUT / command from app
     │
     └── gesture "flat palm + rocking + holding still" ──▶ QIBLA_SEARCH (v2) ──▶ IDLE (when found / on timeout)
```

| Transition | Condition | Feedback |
|---|---|---|
| IDLE → ZIKR_ACTIVE | Hold the mark ≥ `HOLD_MS` (default 1200 ms). Fallback: command from the app; optionally a special tap rhythm | Vibration 200 ms + mark lit for 500 ms |
| ZIKR_ACTIVE: tap | The tap passed all filters (section 4) | Vibration 40 ms + flash 30 ms (both can be turned off) |
| End of stage | Stage count = target | Vibration 400 ms + flash 400 ms |
| End of sequence | All stages completed | 3 × 150 ms + 1 s flash |
| ZIKR_ACTIVE → IDLE | Hold the mark / no taps for `IDLE_TIMEOUT` (25 s) / command | 2 × 80 ms + short flash |
| Correction −1 | Gesture TBD (candidate: double tap with a pause < 250 ms). Can be turned off | Special short vibration |

### 3.2 Prayer reminder
- Times are calculated by the **phone** (calculation library + selected method + manual adjustment of ±N minutes for each prayer).
- The phone sends the ring the schedule for the day in advance, so the reminder works even without a connection.
- Signal: vibration pattern + flash of the mark. Configurable: the pattern, the number of repeats and how many minutes in advance.
- After a prayer, the ring can suggest zikr with a vibration (option).

### 3.3 Qibla (version 2, requires a magnetometer)
1. Gesture: fingers together, palm parallel to the ground, rocking back and forth, then holding still for ≥ 0.5 s.
2. The magnetometer turns on (only for the duration of the search, to save battery).
3. The azimuth to the Kaaba is calculated by the phone from coordinates and sent to the ring.
4. Feedback like a parking sensor: the closer to the direction, the more frequent the blinking and vibration pulses. Within ±5°, the mark lights steadily + long vibration.
5. Search timeout: 20 s.

Known risks: compass calibration, interference from electronics and metal, hand tilt. The "flat palm" gesture partly solves the tilt problem.

### 3.4 Quiet mode
- Light off, only vibration remains. Turned on by schedule, manually or (later) by mosque geolocation.

---

## 4. Tap recognition and protection against false triggers

### 4.1 Algorithm v0.1 (implemented in `firmware/xiao-proto`)
- Accelerometer ±4 g, about 400 Hz.
- `jerk = |a[n] − a[n−1]|`.
- `motionLevel` = exponential smoothing (α = 0.01) of `min(jerk, TAP_THRESHOLD)`.
- Tap candidate: `jerk > TAP_THRESHOLD` (0.35 g) **and** > 120 ms since the previous tap **and** `motionLevel < MOTION_LIMIT` (0.12 g).
- Confirmation: within an 80 ms window after the candidate, no more than 14 samples with `jerk > 0.5·TAP_THRESHOLD` (a short strike, not a sustained movement).

### 4.2 Protection layers (full list; ✅ = present in v0.1)

| # | Layer | Filters out | v0.1 |
|---|---|---|---|
| 1 | Taps are counted only in zikr mode | everyday bumps and knocks | ✅ |
| 2 | Switching on only by holding the mark with the other hand | accidental activation | ✅ |
| 3 | Mode timeout | forgotten mode | ✅ |
| 4 | Hand motion filter | walking, gestures | ✅ (rough) |
| 5 | Short-strike check | prolonged jolts | ✅ |
| 6 | Rhythm filter (zikr taps come at a steady pace; outliers → low confidence) | single random taps | ⬜ v0.2 |
| 7 | Mark lockout when wet | water during wudu (ablution) | ⬜ final hardware |
| 8 | Per-user calibration (10–20 taps) | weak / strong taps | ⬜ v0.2 |
| 9 | "Strict / sensitive" modes | trade-off between misses / extra counts | ⬜ app |
| 10 | −1 gesture and exact count in the app | remaining errors | ⬜ |

### 4.3 Target metrics (algorithm acceptance criteria)
- **Recall:** ≥ 98% of real taps counted (sitting, hand at rest).
- **Recall while walking:** ≥ 90% (target to be refined from data).
- **False taps in zikr mode:** ≤ 1 per 10 minutes of mixed activity (talking with gestures, phone in hand, walking).
- **False mode activations:** 0 per 8 hours of a normal day (the ring is worn all the time).
- **Feedback latency:** ≤ 150 ms from tap to vibration.

### 4.4 Data collection protocol
File: `data/<date>_<person>_<scenario>.csv`, columns as in the firmware log:
`ms,ax,ay,az,jerk,motion,mode,tap`

Scenarios (each 1–3 minutes; the person states aloud or on video what they are doing):
1. `taps_sitting`: zikr while sitting, steady pace, known number of taps (e.g. 99).
2. `taps_walking`: zikr while walking.
3. `taps_soft` / `taps_hard`: very light and strong taps.
4. `neg_typing`: typing on a keyboard / phone.
5. `neg_cup`: picking up and putting down a mug, opening a door.
6. `neg_talk`: talking with gestures.
7. `neg_wudu`: washing hands (only for Prototype B, the Colmi is IP68).
8. `neg_walk`: walking without zikr.

Each file is labeled (`labels.csv`: file, scenario, true number of taps, hand, finger, notes).

---

## 5. Hardware targets

### 5.1 Prototype A: XIAO on the finger (testing the mark, vibration, light)
| Component | Model |
|---|---|
| Board | Seeed XIAO nRF52840 **Sense** (nRF52840, BLE 5, IMU LSM6DS3TR-C, RGB LED) |
| Mark | TTP223 module → D1 (HIGH on touch) |
| Vibration | 3 V coin motor via NPN S8050/2N2222, base ← D2 via 1 kΩ, 1N4148 diode in parallel with the motor |
| Power | LiPo 3.7 V, 80–150 mAh on BAT+/BAT− |
| Firmware | `firmware/xiao-proto/zikr_ring_proto.ino` (Arduino, "Seeed nRF52 Boards" package, "Seeed Arduino LSM6DS3" library) |

Wiring diagram: see the concept document, section "Prototype v0.1".

### 5.2 Prototype B: Colmi R02 (testing taps at real ring size)
- Off-the-shelf ring for about $20: SoC BlueX RF03, accelerometer STK8321, 17 mAh battery, no vibration motor and no mark (verify on the purchased unit).
- **Stage B1, no reflashing:** factory firmware + streamed accelerometer data over BLE → a program on the computer (`tools/r02-stream`, Python + `bleak`) or in the app recognizes taps; feedback comes from the phone.
  - Protocol: see the `tahnok/colmi_r02_client` project (GitHub). **TODO:** find out what accelerometer stream rate the factory firmware provides. If < 50 Hz, taps may be lost.
- **Stage B2, custom firmware (optional):** atc1441 tools (`ATC_RF03_Ring`, over-the-air flashing from a browser). Risk of bricking it; the ring is cheap. Decided 2026-11-24: we are taking this path. Rings based on Realtek RTL8762E are also sold under the R02 name, and RF03 firmware does not install on them: identify the chip first. According to user reports (not verified by us): factory stream ~1 Hz, modified firmware 35–50 Hz. Order of work: app design, §8.
- **Not allowed:** selling reflashed Colmi rings as our own product. We consider Colmi a potential ODM partner.

### 5.2a Final ring electronics architecture (draft, 2026-11-22)

Diagrams are on the design canvas: "Electronics: block diagram", "Flexible PCB: placement", "Thickness cross-section". This is an architecture for discussions with an engineer and a factory, not a schematic.

**Form (current choice):** a flat band like the Oura Ring 5: width ~6 mm, thickness 2.4 mm (v1 target: 2.4–2.7 mm; see the vibration motor risk below); the mark is a contour groove in the shape of a **horizontal oval** 3.6–3.8 × 1.5 mm (long axis along the ring's circumference), groove width ~0.37 mm, depth ~0.24 mm, light from the bottom of the groove; RGB backlight, color selected in the app. The ring is worn on the **ring finger** (Decision 2026-11-22).

**Finishes.** v1: **matte black** (main), possibly a second one, **silver**. Later, the full line of 6 (rose gold, silver, matte black, gold, brushed silver, glossy black). Requirement for the factory: one case and mark geometry for all colors, with color set only by the coating (e.g. PVD), so that new finishes can be added without new tooling.

| Block | Candidates | Interface to SoC | Size |
|---|---|---|---|
| SoC (BLE 5) | nRF52840 in the prototype; nRF52805 / nRF52832 series (CSP) or the ODM's chip | — | ~2.5 × 2.5 mm |
| Accelerometer | Bosch BMA400 / ST LIS2DW12 (hardware tap) | I²C + INT | 2 × 2 mm |
| Touch sensor | copper pad under the mark + 1-channel capacitive controller | INT | ~1.5 mm |
| Backlight | side-emitting RGB LED + light guide in the groove | PWM ×3 | ~1 × 1 mm |
| Vibration | flat ERM/LRA 4–6 mm + driver/transistor | PWM | — |
| Antenna | chip antenna or trace under the non-metallic mark window | RF | — |
| Power | curved Li-Po 12–20 mAh; inductive receiver, charge controller, battery protection, 1.8 V regulator | — | — |
| v2: compass | ST LIS2MDL / MEMSIC MMC5603 | I²C | ~1.6 mm |

**Placement on the flexible PCB (ring size 9, ~56 × 5 mm, from the palm side over the top):** battery 0–23.5 mm → SoC + antenna + RGB LED + sensor pad under the mark (24.5–31.5, center = top of the ring) → accelerometer (32–35.5) → charging/protection/1.8 V (36–39.5) → vibration motor (40–46) → reserve: 2nd battery segment (46.5–56). Charging coil: turns around the full circumference near the edge.

**Thickness budget:** through the battery: 0.35 (shell) + 0.10 + 1.20 (battery) + 0.05 + 0.10 (PCB) + 0.10 + 0.30 (inner shell) = 2.20 mm + ~0.2 tolerances = 2.4 mm.

**Risk: thickness at the vibration motor.** The budget above is calculated through the battery. The smallest flat motors are themselves about 2 mm thick (confirm with the ODM). Then, through the motor: 0.35 + 0.10 + ~2.0 + 0.05 + 0.10 + 0.10 + 0.30 ≈ 3.0 mm + tolerances ≈ 3.2 mm. Options: the whole ring ~3 mm; thickening only in the motor zone; a thin piezo actuator instead of a motor (requires a high-voltage driver). We decide based on the factories' answers (§11a).

**Risk: battery.** The ring-shaped Grepow 15–18.5 mAh cells we found are 1.6–1.7 mm thick and 6.5 mm wide (2026-11-25), while the budget above assumes a 1.20 mm battery and a ring width of ~6 mm. With a 1.7 mm cell: 2.70 mm + tolerances ≈ 2.9 mm. Ask the factories about a thinner cell.

### 5.3 Final ring (ODM factory)
- Thin titanium case, flat band in Oura Ring 5 proportions (see 5.2a). The founder personally checks the risk of infringing others' shape patents (Oura has form-factor patents) before production. This is separate from the decision not to patent our own design.
- Inside: BLE SoC, accelerometer with hardware tap, vibration motor, capacitive sensor in the mark, micro-LED under the translucent mark insert, battery, wireless or contact charging, IP68.
- v2: magnetometer. Optional: PPG heart rate sensor (sleep, smart alarm for Fajr).
- Case variants: different mark shapes; a version without the LED (later).

---

## 6. Communication protocol (Prototype A)

BLE, Nordic UART Service, device name `VaslProto`. Text lines, line ending `\n`.

**Ring → phone**
| Message | When |
|---|---|
| `MODE:ON/OFF TOTAL:n STAGE:s/S COUNT:c/target TAP:x MOTION:y` | mode change, `s` command |
| `COUNT:c TOTAL:n` | every tap |
| `STAGE_DONE -> s` | end of stage |
| `SEQUENCE_DONE TOTAL:n` | end of sequence |

**Phone → ring**
| Command | Action |
|---|---|
| `z` | toggle zikr mode on/off |
| `r` | reset count |
| `s` | status |
| `t<float>` | tap threshold, g |
| `m<float>` | motion threshold, g |
| `l` | toggle raw log on/off (USB only) |

The final protocol (binary, versioned, with transfer of the prayer schedule and settings) will be described separately, in `docs/PROTOCOL.md`.

---

## 7. App v1

> Detailed design: `docs/superpowers/specs/2026-11-23-vasl-app-design.md` (approved 2026-11-24). The first version is a **standalone** app for testing with people we know; rings connect through a shared layer (virtual ring, Colmi R02, later Prototype A). Two phases.

- **Platforms:** iOS + Android, one codebase. Recommendation: **Flutter** (`flutter_blue_plus` for BLE, `adhan` for prayer times). The decision can be revisited.
- **No account and no cloud** in v1: all data stays on the phone.
- **Languages:** Uzbek, Russian, English (Arabic zikr texts handled separately).
- **Design:** minimalism; references are chosen by the founder.

### Screens (5 tabs)
1. **Home:** today's zikr (number), the day's prayers with the next one and a countdown, Hijri date, ring status (connected, charge, "synced N min ago").
2. **Zikr:** counting by touching the screen or by ring taps, choice of a sequence or your own phrase and target, −1, history and statistics (day / week / month).
3. **Prayer:** today's times, prayer check-offs (on time / late / missed) and streak, calculation method, madhab, ±min adjustments, notifications (off / vibration / short / full adhan) and how far in advance.
4. **Qibla:** phone compass with an arrow to Mecca.
5. **Settings:**
   - Taps: sensitivity (one slider "more sensitive — stricter"), calibration, test, gestures (double tap = −1 or off; mark hold 1.2 / 2 / 3 s; auto-exit). Switching on also from the app; optionally a tap rhythm (§3.1, not included in the v1 design).
   - Vibration: on/off for each tap, patterns for targets and prayer, strength.
   - Light: on/off, brightness, quiet mode (schedule), which events to show.
   - Ring: connection, firmware, charge.
   - Theme (system / light / dark), language, "Send report" on crashes (only when pressed).

Phase 2: widgets, fasting tracking, pause (menstruation), Fajr alarm, tahajjud and Duha.

Backlog (founder's decision 2026-12-07): issues #30–#93, planned from the reference audit in `docs/planning/`: a prayer-based day planner, habit history, a prayer and fasting journal, a reading journal, learning cards, and reviews of items that are non-goals in v1. Details and limits: app design §2.

**Good defaults.** Most users change nothing.

### Data model (minimum)
- `ZikrSession { id, start, end, sequenceId, counts[], total, source(ring|manual) }`
- `Sequence { id, name, stages[{ textAr, textTranslit, target }] }`
- `PrayerSettings { method, madhab, adjustments{fajr,dhuhr,asr,maghrib,isha}, reminders{...} }`
- `RingSettings { holdMs, tapThreshold, motionLimit, idleTimeout, vibration{...}, light{...} }`

The revenue model (one-time purchase or subscription for extra features) is not decided yet. The architecture must allow adding a subscription later without rework.

---

## 8. Repository structure

```
/CLAUDE.md                  — context for Claude Code
/README.md
/docs/SPEC.md               — this document
/docs/PROTOCOL.md           — (later) binary ring↔phone protocol
/firmware/xiao-proto/       — Prototype A firmware (Arduino)
/tools/r02-stream/          — (M2) Python: accelerometer stream from Colmi R02, CSV recording, taps
/tools/analysis/            — (M3) Python: recording analysis, threshold tuning, metrics
/data/                      — CSV recordings + labels.csv (no personal data)
/app/                       — (M4) Flutter app
```

---

## 9. Milestones

| Milestone | What | Done when |
|---|---|---|
| M0 | Repository, specification, ordering components and the Colmi R02 | Everything ordered, repository is private |
| M1 | Prototype A assembled, firmware v0.1 uploaded | Mode turns on with the mark, taps are counted, vibration works |
| M2 | `tools/r02-stream`: data from Colmi R02 to the computer | CSV with real taps on the ring finger |
| M3 | Data collection (section 4.4) from 5+ people, analysis, algorithm v0.2 (rhythm, calibration) | Section 4.3 metrics met on the collected data |
| M4 | App v1 (4 screens) with Prototype A | Full flow: switch on → zikr → history |
| M5 | Test with 10–20 people, demo video | Report: usability, errors, feedback |
| M6 | Requests to 3–5 ODM factories (questions in §11a), NNN agreement with the chosen one | Partner chosen, cost estimate |

---

## 9b. "Ring-first" architecture and power budget

**Principle:** the ring is fully standalone. The phone and the home station are needed only to occasionally pull history and update the schedule. The user does not notice a dropped connection.

- The ring counts, stores history (at least 30 days) and reminds about prayer on its own from a schedule loaded 7–30 days ahead.
- Sync happens in short sessions, without a persistent connection. Each record has a serial number; the phone acknowledges receipt (ack); after a drop we resume from the last acknowledged number. No losses and no duplicates.
- Android: Companion Device Manager for background operation. iOS: CoreBluetooth state restoration.
- In the app we show "synced N min ago", not "disconnected".
- Test matrix: the 15–20 most popular phones in Uzbekistan (Samsung, Xiaomi/Redmi, Honor, Tecno, iPhone).
- Metal case: a radio-transparent window for the antenna is needed. Candidate: the mark insert.
- NFC: **not doing it** (Decision 2026-11-22).

**Power budget (estimate, to be refined on hardware):**

| Consumer | mAh per day |
|---|---|
| SoC asleep + accelerometer with wake-on-tap | ~0.5 |
| BLE, infrequent syncs | ~0.1–0.3 |
| Vibration on every tap (1000 × 40 ms) | ~0.8 ← main consumer |
| Total | ~1.5–2 |

Target: **10–14 days** with a ~20 mAh battery. No screen and no continuous heart rate sensor: this is a deliberate decision for the sake of battery life. Vibration is short and can be turned off; consider an LRA motor.

## 9c. Home station (instead of a charging case)

There is **no** case. Instead, a minimalist home station for the bedside table.

- **Ring charging**: preferably inductive (no exposed contacts → better for IP68 and wudu); alternative: magnetic contacts. We decide with the factory.
- **Alarm for Fajr and prayers**: if the ring is on the finger, the ring wakes you; if the ring is on the station, the station wakes you. The ring knows it is charging, so there is no double alarm.
  - Station signals to choose from: soft light that brightens like dawn; quiet adhan or a sound; vibration. All can be turned off.
- **Sync bridge**: the ring hands its history to the station while charging; the station runs on mains power, has a better antenna, and syncs with the phone.
- **Schedule**: the station stores it itself (receives it from the phone or the ring); no internet needed.
- **Minimalism**: no screen; one light strip or ring of light; one button (turn off the alarm).
- Later (option): the light shows the time until the next prayer without digits.
- **Travel (Hajj, Umrah)**: a small travel cable or a compact station; decide later. With 10–14 days of battery life, a short trip is possible without charging.

## 9a. Reliability and service requirements (from market research)

Buyers' main pain points are not thickness but reliability and service (see `docs/market-research.md`). Therefore:

| # | Requirement | Criterion |
|---|---|---|
| R1 | The count never resets on its own | Count stored in non-volatile memory; 0 resets over a 30-day test |
| R2 | Water resistance in practice | IP68 + test: 20 wudu cycles per day × 7 days without failures |
| R3 | Standalone operation | The ring counts and reminds about prayer without the phone (schedule 7 days ahead) |
| R4 | Bluetooth | Sync with retries, no data loss; reconnection < 5 s |
| R5 | Battery | ≥ 7 days without a case under typical use; an honest figure on the packaging |
| R6 | Pairing | 2 steps; a working QR code; video instructions in Uzbek |
| R7 | Languages | Uzbek (Latin and Cyrillic), Russian, English from the first version |
| R8 | Service | Replacement of defective units within 1–2 days (Tashkent), support in Telegram |
| R9 | Size | Online size finder and sizing rings; free size exchange |

## 10. Competitors (brief)
- **iQibla Zikr Ring:** button + OLED screen, bulky; complaints about connectivity, vibration settings, prayer times.
- **Weslamic (China, Guangzhou Tangfish):** the closest competitor. Peace 1: thin ring, LED digits, **counting by touching the logo**, vibration, IP68. New WESLAMIC Life: 3 g, health, 400 mAh case. Weak points: Bluetooth, defects, support does not respond. Details: `docs/market-research.md`.
- **iTasbeeh, Huda Ring, Smart Misbah, BSTWSH, Orison:** typical rings with reminders and a counter.
- **Elah Ring S1, Glorify Ring** (for Christians): backlit symbol, vibration, heart rate.
- **What sets us apart:** zikr by one-handed taps without a button, two-step activation, qibla on the ring itself, thin case without a screen, a flexible minimal app.

## 11. Open questions
- **Main unverified hypothesis:** whether an accelerometer inside a ring case can detect a tap on the palm side while meeting the §4.3 metrics. Test: Colmi R02 (M2) and/or an ODM ring sample with raw accelerometer data (§11a).
- Thickness in the vibration motor zone (see the risk in 5.2a).
- The −1 gesture: which one exactly?
- Default for switching on: holding or double-touching the mark?
- Country of business registration (the founder is in Uzbekistan).
- Price and revenue model. The price may turn out lower than it seemed: check unit cost with factories (§11a) and willingness to pay (survey, `docs/market-research.md` §6). Market reference: bestsellers on Uzum cost 159–330 thousand sum.
- **Fiqh (the founder will clarify with an alim):** whether men following the Hanafi madhab may wear a titanium (not silver) smart ring; whether "gold" and "rose gold" finishes are permissible for men if the coating is real gold. The case material depends on the answer.
- VASL trademark in Uzbekistan: search on baza.ima.uz and filing (classes 9, 14, 42). Without a patent, the brand is the main protection, so this is a priority.
- Accelerometer stream rate in the Colmi R02 factory firmware.
- Finger: **ring finger** (Decision 2026-11-22). According to most opinions, the hadith reported by Muslim prohibiting rings on the index and middle fingers does not apply to it; the thumb of the same hand can barely reach the mark on top, which protects against accidental activation. Test on the prototype: is it comfortable for the thumb to tap the palm side of a ring worn on the ring finger.

## 11a. Questions for ODM factories
1. Do you have a ready-made ring with a vibration motor? What is the case thickness at the motor?
2. The thinnest vibration motor, LRA or piezo actuator that you put in rings: dimensions, current, vibration strength.
3. Can you provide a sample ring with firmware that streams raw accelerometer data over BLE (preferably 200–400 Hz, at least 100 Hz)? Is there hardware tap detection (BMA400, LIS2DW12, etc.)?
4. Have you made a capacitive touch sensor under a mark in a metal case, and backlighting from the bottom of a groove?
5. Finishes: matte black and silver on the same case. Which coatings, how resistant are they to water and soap (wudu 5 times a day), minimum batch per color?
6. Unit price at 500 / 1,000 / 5,000 pcs, tooling cost (molds), lead times.
7. IP68: how do you test it, will it withstand 20 hand-washing cycles a day?
8. Inductive charging through such a case: have you done it?

**Firmware** (the ring is flashed at the factory during assembly; after that, updates come over Bluetooth from our app):

9. Who writes the firmware: you, on your platform, or us? Do you provide an SDK for the chip or source code?
10. Can you implement our tap algorithm (§3–§4) so that both sensitivity (thresholds, calibration) and gesture assignments (what a tap, a double tap and a mark hold do) can be configured from the app over Bluetooth? For us this is the core feature. How much does such customization cost?
11. Is there over-the-air firmware update (OTA) from our app? Do you provide Bluetooth protocol documentation for our app?
12. Who owns the firmware and the source code? Will we be able to move to another factory and keep the firmware?
