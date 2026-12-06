# Pillars and Mindful feature audit and proposed Vasl backlog

Reference audit, 2026-12-06. The original feature inventory below supplies the acceptance scenarios for GitHub issues #30–#72. See [issue ownership and dependencies](issue-ownership.md) for the delivery split, additional backend contracts and ring work. The Android walkthrough and its coverage limits appear below. Dependencies run from verified prayer times to reminders, journal, widgets and planner, then from planner records to habit analytics. Qibla follows the existing Vasl phase order. Account, commerce, mosque feeds and social features require product decisions because Vasl currently works offline without an account.

## Existing GitHub work

Milestone 1, “Plan 1: app foundation and zikr”, is open with all twelve implementation issues closed. Milestone 2, “Prototype A”, is open. The issue inventory confirms these two assignments. The full milestone inventory was checked before publishing the reference issues. [GitHub issues](https://github.com/doossee/vasl/issues) · [Milestones](https://github.com/doossee/vasl/milestones)

| Issue | Existing scope | State | Milestone |
|---|---|---|---|
| [#1](https://github.com/doossee/vasl/issues/1) | add-zikr-foundation / 1: Environment, scaffold and CI | closed | 1 |
| [#2](https://github.com/doossee/vasl/issues/2) | add-zikr-foundation / 2: Theme | closed | 1 |
| [#3](https://github.com/doossee/vasl/issues/3) | add-zikr-foundation / 3: Languages and settings | closed | 1 |
| [#4](https://github.com/doossee/vasl/issues/4) | add-zikr-foundation / 4: Counting rules | closed | 1 |
| [#5](https://github.com/doossee/vasl/issues/5) | add-zikr-foundation / 5: Ready-made zikrs with draft protection | closed | 1 |
| [#6](https://github.com/doossee/vasl/issues/6) | add-zikr-foundation / 6: Database and repository | closed | 1 |
| [#7](https://github.com/doossee/vasl/issues/7) | add-zikr-foundation / 7: Live count and vibration | closed | 1 |
| [#8](https://github.com/doossee/vasl/issues/8) | add-zikr-foundation / 8: Count screen | closed | 1 |
| [#9](https://github.com/doossee/vasl/issues/9) | add-zikr-foundation / 9: Zikr picker and custom zikr | closed | 1 |
| [#10](https://github.com/doossee/vasl/issues/10) | add-zikr-foundation / 10: History | closed | 1 |
| [#11](https://github.com/doossee/vasl/issues/11) | add-zikr-foundation / 11: Home and tabs | closed | 1 |
| [#12](https://github.com/doossee/vasl/issues/12) | add-zikr-foundation / 12: Release build and phone check | closed | 1 |
| [#13](https://github.com/doossee/vasl/issues/13) | Prototype A: report your parts | open | 2 |
| [#14](https://github.com/doossee/vasl/issues/14) | Prototype A: first firmware build and bare-board tap recording | open | 2 |
| [#15](https://github.com/doossee/vasl/issues/15) | Prototype A: mark and vibration motor | open | 2 |
| [#16](https://github.com/doossee/vasl/issues/16) | Prototype A: battery and Bluetooth | open | 2 |

## Reference evidence and design translation

- Pillars presents a day view with civil and Hijri dates, a prominent next prayer and countdown, a directional qibla cue, and a tracker with weekly indicators. Separate the frequent action of recording a prayer from the occasional action of editing its history. Keep Vasl’s zikr entry accessible. The site also demonstrates a blocker with a timed bypass and a fasting ledger showing the missed day, reason and outstanding count. [Pillars](https://thepillarsapp.com/) · [Tracker](https://thepillarsapp.com/prayer-tracker-app)
- Calculation, notifications, secondary times and mosque schedules have distinct settings and data sources. The mosque feature is regional beta. Capture Android availability separately from iOS alarm and watch behavior. [Prayer times](https://thepillarsapp.com/prayer-times-app) · [Notifications](https://thepillarsapp.com/prayer-notifications) · [Night and Duha times](https://thepillarsapp.com/tahajjud-duha-times) · [Mosques](https://thepillarsapp.com/mosque-prayer-times)
- Direction guidance, widgets and watch complications solve different tasks. Match their data to the same selected city. The store also describes premium personalization. [Qibla](https://thepillarsapp.com/qibla-finder-app) · [Widgets](https://thepillarsapp.com/prayer-times-widget) · [Watch](https://thepillarsapp.com/apple-watch-prayer-app) · [Store listing](https://apps.apple.com/gb/app/pillars-prayer-times-qibla/id1559086853)
- Mindful’s public demo places task rows under prayer-time headings. Each row exposes time, duration and life area. The habit grid distinguishes three outcomes and the chart labels all five axes. The website offers light/dark appearance and Google sign-in. Its invitations are advertised, with the recipient journey pending verification. [Mindful](https://mindful.so/)
- The mobile listing adds learning cards, email sign-in and Uzbek localization. The description mentions both a 60-day grid and 90-day streaks. Verify the metrics independently. [Mindful App Store](https://apps.apple.com/za/app/mindful-so/id6787871842)

## Reference feature inventory

### 1. Daily prayer times

A person can see the next prayer and a trustworthy local timetable offline.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 1.1 | Choose a city or use location | Offer manual offline city selection when location is denied. On travel, offer the detected city and retain the previous choice on cancellation. |
| 1.2 | Calculate and verify prayer times | Check Hanafi Asr and selectable calculation methods against the cities and tolerances in Vasl app design §9. Changing the method or a prayer offset must update today's list and next prayer. |
| 1.3 | Show today and the next prayer | Show prayer names and times, current city, civil and Hijri dates and next-prayer countdown. Check the transitions after Isha and at midnight, including manual Hijri correction. |
| 1.4 | Show additional worship times | Expose sunrise, Duha, the middle of the night and last third in the timetable details. Confirm boundaries with a religious reviewer before specifying expected times. |
| 1.5 | Expose advanced calculation settings | Show the active method, high-latitude rule, custom twilight angles and per-time offsets. Test a manual override, travel and cancellation against the locally approved timetable. |

### 2. Prayer reminders

A person can hear or feel the reminders they selected.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 2.1 | Configure each prayer independently | Offer off, vibration, short adhan and full adhan per the Vasl design. Switching one prayer off must cancel only that prayer's pending reminders. |
| 2.2 | Keep local reminders accurate | Reconcile alarms after time-zone, location, method and permission changes. Test duplicate suppression and the Android battery-management recovery flow on hardware. |
| 2.3 | Verify full adhan on each OS | Test silent mode, permission denial, interruption and stop controls using approved audio. Record Android and iOS behavior separately. |
| 2.4 | Set a Fajr smart alarm | Preview the upcoming alarm relative to Fajr and sunrise. Test the next day, disable, and a change of city. Verify the reference's offset choices on device. |
| 2.5 | Preview per-prayer reminder timing | Show the selected prayer, timing and sound on one screen. The reference offers on-time and 5, 10, 15 and 30 minute choices. Verify offset direction and use approved Vasl audio before scheduling. |

### 3. Prayer and fasting journal

A person can correct a past entry and see its effect on their history.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 3.1 | Log prayer status | Record on time, late and missed against a selected prayer and date. Editing yesterday's entry must update the correct day after restart. |
| 3.2 | View weekly consistency | Use daily indicators and a seven-day overview. Distinguish future, unrecorded and recorded prayers. Resolve the open streak rule in the design profile. |
| 3.3 | Pause prayer tracking | Show when an exemption is active and allow resuming. Confirm inclusive date boundaries, privacy and streak handling before implementation. |
| 3.4 | Record and make up missed fasts | Capture missed date and reason, outstanding total and make-up date. Undoing a make-up must restore the outstanding day exactly once. |
| 3.5 | Show per-prayer trends and review badges | From weekly history, inspect consistency for each prayer and the fasting balance. Specify how a corrected or exempt day affects the trend. Review streak badges with the founder before implementing rewards. |

### 4. Qibla and glanceable prayer times

A person can find the direction or check the next prayer without navigating the timetable.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 4.1 | Find qibla offline | Combine bearing with compass guidance and calibration. Provide a readable state for unavailable sensor or location. Schedule in the later qibla phase. |
| 4.2 | Add home screen widgets | Show next prayer or the day's list. Align the widget with the app after a method change and across the last prayer of the day. |
| 4.3 | Add lock screen and live countdown views | Inventory supported OS surfaces first. Validate rollover, stale data and opening the corresponding timetable. |
| 4.4 | Assess Apple Watch companion | Inventory prayer list, qibla and complications. Verify update behavior on watch hardware before promising parity. |

### 5. Mosques and prayer focus

A person can distinguish mosque times from calculated times and understand a focus restriction.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 5.1 | Follow a mosque timetable | Distinguish adhan and iqama, source, date and coverage. Define an approved Uzbekistan data source and fallback for missing or stale entries. |
| 5.2 | Configure prayer-linked app blocking | Inventory PrayFirst selection, system permissions, blocked screen, temporary bypass and release after logging. Prototype against each OS before committing to support. |

### 6. Prayer-based day planner

A person can plan and amend activities across a sunset-to-sunset day.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 6.1 | Build the Maghrib-to-Maghrib timeline | Group activities between prayers with their start time, duration and category. Test immediately before and after local Maghrib, including civil midnight. |
| 6.2 | Manage one-off activities | Inventory add, detail, edit, complete and remove flows. Specify how fixed-time and prayer-relative tasks behave when the city changes. |
| 6.3 | Schedule recurring habits | Support the verified daily, weekdays and selected weekly day patterns. Verify exceptions and edit scope on device. Editing one occurrence must preserve earlier history. |
| 6.4 | Review invitations and sharing | Document the invitation entry point, what the recipient sees, expiry and cancellation. Obtain a product decision on networking and consent before implementation. |
| 6.5 | Add activities directly from a prayer interval | A quick-entry sheet inherits its prayer. Opening the detailed editor preserves the draft. Cancelling leaves the day unchanged. Include a fixed-clock alternative, duration and category. |
| 6.6 | Preview monthly and custom repeat schedules | Offer monthly and custom weekday selection alongside existing patterns. Preview the next occurrence, occurrences this month and duration. Define short-month and sunset-boundary behavior before implementing. |
| 6.7 | Browse planner dates | Open a month grid from Today, inspect a different day, then use Today to return. The selected date and the prayer intervals must agree. |

### 7. Habit history and balance

A person can tell which habits were scheduled and how their time was distributed.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 7.1 | Show habit calendar | Provide a row per habit with distinct unscheduled, missed and completed days. Verify the 60-day grid and the separately advertised 90-day streak period on device. |
| 7.2 | Summarize habit consistency | Show longest streak, completion percent and active habit count. Agree on denominators and test a habit with zero scheduled days. |
| 7.3 | Analyze five life areas | Group physical, social, financial, educational and spiritual activity. Provide readable values alongside the five-axis chart. Verify metric, units and period before specifying calculations. |
| 7.4 | Compare activity across periods | Provide 7-, 30- and 90-day views, activity and duration summaries, daily average, current and previous period chart and per-area change. Label each metric’s own date range. Test the first period with no previous records. |
| 7.5 | Explain empty habits and analysis | Show an example and a route to add an activity. Distinguish illustrative data from personal totals to screen-reader users as well as sighted users. |

### 8. Learning and personal preferences

A person can use reviewed learning material and understand optional account or supporter features.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 8.1 | Review learning cards | Inventory Quran themes, Sunnah reminders and Arabic study cards separately. Verify navigation, attribution, language and religious review before release. |
| 8.2 | Assess account entry points | Compare Mindful web Google sign-in with the store's email description and test mobile entry, cancellation and offline states. Preserve guest use under the current Vasl design. |
| 8.3 | Assess supporter features | Inventory premium boundaries, purchase and restore screens, themes, alternative icon and supporter birds. Document original Vasl design and product decisions before scheduling commercial work. |
| 8.4 | Review privacy, account and feedback entry points | Inventory privacy preferences, sharing, FAQ, bug reports, feature requests, newsletter, sign-out and account deletion. Document what each sends or removes. Obtain a separate decision for external services and promotions. |

### 9. Vasl navigation and device verification

Every observed feature maps to a draft or an explicit product decision.

| Local ID | Proposed issue | Acceptance scenario or discovery deliverable |
|---|---|---|
| 9.1 | Fit new journeys into Vasl navigation | Prototype Home → next prayer, tracker → correction, and planner → activity while preserving access to Zikr. Check light/dark, large type, screen readers and all four Vasl locales. |
| 9.2 | Complete the reference device walkthrough | Record app version, platform, entry point, controls, back behavior, empty/denied/paid states and evidence for each screen. Use test data. Mark gated flows and iOS-only surfaces explicitly. |
| 9.3 | Reconcile and prepare the GitHub batch | Recheck all issue states and all milestones including empty ones. Attach source, dependency, acceptance scenarios and an OpenSpec task group to each approved issue before publishing. |
| 9.4 | Make reference controls accessible in Vasl | Give icon-only fasting, pause, calendar and prayer alert actions meaningful labels. Verify focus order, date navigation and return focus after dismissing a sheet. |

### 10. Reading journal

A person can keep a list of books and record reading progress.

| Local ID | Proposed issue | Acceptance scenario |
|---|---|---|
| 10.1 | Start a reading journal | Add a book by title, total pages and category. Test cancel, missing title and invalid page count. The reference groups books as Islamic, general or fiction. |
| 10.2 | Record reading progress | Show current page, total and percentage with +1, +5 and +10 shortcuts. Define completion and correction behavior. Test near the last page and after reopening. |

## Android walkthrough, 6 December 2026

The installed versions were Pillars 3.0.13 and Mindful 1.0.3. The walkthrough used an already configured device and account. The following observations describe screens and controls. Viewing a control establishes its presence. Alarm delivery, purchase restoration, saved records and data deletion require separate tests.

| App and route | Observed interaction | Drafts |
|---|---|---|
| Pillars → Prayer | A sky illustration and arc place the current prayer in the day. The current row has a strong outline, elapsed rows are muted, and the next prayer has a countdown. Date arrows sit beside the civil and Hijri dates. The row’s bell opens per-prayer choices for silence, a notification or athan. A disabled-permission state links to recovery. | 1.3, 2.1–2.3 |
| Pillars → Settings → Prayer Times / Other | The calculation sheet exposes Asr method, travel auto-detection, location, high-latitude rule, custom angles and offsets. The reference suggests background location. Vasl’s approved design uses foreground location and manual city selection. Other settings include Hijri correction, a Maghrib rollover explanation and haptic feedback. | 1.1–1.3, 1.5, 9.1 |
| Pillars → Qibla → information | The compass announces turn direction in degrees. Troubleshooting explains how to hold the phone flat, refresh location and identify magnetic interference. | 4.1 |
| Pillars → Tracker | Five prayer rows, date arrows, badge introduction and icon shortcuts sit above a swipeable summary. Its pages show weekly completion, individual prayer trends, fasting balance and a referenced verse. The fasting introduction explains backdating a missed fast and recording a make-up. The ledger includes an empty state and a completed filter. | 3.1–3.5, 8.1, 9.4 |
| Pillars → Settings | Auto/day/night appearance, language, mosque pilot, share action, privacy centre, newsletter, FAQ, issue reporting, feature requests and a companion-app promotion are visible. The installed package registers an Android home-screen widget. The widget was not placed on the personal launcher. | 4.2, 5.1, 8.3–8.4, 9.1 |
| Mindful → Today → Calendar / add after prayer | A circular prayer clock shows the countdown and next time. The active interval carries a text label. Each interval has its own add action. A quick-entry sheet can expand into an editor with prayer or exact time, duration, recurrence and life area. The editor presents the next occurrence and count this month. A month picker includes a Today shortcut. | 6.1–6.3, 6.5–6.7 |
| Mindful → Habits / Analysis | Habit rows show frequency, percentage, current and best streak and a 60-day grid. Analysis offers 7/30/90 days, five axes, current and previous periods and per-area changes. Both empty screens show examples and a route to Today. The 90-day analysis selector does not itself establish a 90-day habit streak rule. | 7.1–7.5 |
| Mindful → Books → Add book | The first-use screen leads directly to title, total pages and category. Example records show page counts, percentages and three increment buttons. The observed Books tab is a reading journal. Learning cards remain a separate store-listed feature. | 8.1, 10.1–10.2 |
| Mindful → Settings → Reminders | Settings include profile, city, time zone, calculation method, high-latitude rule, Asr school, device language, sign-out and account deletion. The reminder list has one row per obligatory prayer. Sunrise is excluded. Each prayer offers timing, vibration, system sound and two adhan choices. | 1.1–1.2, 1.5, 2.1, 2.5, 8.2, 8.4 |

### Coverage limits

The Android walkthrough covered all four Pillars tabs and all five Mindful tabs. It did not establish the complete first-run flow, premium purchase and restore, invitation recipient experience, populated history, background delivery or iOS and Watch behavior. Mindful’s illustrated empty states provided examples of reading and analytics without writing to the phone owner’s history. Mosque data coverage in Uzbekistan, PrayFirst, smart alarms, mobile learning cards and the 90-day streak claim still need direct verification. Keep these claims attributed to their public source until tested.

## Verification before publication

Compare each mobile route with the inventory above, including onboarding, settings submenus, widgets, permission recovery, subscription entry and any features absent from the public pages. Document differences by OS and version. Turn newly observed behavior into an issue or add an acceptance scenario to the matching draft. Exact religious rules, calculation parameters, streak rules and subscription decisions need approved sources. Follow the existing architecture, design profile and app design §9 for the Vasl implementation.
