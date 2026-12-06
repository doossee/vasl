# Issue ownership and dependencies

Verified against GitHub on 2026-12-06. Each open issue has one assignee, a side label, a milestone, a dependency list and acceptance criteria. Frontend owns screens and localization. Backend owns local business rules, persistence, system services and BLE. Firmware and hardware own work on the ring. A contract dependency allows the consumer to start when the provider interface and fake are available. The founder owns product decisions and approval of new OpenSpec changes.

See the [feature inventory and Android observations](reference-app-backlog.md), [architecture](../architecture.md) and [contributor workflow](../../CONTRIBUTING.md). Discovery issues produce evidence or a decision. Implementation issues follow their approved OpenSpec task groups. The existing foundation change applies to the historical issues below.

## Daily prayer times

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#30 Choose a city or use location](https://github.com/doossee/vasl/issues/30) | frontend | NodirbekXaydarov | contract of [#73](https://github.com/doossee/vasl/issues/73) | Build the city picker, permission-denied path and travel confirmation. |
| [#31 Calculate and verify prayer times](https://github.com/doossee/vasl/issues/31) | backend | sisharpchi | [#73](https://github.com/doossee/vasl/issues/73) | Own timetable calculation, Hijri rollover/correction, additional times and adjustment APIs. Publish the timetable provider and fake first. |
| [#32 Show today and the next prayer](https://github.com/doossee/vasl/issues/32) | frontend | NodirbekXaydarov | contract of [#31](https://github.com/doossee/vasl/issues/31) | Render the timetable, selected date, Hijri date and next-prayer countdown. |
| [#33 Show additional worship times](https://github.com/doossee/vasl/issues/33) | frontend | NodirbekXaydarov | contract of [#31](https://github.com/doossee/vasl/issues/31) | Present secondary worship times using reviewed times supplied by the timetable contract. |
| [#34 Expose advanced calculation settings](https://github.com/doossee/vasl/issues/34) | frontend | NodirbekXaydarov | contract of [#31](https://github.com/doossee/vasl/issues/31) | Edit method, Asr rule, angles and offsets; render the active values and cancellation state. |
| [#73 Provide offline city selection and location services](https://github.com/doossee/vasl/issues/73) | backend | sisharpchi | None | Expose city lookup, permission status and travel suggestions through a provider and fake. Cancelling travel retains the previous city after restart; coordinates stay on the phone. |

## Habit history and balance

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#35 Show habit calendar](https://github.com/doossee/vasl/issues/35) | frontend | NodirbekXaydarov | contract of [#91](https://github.com/doossee/vasl/issues/91) | Render the habit grid, legend and accessible daily states. |
| [#36 Summarize habit consistency](https://github.com/doossee/vasl/issues/36) | frontend | NodirbekXaydarov | contract of [#91](https://github.com/doossee/vasl/issues/91) | Present streak, completion and active counts, including the empty state. |
| [#37 Analyze five life areas](https://github.com/doossee/vasl/issues/37) | frontend | NodirbekXaydarov | contract of [#91](https://github.com/doossee/vasl/issues/91) | Present five life areas with readable numeric alternatives to the chart. |
| [#38 Compare activity across periods](https://github.com/doossee/vasl/issues/38) | frontend | NodirbekXaydarov | contract of [#91](https://github.com/doossee/vasl/issues/91) | Build the period selector, chart and previous-period comparison. |
| [#39 Explain empty habits and analysis](https://github.com/doossee/vasl/issues/39) | frontend | NodirbekXaydarov | contract of [#91](https://github.com/doossee/vasl/issues/91) | Present examples and an accessible route from empty analytics to adding an activity. |
| [#91 Aggregate habit history and life-area statistics](https://github.com/doossee/vasl/issues/91) | backend | sisharpchi | [#75](https://github.com/doossee/vasl/issues/75), [#76](https://github.com/doossee/vasl/issues/76) | Expose schedule states, streaks, duration and comparable date ranges. Test empty denominators, unscheduled days, a corrected activity, and a period with no previous data. |

## Learning and personal preferences

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#40 Review learning cards](https://github.com/doossee/vasl/issues/40) | frontend | NodirbekXaydarov | [#70](https://github.com/doossee/vasl/issues/70) | Inventory card routes and reviewed content requirements; submit findings for a founder decision. |
| [#41 Assess account entry points](https://github.com/doossee/vasl/issues/41) | backend | sisharpchi | [#70](https://github.com/doossee/vasl/issues/70) | Document account and offline boundaries, platform differences and guest behavior for a product decision. |
| [#42 Assess supporter features](https://github.com/doossee/vasl/issues/42) | frontend | NodirbekXaydarov | [#70](https://github.com/doossee/vasl/issues/70) | Inventory purchase, restore and personalization flows; document product decisions and keep worship features free. |
| [#43 Review privacy, account and feedback entry points](https://github.com/doossee/vasl/issues/43) | frontend | NodirbekXaydarov | [#70](https://github.com/doossee/vasl/issues/70) | Map privacy, feedback and account journeys; record decisions before any external integration. |

## Mosques and prayer focus

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#44 Follow a mosque timetable](https://github.com/doossee/vasl/issues/44) | backend | sisharpchi | [#31](https://github.com/doossee/vasl/issues/31) | Assess timetable sources, provenance, offline fallback and regional coverage. Document a founder decision before implementing a feed. |
| [#45 Configure prayer-linked app blocking](https://github.com/doossee/vasl/issues/45) | backend | sisharpchi | [#70](https://github.com/doossee/vasl/issues/70) | Test platform capability and obtain a decision on app blocking; record permission and bypass behavior. |

## Prayer and fasting journal

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#46 Log prayer status](https://github.com/doossee/vasl/issues/46) | frontend | NodirbekXaydarov | contract of [#74](https://github.com/doossee/vasl/issues/74) | Build the prayer status and past-entry correction UI against the journal contract. |
| [#47 View weekly consistency](https://github.com/doossee/vasl/issues/47) | frontend | NodirbekXaydarov | contract of [#74](https://github.com/doossee/vasl/issues/74) | Render weekly consistency, including future and unrecorded days. |
| [#48 Pause prayer tracking](https://github.com/doossee/vasl/issues/48) | frontend | NodirbekXaydarov | contract of [#74](https://github.com/doossee/vasl/issues/74) | Show the pause, resume and exemption-date flows from the journal provider. |
| [#49 Record and make up missed fasts](https://github.com/doossee/vasl/issues/49) | frontend | NodirbekXaydarov | contract of [#74](https://github.com/doossee/vasl/issues/74) | Build missed-fast entry, make-up, undo and balance views. |
| [#50 Show per-prayer trends and review badges](https://github.com/doossee/vasl/issues/50) | frontend | NodirbekXaydarov | contract of [#74](https://github.com/doossee/vasl/issues/74) | Present per-prayer trends and the fasting balance. Document badge options for the founder. |
| [#74 Persist prayer records, exemptions and fasting balances](https://github.com/doossee/vasl/issues/74) | backend | sisharpchi | None | Provide daily records and correction APIs. Verify reopening, changing yesterday’s status, exemption boundaries and undoing a fast made up exactly once. Obtain the founder’s streak and privacy decisions before finalizing the rules. |

## Prayer reminders

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#51 Configure each prayer independently](https://github.com/doossee/vasl/issues/51) | frontend | NodirbekXaydarov | contract of [#52](https://github.com/doossee/vasl/issues/52) | Build the per-prayer controls, with permission recovery and pending/disabled states. |
| [#52 Keep local reminders accurate](https://github.com/doossee/vasl/issues/52) | backend | sisharpchi | [#31](https://github.com/doossee/vasl/issues/31) | Own the per-prayer preferences, scheduling and cancellation service. Publish its contract and fake before platform integration. |
| [#53 Verify full adhan on each OS](https://github.com/doossee/vasl/issues/53) | backend | sisharpchi | [#52](https://github.com/doossee/vasl/issues/52) | Verify full-adhan delivery and interruption on physical devices and document OS limitations. |
| [#54 Set a Fajr smart alarm](https://github.com/doossee/vasl/issues/54) | frontend | NodirbekXaydarov | contract of [#80](https://github.com/doossee/vasl/issues/80) | Build the alarm preview, enable/disable and permission states. |
| [#55 Preview per-prayer reminder timing](https://github.com/doossee/vasl/issues/55) | frontend | NodirbekXaydarov | contract of [#52](https://github.com/doossee/vasl/issues/52) | Present the selected timing and sound and save through the reminder provider. |
| [#80 Schedule and cancel the Fajr alarm](https://github.com/doossee/vasl/issues/80) | backend | sisharpchi | [#31](https://github.com/doossee/vasl/issues/31), [#52](https://github.com/doossee/vasl/issues/52) | Compute the next approved alarm from Fajr and sunrise. Reschedule once after day or city changes; disabling removes the pending alarm. Report platform permission failures. |

## Prayer-based day planner

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#56 Build the Maghrib-to-Maghrib timeline](https://github.com/doossee/vasl/issues/56) | frontend | NodirbekXaydarov | contract of [#75](https://github.com/doossee/vasl/issues/75) | Render the sunset-to-sunset timeline and its current interval. |
| [#57 Manage one-off activities](https://github.com/doossee/vasl/issues/57) | frontend | NodirbekXaydarov | contract of [#75](https://github.com/doossee/vasl/issues/75) | Build add, detail, edit, completion and removal flows with repository fakes. |
| [#58 Schedule recurring habits](https://github.com/doossee/vasl/issues/58) | frontend | NodirbekXaydarov | contract of [#76](https://github.com/doossee/vasl/issues/76) | Build daily and weekly recurrence controls and explain edit scope. |
| [#59 Review invitations and sharing](https://github.com/doossee/vasl/issues/59) | frontend | NodirbekXaydarov | [#70](https://github.com/doossee/vasl/issues/70) | Document invitation and recipient journeys for a founder decision on consent and networking. |
| [#60 Add activities directly from a prayer interval](https://github.com/doossee/vasl/issues/60) | frontend | NodirbekXaydarov | contract of [#75](https://github.com/doossee/vasl/issues/75) | Build prayer-relative quick entry and preserve its draft in the detailed editor. |
| [#61 Preview monthly and custom repeat schedules](https://github.com/doossee/vasl/issues/61) | frontend | NodirbekXaydarov | contract of [#76](https://github.com/doossee/vasl/issues/76) | Render monthly/custom controls and the occurrence preview supplied by the scheduling contract. |
| [#62 Browse planner dates](https://github.com/doossee/vasl/issues/62) | frontend | NodirbekXaydarov | contract of [#75](https://github.com/doossee/vasl/issues/75) | Implement month navigation, day selection and return to Today. |
| [#75 Store planner activities and resolve prayer intervals](https://github.com/doossee/vasl/issues/75) | backend | sisharpchi | [#31](https://github.com/doossee/vasl/issues/31) | Expose local CRUD, completion and date queries. Cover the sunset boundary, fixed clock versus prayer-relative scheduling during travel, cancellation and reopening. |
| [#76 Expand recurring activities and preview occurrences](https://github.com/doossee/vasl/issues/76) | backend | sisharpchi | [#75](https://github.com/doossee/vasl/issues/75) | Expose daily, weekday, weekly, monthly and custom repeats. Verify edits preserve prior occurrences; specify the short-month rule before implementation. |

## Prototype A

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#13 Prototype A: report your parts](https://github.com/doossee/vasl/issues/13) | hardware | whyTransistorExplode | None | Prototype A: report your parts |
| [#14 Prototype A: first firmware build and bare-board tap recording](https://github.com/doossee/vasl/issues/14) | firmware | whyTransistorExplode | [#13](https://github.com/doossee/vasl/issues/13) | Prototype A: first firmware build and bare-board tap recording |
| [#15 Prototype A: mark and vibration motor](https://github.com/doossee/vasl/issues/15) | hardware | whyTransistorExplode | [#14](https://github.com/doossee/vasl/issues/14) | Prototype A: mark and vibration motor |
| [#16 Prototype A: battery and Bluetooth](https://github.com/doossee/vasl/issues/16) | hardware | whyTransistorExplode | [#15](https://github.com/doossee/vasl/issues/15) | Prototype A: battery and Bluetooth |

## Qibla and glanceable prayer times

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#63 Find qibla offline](https://github.com/doossee/vasl/issues/63) | frontend | NodirbekXaydarov | contract of [#78](https://github.com/doossee/vasl/issues/78) | Render offline compass, calibration, location and unavailable-sensor states. |
| [#64 Add home screen widgets](https://github.com/doossee/vasl/issues/64) | frontend | NodirbekXaydarov | contract of [#79](https://github.com/doossee/vasl/issues/79) | Implement the home-widget presentation and timetable navigation against the published snapshot. |
| [#65 Add lock screen and live countdown views](https://github.com/doossee/vasl/issues/65) | frontend | NodirbekXaydarov | contract of [#79](https://github.com/doossee/vasl/issues/79) | Verify supported surfaces, then implement the approved lock-screen/countdown presentation and navigation. |
| [#66 Assess Apple Watch companion](https://github.com/doossee/vasl/issues/66) | backend | sisharpchi | [#70](https://github.com/doossee/vasl/issues/70) | Assess watch communication, hardware evidence and platform limits before proposing companion implementation. |
| [#78 Provide offline qibla bearing and sensor state](https://github.com/doossee/vasl/issues/78) | backend | sisharpchi | [#73](https://github.com/doossee/vasl/issues/73) | Calculate bearing from location, wrap heading differences across north, and expose unavailable, calibration and aligned states through a provider and fake. |
| [#79 Publish timetable snapshots for system widgets](https://github.com/doossee/vasl/issues/79) | backend | sisharpchi | [#31](https://github.com/doossee/vasl/issues/31) | Provide current city, timetable and next prayer to supported system surfaces; refresh after changes and rollover. Expose destination and stale states for platform views. |

## Reading journal

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#67 Start a reading journal](https://github.com/doossee/vasl/issues/67) | frontend | NodirbekXaydarov | contract of [#77](https://github.com/doossee/vasl/issues/77) | Build the first-use and book creation flows with validation messages. |
| [#68 Record reading progress](https://github.com/doossee/vasl/issues/68) | frontend | NodirbekXaydarov | contract of [#77](https://github.com/doossee/vasl/issues/77) | Build progress, correction and completion UI against the reading repository contract. |
| [#77 Persist books and validate page progress](https://github.com/doossee/vasl/issues/77) | backend | sisharpchi | None | Expose book creation, category and progress updates. Test invalid totals, correction, restart and near-completion increments against the approved last-page rule. |

## Ring integration and haptic feedback

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#81 Connect the app to the ring and recover the BLE session](https://github.com/doossee/vasl/issues/81) | backend | sisharpchi | [#16](https://github.com/doossee/vasl/issues/16) | Expose pairing, capabilities, reconnect and sync state with a fake transport. Check the two-step pairing, reconnection target and lossless retries from SPEC §9a on supported hardware. |
| [#82 Show pairing, ring status and supported settings](https://github.com/doossee/vasl/issues/82) | frontend | NodirbekXaydarov | contract of [#81](https://github.com/doossee/vasl/issues/81) | Show pairing and reconnect states, capability-specific controls and failures. Verify with fake connected, unavailable and disconnected rings; preserve access to screen counting. |
| [#83 Preserve zikr count and signal ring mode transitions](https://github.com/doossee/vasl/issues/83) | firmware | whyTransistorExplode | [#15](https://github.com/doossee/vasl/issues/15) | Verify deliberate activation, entry/tap/stage/completion/exit patterns, motor feedback rejection and preserved count across exit/re-entry. Record physical evidence and keep the existing tap thresholds. |
| [#84 Feed ring events into the zikr session](https://github.com/doossee/vasl/issues/84) | backend | sisharpchi | contract of [#81](https://github.com/doossee/vasl/issues/81), [#7](https://github.com/doossee/vasl/issues/7) | Map ring events to the existing zikr controller. Test reconnect without duplicate taps, app-owned stages in phase 1, and unsupported motor or mark capabilities. |
| [#85 Synchronize prayer times and haptic preferences over BLE](https://github.com/doossee/vasl/issues/85) | backend | sisharpchi | contract of [#81](https://github.com/doossee/vasl/issues/81), [#31](https://github.com/doossee/vasl/issues/31) | Publish the schedule/acknowledgment protocol contract first. Build the seven-day payload, retry failed transfer and replace stale schedules after city or time changes. Verify against a fake ring. |
| [#86 Synchronize ring feedback settings and quiet mode](https://github.com/doossee/vasl/issues/86) | backend | sisharpchi | contract of [#81](https://github.com/doossee/vasl/issues/81) | Expose per-tap feedback, target and prayer patterns and intensity where supported. Preserve desired and acknowledged settings across reconnect. Document the optional post-prayer zikr prompt separately. |
| [#87 Apply ring feedback settings and quiet mode](https://github.com/doossee/vasl/issues/87) | firmware | whyTransistorExplode | [#83](https://github.com/doossee/vasl/issues/83), contract of [#86](https://github.com/doossee/vasl/issues/86) | Verify disabling per-tap feedback, target and prayer patterns, and quiet mode suppressing the light while allowing vibration. Check reminder overlap with zikr on hardware; obtain a decision for signal priority. |
| [#88 Send the calculated qibla bearing to a capable ring](https://github.com/doossee/vasl/issues/88) | backend | sisharpchi | contract of [#81](https://github.com/doossee/vasl/issues/81), contract of [#78](https://github.com/doossee/vasl/issues/78) | Reuse the offline bearing, send it only to a ring advertising v2 compass support, and expose stale/unavailable state. Verify disconnect and location change with a fake. |
| [#89 Guide qibla search with vibration on the v2 ring](https://github.com/doossee/vasl/issues/89) | firmware | whyTransistorExplode | contract of [#88](https://github.com/doossee/vasl/issues/88) | On magnetometer hardware verify the flat-palm gesture, increasingly frequent pulses toward alignment, long vibration within ±5°, and 20-second timeout. Record calibration and interference tests. |
| [#90 Review optional ring and charging-station signals](https://github.com/doossee/vasl/issues/90) | firmware | whyTransistorExplode | [#16](https://github.com/doossee/vasl/issues/16) | Record feasibility and product decisions for a post-prayer zikr prompt and Fajr handoff when the ring is charging. Identify test hardware and verify that the proposed handoff avoids a double alarm. |
| [#92 Store the prayer schedule and vibrate offline](https://github.com/doossee/vasl/issues/92) | firmware | whyTransistorExplode | [#16](https://github.com/doossee/vasl/issues/16), contract of [#85](https://github.com/doossee/vasl/issues/85) | Implement the agreed schedule protocol on supported hardware. Disconnect the phone and verify seven days of reminders, replacement of an old schedule and no duplicate alert after reconnect. Record behavior when a reminder overlaps active counting. |
| [#93 Configure ring prayer and zikr feedback](https://github.com/doossee/vasl/issues/93) | frontend | NodirbekXaydarov | contract of [#86](https://github.com/doossee/vasl/issues/86), contract of [#85](https://github.com/doossee/vasl/issues/85) | Expose supported vibration, light, repeat and advance options and quiet mode. Distinguish pending from applied settings. Test a motorless ring and an offline ring with provider overrides. |

## Vasl navigation and device verification

| Issue | Side | Assignee | Depends on | Scope |
|---|---|---|---|---|
| [#69 Fit new journeys into Vasl navigation](https://github.com/doossee/vasl/issues/69) | frontend | NodirbekXaydarov | [#11](https://github.com/doossee/vasl/issues/11) | Prototype the new navigation and verify continued access to zikr against the existing shell. |
| [#70 Complete the reference device walkthrough](https://github.com/doossee/vasl/issues/70) | frontend | NodirbekXaydarov | None | Record remaining device evidence and identify inaccessible or platform-only flows. |
| [#71 Reconcile and prepare the GitHub batch](https://github.com/doossee/vasl/issues/71) | backend | sisharpchi | None | Reconcile the issue inventory, cross-team dependencies and approved OpenSpec task groups with the founder. |
| [#72 Make reference controls accessible in Vasl](https://github.com/doossee/vasl/issues/72) | frontend | NodirbekXaydarov | [#69](https://github.com/doossee/vasl/issues/69) | Verify focus, labels and return navigation in the approved screens, with localized widget tests. |

## Closed foundation issues used as the template

| Issue | Side | Assignee |
|---|---|---|
| [#1 add-zikr-foundation / 1: Environment, scaffold and CI](https://github.com/doossee/vasl/issues/1) | backend | sisharpchi |
| [#2 add-zikr-foundation / 2: Theme](https://github.com/doossee/vasl/issues/2) | frontend | NodirbekXaydarov |
| [#3 add-zikr-foundation / 3: Languages and settings](https://github.com/doossee/vasl/issues/3) | frontend | NodirbekXaydarov |
| [#4 add-zikr-foundation / 4: Counting rules](https://github.com/doossee/vasl/issues/4) | backend | sisharpchi |
| [#5 add-zikr-foundation / 5: Ready-made zikrs with draft protection](https://github.com/doossee/vasl/issues/5) | backend | sisharpchi |
| [#6 add-zikr-foundation / 6: Database and repository](https://github.com/doossee/vasl/issues/6) | backend | sisharpchi |
| [#7 add-zikr-foundation / 7: Live count and vibration](https://github.com/doossee/vasl/issues/7) | backend | sisharpchi |
| [#8 add-zikr-foundation / 8: Count screen](https://github.com/doossee/vasl/issues/8) | frontend | NodirbekXaydarov |
| [#9 add-zikr-foundation / 9: Zikr picker and custom zikr](https://github.com/doossee/vasl/issues/9) | frontend | NodirbekXaydarov |
| [#10 add-zikr-foundation / 10: History](https://github.com/doossee/vasl/issues/10) | frontend | NodirbekXaydarov |
| [#11 add-zikr-foundation / 11: Home and tabs](https://github.com/doossee/vasl/issues/11) | frontend | NodirbekXaydarov |
| [#12 add-zikr-foundation / 12: Release build and phone check](https://github.com/doossee/vasl/issues/12) | backend | sisharpchi |
