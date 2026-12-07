# Vasl: mobile app v1 — design

Date: 2026-11-23 · Status: approved 2026-11-24 together with reflashing the Colmi R02 (§8) · Related: `docs/SPEC.md` (§3, §4, §6, §7, §9b), `docs/brand.md`

## 1. Why

We do not have our own ring yet. The first version of the app is a **standalone** app for zikr and prayer. The founder's acquaintances install it and use it while we wait for the ring. Goals:

1. Get feedback from real people on the app: ease of use, look, reliability of reminders.
2. Test the product's main feature — **configurable taps** — on a real Colmi R02 ring, without waiting for our own.
3. Build the ring connection so that prototype A and the final ring connect without reworking the screens.

**Success:** the founder's acquaintances use the app every day for at least 2 weeks; on the Colmi R02, taps are counted, and sensitivity and gestures are configured and checked in the app; prototype A connects as one more ring type.

## 2. Goals, non-goals, anti-goals

**Goals (phase 1):** zikr with tap settings, prayer times and notifications with adhan, qibla compass, prayer logging, Hijri date, connection to the virtual ring and the Colmi R02, light and dark themes, 4 languages.

**Non-goals (not done in v1):** publishing to the App Store and Google Play; account and cloud; ads and paid features; blocking apps until prayer; Apple Watch; prayer times at mosques; paid themes and icons; the final binary ring protocol (will come when it is known who writes the firmware; SPEC §11a).

**Backlog (founder's decision 2026-12-07):** the issues #30–#93 that sisharpchi planned from the reference audit (`docs/planning/reference-app-backlog.md`, `docs/planning/issue-ownership.md`) stay. They extend this design with a prayer-based day planner, habit history and life-area statistics, a prayer and fasting journal, a reading journal and learning cards. Each is built through its own OpenSpec change, approved by the founder. The non-goals above stay the default: an issue that touches one of them (accounts #41, supporter features #42, mosque timetables #44, app blocking #45, invitations #59, Apple Watch #66) starts as a review, and only its approved OpenSpec change lifts the non-goal for that feature. Worship stays free.

**Anti-goals (failure, even if it "works"):**
- the zikr count is lost or resets by itself (SPEC 9a, R1);
- a prayer reminder did not arrive;
- the user's location leaves the phone;
- anything related to worship requires payment;
- the interface is cluttered: a screen looks like Muslim Pro, not like Pillars.

## 3. Constraints

- **Flutter**, one codebase for iOS and Android. In Uzbekistan most phones run Android: we test Android first, iOS does not fall behind.
- Test phones of the founder's acquaintances: Samsung, Xiaomi/Redmi, Honor, Tecno, iPhone (SPEC 9b). Xiaomi and Tecno aggressively put background apps to sleep. The phone of the founder (the only one who wears the Colmi) is Android.
- **Colmi R02**: we reflash it (founder's decision 2026-11-24; SPEC §5.2, stage B2). Per SPEC it has an accelerometer, no mark (touch sensor) and no vibration motor — **verify on the purchased unit**. Rings with different chips are sold under the R02 name (BlueX RF03, Realtek RTL8762E); firmware for one does not install on the other. According to user reports in the atc1441 repository (not verified by us): the stock accelerometer stream is ~1 Hz (measured on RT02R_V3.1 and RY02_V3.0), 35–50 Hz on modified firmware, up to 75 Hz with connection drops.
- Prototype A is not built yet; its protocol is text-based, Nordic UART (SPEC §6).
- All data stays on the phone only. Prayer times and qibla are calculated on the phone.
- The founder is not a programmer: he installs builds himself; instructions must be step-by-step.
- Languages: Uzbek (Latin and Cyrillic), Russian, English. Zikr texts: Arabic + transliteration + meaning.
- Worship is free (CLAUDE.md, SPEC §1).

## 4. Approaches: where taps are detected

1. **Chosen. The app can do both.** With "raw" rings (virtual, Colmi R02) the app itself detects taps in the accelerometer data: the firmware v0.1 algorithm (SPEC §4.1) is ported into the app. With "our own" rings (prototype A, final) the app receives the ready count and sends settings to the ring. There is one tap settings model.
   *Pro:* the main feature can be built and tested on a $20 Colmi right now. *Cons:* the algorithm lives in two places (app and firmware); with the Colmi the phone must stay connected for the whole zikr; the Colmi data rate is not verified.
2. **Only the ring counts taps.** The app is simpler. Rejected: there is nothing to test tap settings on until prototype A.
3. **No ring first, connection later.** Rejected: the main feature is postponed, rework later.

Founder's choice: option 1.

## 5. Phases

**Phase 1 — for the founder's acquaintances:**
- zikr: counting by touching the screen and by ring taps, sequences, custom phrase and target, −1, history;
- tap settings: sensitivity, calibration, tap check, gestures;
- prayer times, calculation method, madhab, adjustments;
- notifications per prayer: off / vibration / short adhan / full adhan;
- qibla compass;
- prayer logging: on time / late / missed, day streak, week;
- Hijri date;
- ring connection: virtual ring, Colmi R02, groundwork for prototype A;
- light and dark themes, 4 languages.

**Phase 2 — next:**
- widgets on the phone home screen and lock screen;
- tracking missed fasts and making them up;
- a "pause" button (menstruation): prayers are not counted as missed, the streak is not broken;
- Fajr alarm;
- Tahajjud and Duha times;
- connecting prototype A (if it is built by then; the connection is laid down in phase 1).

## 6. Look (agreed via mockups)

- **Base: a dark "like the ring" style** (matte black) with the lightness of Pillars: no filled cards, thin divider lines, lots of whitespace, large thin numerals, everything else in small muted text.
- Prayer names and Arabic text use a serif font.
- **One accent color**: the glow color of the ring's mark (turquoise by default). No other bright spots. The ring is shown in the interface as a small outlined oval, like the mark on the body.
- **Light theme**: the same layout, a warm light background, a darker accent for readability.
- By default the theme follows the phone's theme; in settings you can choose: system / light / dark.
- We do not copy the look of Pillars, Sajda and Nothing X one-to-one; we take the principles.

## 7. Screens (phase 1)

Navigation uses 5 tabs: **Home · Zikr · Prayer · Qibla · Settings.**

**Home.** At the top: "vasl" and the ring line (oval, battery, "synced N min ago"; without a ring: "ring not connected"). Large: zikr today. Below: the Hijri date and the list of the day's prayers — the next one is highlighted large with a countdown, past ones are muted.

**Zikr.**
- Choice: "After prayer" (SubhanAllah 33 / Alhamdulillah 33 / Allahu Akbar 34), several ready-made zikrs, "Custom": own phrase and own target.
- Count screen: Arabic text, transliteration, large number, "of N", stage bars, "total", −1. At the top it shows where the count comes from: "screen" or "ring". −1 sits at the top right, away from the thumb that counts at the bottom; only "total" stays at the bottom (decided 2026-11-30). The count screen hides the tab bar, which would sit under the counting thumb; a back arrow at the top left leads to the zikr list (decided 2026-12-01).
- Without a ring: a touch anywhere on the screen = +1. The phone vibrates briefly on each count, longer at the end of a stage, with a special pattern at the end of a sequence (as in SPEC §3.1).
- With a ring: zikr mode is turned on by a ring gesture (holding the mark) or by a button in the app (the Colmi has no mark, so only the button).
- History: day / week / month.

**Prayer.**
- Times of the five prayers and sunrise for today, Hijri date.
- Logging for each past prayer: on time / late / missed. Day streak and week.
- Settings: calculation method, madhab for Asr, ±min adjustment for each prayer, notification for each prayer (off / vibration / short adhan / full adhan) and how many minutes before.

**Qibla.** A compass with an arrow to Mecca, the angle in degrees, a hint to calibrate the compass (figure-eight motion). Within ±5°: a short phone vibration.

**Settings.**
- Ring: connection (search, choose type), battery, disconnect. Inside: **Taps** (per the agreed mockup):
  - sensitivity: one slider "more sensitive — stricter" (instead of separate "strict / sensitive" modes from SPEC §7);
  - calibration: the person makes 10 taps, the setting adjusts to the strength of their taps;
  - tap check: the person makes several taps and sees how many were counted ("3 of 4");
  - gestures: tap = +1 (always); double tap = −1 or off; holding the mark = zikr on/off, 1.2 / 2 / 3 s; auto-exit after N seconds without taps (default 25). Options only from this list.
- Theme: system / light / dark.
- Language.
- **Developer mode** (hidden; opened, for example, by pressing the version 7 times):
  - virtual ring: buttons "tap", "double tap", "hold mark", "battery"; playback of a recorded CSV from `data/` as a raw stream;
  - recording Colmi R02 raw data to CSV in the SPEC §4.4 format (`ms,ax,ay,az,jerk,motion,mode,tap`) and sending the file (for example, to Telegram), to collect data for tuning thresholds without a computer;
  - current internal values of the algorithm (threshold, motion level).

## 8. Ring connection

**Two kinds of rings:**
- **Raw ring** (virtual, Colmi R02): sends an accelerometer stream. The app detects taps by porting the SPEC §4.1 algorithm (jerk, motion level, threshold, 120 ms refractory period, 80 ms impact-shortness check). Tap settings are applied on the phone.
- **Own ring** (prototype A, later the final one): counts by itself and sends events (`COUNT`, `STAGE_DONE`, `SEQUENCE_DONE`, `MODE`). Settings are sent to the ring (for prototype A: commands `t`, `m`, SPEC §6).

**Common to all rings:** connecting and disconnecting, state (connected, battery, last sync time), count events, applying tap settings. Screens work only with this common layer and do not know which ring is connected.

**Who tracks stages.** In phase 1 the app tracks the sequence, stages and targets — for all rings. From the ring we take only "+1" (and "−1" if the ring supports it). Each ring reports what it supports (battery, holding the mark, double tap, tap strength for calibration); settings the ring does not support are shown as "not available for this ring". Standalone counting in the ring itself (SPEC 9b) is for the final ring, later.

**Prototype A firmware** is not part of this plan. The needed changes are separate work: custom stages and targets instead of the hard-coded 33/33/34, commands for all tap settings, double tap, battery and tap strength over Bluetooth, and a fix: currently, re-entering the mode (including after auto-exit) resets the count to zero, which contradicts SPEC 9a R1. If the Colmi sample rate is not enough and the founder chooses prototype A (see below, step 5), prototype A moves to phase 1, and the work on its firmware becomes urgent.

**Tap settings (one model):** sensitivity (slider position), calibration result, double-tap action, mark hold time, auto-exit. Together the slider and calibration set the tap threshold and the motion threshold.

**Colmi R02: reflashing order.** The founder does each step following instructions; separate consent before downloading and flashing.
1. Before flashing, read the hardware and firmware versions over Bluetooth (Device Information service 0x180A) and identify the chip. If the chip is not RF03 or the version is one with failures (for example, RY02_V3.0), stop and decide again.
2. Measure the stock accelerometer sample rate, record data.
3. Save a matching stock image for rollback. The atc1441 README has no rollback instructions; the author advises (in the RT02R discussion) flashing only an opened ring. The ring may be damaged beyond recovery.
4. Flash a ready-made modified firmware with a fast stream and measure the sample rate and drops.
5. Decide from the recordings whether the sample rate is enough for taps. If not: firmware that counts taps inside the ring (a separate plan: an SDK exists, we did not find the atc1441 firmware sources in the repository), or prototype A.

The SPEC §4.1 thresholds are designed for 400 Hz. At 35–50 Hz an 80 ms window is 3–4 samples, so 0.35 g and the other values cannot be carried over: we tune the algorithm for the Colmi from recorded data, and 98% recall (SPEC §4.3) may be unachievable.

**Who wears a ring in phase 1:** only the founder (Colmi R02). The founder's acquaintances test the app without a ring. So we build and test background ring operation on the founder's phone; on the other phones the main thing is reliable prayer reminders.

**Counting with the screen off.** Zikr with a ring must keep going while the phone is in a pocket: on Android, a persistent notification "Zikr: 21" (foreground service); on iOS, Bluetooth background mode.

**Count reliability:** every counted tap is saved on the phone immediately; closing the app, a reboot or a connection drop does not lose the count. A connection drop with the ring is shown calmly ("reconnecting…"), and counting continues after reconnecting.

## 9. Prayer times, notifications, qibla, Hijri date

- **Calculation**: on the phone (the `adhan` library). Default: Hanafi Asr; tune the calculation parameters so that the times match the official schedule of the Muslim Board of Uzbekistan (check against Tashkent and 2–3 other cities, difference ≤ 1–2 min). The method can be changed. If tuning the parameters cannot match the official schedule (muslim.uz) throughout the whole year, we embed the official tables for the regions of Uzbekistan and keep the calculation for other countries.
- **Location:** via GPS with "while using the app" permission, or manual city selection (works offline). Checked every time the app is opened: if the city has changed, the app offers to update the times. We do not request background location access. Coordinates are not sent anywhere.
- **Notifications:** local, scheduled several days ahead and rescheduled every time the app is opened. On Android: exact alarms; on first launch, a clear hint on how to allow autostart and disable battery saving on Xiaomi, Tecno, etc. The short adhan is the notification sound (up to 30 s on iOS). Full adhan with the sound muted: on Android we do it; on iPhone, check what is possible and tell the founder honestly.
- **Qibla:** azimuth to the Kaaba from coordinates + the phone compass; calibration hint.
- **Hijri date:** computed on the phone; manual adjustment ±1 day (the local announcement may differ).

## 10. Data (on the phone)

Minimal model as in SPEC §7, plus:
- `PrayerLog { date, prayer, status: onTime | late | missed }`;
- `TapSettings { sensitivity, calibration, doubleTapAction, holdMs, idleTimeoutS }`;
- `AppSettings { theme, language, accentColor, location, hijriAdjust }`.

`ZikrSession.source` = `ring | manual`, as in SPEC. The architecture must allow adding a subscription for additional (not worship-related) features later without rework (SPEC §7).

## 11. Distribution to the founder's acquaintances and feedback

- **Android first:** the app file (APK); the founder sends it via Telegram.
- **iPhone later:** requires TestFlight and an Apple developer account ($99 per year); no decision on the account yet. Until then, work needed only for iPhone (background Bluetooth, full adhan, notification sounds up to 30 s) comes after Android. The code is shared, and the iOS build must compile.
- **Failure report** (proposed, confirmed together with this document): the app keeps a log on the phone — whether a reminder was scheduled and whether it arrived, app crashes, ring connection drops. In settings, a "Send report" button: the person presses it themselves, and the file goes out through the system "Share" menu (for example, to the founder via Telegram). The report contains no location or personal data. Nothing is sent without pressing the button.

## 12. Who decided what

**Decided by the founder:** a standalone app for testing with the founder's acquaintances; option 1 for the ring connection; the Colmi R02 comes first; Weslamic is not needed; taps are the main feature, both sensitivity and gestures are configurable; style: dark "like the ring" with the lightness of Pillars, plus a light theme; almost all Pillars features, including the qibla compass; two phases; in phase 1 only the founder wears the Colmi R02, his phone is Android; we reflash the Colmi R02.

**Decided by the founder later:** 2026-12-07: sisharpchi manages the project; the backlog #30–#93 stays (§2); for prayer location, the choices of `add-prayer-location` (a GeoNames city catalog on the phone, foreground-only `geolocator`, the nearest listed city offered only with confirmation).

**Decided by me (can be changed):** Android is tested first; distribution method; manual theme choice in settings; one slider instead of "strict / sensitive" modes; the "Tap check" screen; 5 tabs; developer mode with a virtual ring and CSV recording; counting with the screen off; prayer streak = consecutive days when all five are logged "on time" or "late", a missed prayer breaks it; notifications "off / vibration / short / full adhan"; Hijri adjustment ±1 day; turquoise accent by default; the app tracks zikr stages, the ring only gives "+1"; prototype A firmware is separate work; location is checked when the app is opened, without background access; if the calculation does not match the official schedule, we embed the tables.

**Technical decisions (mine):** Flutter; `flutter_blue_plus` for Bluetooth; `adhan` for prayer times; local notifications; a local database on the phone.

## 13. Left to the implementer

Project structure in `app/`, state management, choice of libraries for the database, notifications and compass, the exact calibration formula and the mapping from the slider to thresholds (based on data from `data/`, SPEC §4.3), animations, specific interface texts (per the agreed mockups and the rules in `docs/brand.md`).

## 14. Religious texts and recordings

(proposed, confirmed together with this document)
- **Zikr texts** (Arabic, transliteration, meaning in Uzbek, Russian, English): the implementer prepares drafts from reliable sources; the founder or a knowledgeable person reviews them **before** distribution to the founder's acquaintances. Unreviewed texts do not go to the acquaintances.
- **Adhan recordings:** the founder finds them: short (up to 30 s), full, and one for Fajr. The style (local Uzbek or as in Mecca) is the founder's choice. Until the recordings arrive, development builds use the regular notification sound.

## 15. Open questions

- Which chip and version the purchased Colmi R02 has, whether the modified firmware installs on it, what sample rate it gives (check first).
- Apple developer account for TestFlight: the founder has not answered yet.
- Prayer times at mosques (currently in non-goals §2): the founder is interested (2026-11-24). The earlier rationale "there is no data for Uzbekistan" was not verified. Search on 2026-11-24: no open source of congregation (jamaat) times per mosque was found; a project with a map of 166+ Tashkent mosques shows up in search, but its repository is unavailable (404); Mawaqit coverage in Uzbekistan is not confirmed. An offline candidate: "My mosque" — the person enters the name and the congregation (jamaat) time themselves (a clock time or "+N minutes after adhan"). How the founder gets the times himself: Kashkadarya — the nasafziyo Telegram channel; Tashkent and Samarkand — Telegram channels of individual mosques (no single source; we have not verified the channels' content). A shared mosque directory requires a server and data verification — a separate project. No decision.
- The brand of the founder's phone (for configuring background operation on Xiaomi / Tecno / Samsung).
- After this document is approved, update SPEC §7: 5 tabs, qibla in the app, prayer logging, phases, failure report.
