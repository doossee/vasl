# Design profile: Vasl

Written on 2026-11-29 with the `design-profile` skill of the founder's design plugin; updated on 2026-11-30 after a review of the screen mockups by the plugin's `design-reviewer`, and on 2026-12-01 with the founder's decision on the count screen's tabs and a second review with plugin 0.11.0. The `design-profile` skill and the reviewer were removed from the plugin in 0.9.0; screens are now checked in three stages: `design-system` (the token check), `practical-ui` (PU-* rules and `checklist.md`) and `ux-rules` (LAW-* rules and WCAG 2.2). Every line is **found** (with its source), **told** (by the founder, with the date) or **assumed**. Design agents and reviewers read this file. The tokens themselves live in `openspec/changes/add-zikr-foundation/design.md`, section "Design tokens".

## Product

A minimalist smart ring for Muslims and its phone app. Zikr is counted by thumb taps on the ring or by touching the screen; the app reminds about prayers (found: `docs/SPEC.md`, `AGENTS.md`). The first app version counts zikr on the screen, without a ring (found: change `add-zikr-foundation`).

## People and tasks

One role: a Muslim who does zikr (found: `docs/SPEC.md`). Frequencies are **assumed** until checked with people.

- Count a zikr: several times a day, often after each of the five prayers ("After prayer": 33 / 33 / 34) (found: app design §7).
- See today's total: daily (found: app design §7).
- Pick a ready-made zikr or make a custom one: weekly or rarer.
- Look at history by day, week or month: weekly.
- Later: prayer times and marking each prayer (on time / late / missed) five times a day, qibla (found: app design §5, §7).

Risky: −1 removes a counted touch; deleting a custom zikr asks for confirmation (found: specs `zikr-library`); a count must never reset by itself (found: SPEC §9a R1); a prayer mark changes the day streak (found: app design §7).

## Audience experience

- All ages, including older people who rarely use apps (told 2026-11-29). Text and targets are sized for them.
- Products used every day: Telegram, a bank app, a prayer-time app (**assumed**; check in interviews).

## Devices and conditions

- Android phones first, 360–412 dp wide (**assumed**); the smallest layout tested is 320 × 568 dp at system font scale 2.0 (found: `tasks.md` 8.1, `design.md` Review Focus). iOS must compile (found: `AGENTS.md`).
- Counting happens with one hand, without looking at the screen, in the dark at night and in the mosque in silence (told 2026-11-29). So the counting area is the largest target and reaches the bottom edge where the thumb rests; feedback is vibration (found: specs `zikr-counting`); counting zikr is silent; the dark theme must be comfortable at night.
- Sound exists only in prayer notifications: off, vibration, short adhan or full adhan, chosen per prayer (found: app design §7).
- Offline; no network permission (found: `docs/architecture.md`).

## Languages and locales

- Uzbek (Latin), Uzbek (Cyrillic), Russian, English; English is the fallback (found: specs `app-settings`).
- Arabic zikr text is shown right to left, with transliteration (found: `tasks.md` 8.2).
- Longest languages: Uzbek and Russian (**assumed**); strings must fit at 1.5 × the English length. Uzbek Cyrillic tab labels ("Созламалар", "Бош саҳифа") already overflow a 78 dp tab when there are five tabs (found: review 2026-11-30).
- Numbers, dates and times follow the chosen language through `intl` (**assumed**): thousands grouped with a space in Uzbek and Russian ("1 217"), with a comma in English; 24-hour clock in all four languages (**assumed**: the norm in Uzbekistan); dates as "30 ноября", "30-noyabr", "30 November".
- Weeks start on Monday (found: specs `zikr-history`); the mockups show the last 7 days instead (open issue). The Hijri date comes later.

## Accessibility target

WCAG 2.2 AA (**assumed** default). Contrast of 4.5 or more for text is already a test in task 2 (found). Layouts must work at system font scale 2.0 (found: `design.md` Review Focus). Screen reader: TalkBack (**assumed**).

## Platforms and design system

- Flutter; Material 3 widgets from the `material_ui` package (found: `design.md` Decision 14).
- Themes: system, light, dark (found: specs `app-settings`).
- Typefaces: interface text uses the system typeface, Roboto on Android and SF on iOS (told 2026-11-29). Arabic text uses Amiri 1.003 (told 2026-11-30, issue #2). Prayer names use a serif face (found: app design §6); which one is not decided (open issue).
- Colour tokens (found: `design.md` Palette; contrast against the background computed on 2026-11-29, rechecked on 2026-11-30 and 2026-12-01; the plugin's token check passes every text, border and focus pair):

| Role | Dark | Light | Contrast on background, dark / light |
|---|---|---|---|
| background | `#0B0B0B` | `#F7F5F0` | — |
| text | `#F1EFE8` | `#2C2C2A` | 17.1 / 12.8 |
| muted | `#B4B2A9` | `#5F5E5A` | 9.3 / 6.0 (APCA Lc 60 / 76) |
| hairline | `#2C2C2A` | `#D3D1C7` | 1.4 / 1.4: dividers only |
| accent | `#5DCAA5` | `#0F6E56` | 9.8 / 5.7 |
| error | `#F09595` | `#A32D2D` | 8.9 / 6.5 |

- Pairs that must never be the only sign of a state (found: review 2026-11-30): accent against muted is 1.06 : 1 dark and 1.05 : 1 light, so a selected tab, segment or item also changes shape or weight (an outline, a check mark, weight 500); a `hairline` fill is 1.4 : 1, so it never marks a selection and never draws a track or outline that carries meaning (use `muted`, or `accent` with `background` text: 9.8 / 5.7).
- The accent marks only what can be pressed and progress graphics; text that cannot be pressed uses text or muted (told 2026-12-01; `design.md` Palette).
- Type, spacing, radius, size and motion tokens: `design.md`, "Design tokens" (added 2026-11-29). Missing roles: the next prayer's name and time (28 sp in the mockups) and the serif face for prayer names; add them before the prayer screens are built.

## Brand

Fixed: the wordmark "vasl" in lowercase (found: `docs/brand.md`, `app/lib/l10n/app_en.arb`); one accent colour, the glow of the ring's mark, turquoise by default (found: app design §6); the mark's shape. In the interface the ring is drawn as its mark: an outlined capsule with round ends, about 2.5 : 1 like the 3.8 × 1.5 mm groove (told 2026-11-30: as in the 3D model; found: SPEC §5.2a), not an ellipse and never filled. The logo is not final (found: `docs/brand.md`). May adapt: the accent's lightness per theme (found: Palette).

## Taste

calm 1 · spacious 4 · strict 2 · brand-led 2 · conventional 2 (**assumed** from app design §6: matte black, thin lines, lots of whitespace, one accent, large thin numerals; familiar controls, because the audience includes older people).

References, for their principles and not their looks (found: app design §6): Pillars, Sajda, Nothing X.

## Team principles

- "The count never resets by itself." (found: SPEC §9a R1)
- No filled cards, thin dividers, one accent colour; everything except the main number is small and muted (found: app design §6).
- Worship is never behind a paywall (found: `CLAUDE.md`).

## Decisions already taken

- 2026-11-23: dark base "like the ring"; the light theme has the same layout (found: app design §6). Reason: the app should feel like the ring. Cost: two themes to design and test.
- 2026-11-23: prayers are marked on time / late / missed, with a day streak and a week view (found: app design §7). Reason: a gentle habit tracker. Cost: a missed prayer resets the number to zero (approved rule: a past day with a missed or unrecorded prayer breaks the streak; exempt days leave it unchanged; `add-prayer-journal` spec, approved in #107). The overview shows the number beside the daily dots so the dots explain a zero.
- 2026-11-28: Material widgets come from `material_ui` (found: `design.md` Decision 14). Reason: `package:flutter/material.dart` is deprecated since Flutter 3.50.
- 2026-11-29: the system typeface for interface text (told). Reason: familiar to older people, no extra download. Cost: Android and iPhone look slightly different.
- 2026-11-29: Material's `outline` is `muted` and `outlineVariant` is `hairline` (found: `design.md`). Reason: borders of fields and buttons need 3 : 1 (WCAG 1.4.11); `hairline` gives 1.4 : 1.
- 2026-11-30: Arabic text uses Amiri 1.003 (told, issue #2). Reason: classic naskh, the same on every phone. Cost: about 0.5 MB in the app.
- 2026-11-30: −1 sits at the top right of the count screen, above the counting area; only "total" stays at the bottom (told; `tasks.md` 8.3). Reason: at the bottom it sat where the thumb counts without looking, so an accidental −1 was likely. Cost: −1 cannot be reached with the counting thumb (a rare action).
- 2026-12-01: the count screen hides the tab bar; a 48 dp back arrow at the top left and the system back lead to the zikr list, and the round stays open (told; specs `app-shell`, `tasks.md` 11.3). Reason: under the counting area the tab bar sat where the thumb counts without looking, so counting could switch the tab. Cost: another tab is two touches away from the count screen.
- 2026-12-01: dark `muted` is `#B4B2A9`, not `#888780` (told; `design.md` Palette, `tasks.md` 2.5). Reason: `#888780` passes WCAG (5.5) but scores APCA Lc 38 on the dark background, too faint for "of 33", "total" and dates read by older people at night (`practical-ui` PU-COL-2). Cost: muted and text are closer (1.85 : 1), so hierarchy rests more on size and weight.
- 2026-12-01: the accent marks only what can be pressed and progress graphics (told; `design.md` Palette). Reason: green text that cannot be pressed ("in 42 min", "Done…") teaches that green is not a button (PU-COL-7). Cost: the done message and countdowns are quieter.
- 2026-12-01: picking another zikr while a round is unfinished asks first (told; specs `zikr-counting`, `tasks.md` 9.3). Reason: one touch on the list silently ended a round and lost its place, for example 12 of 33 in the second stage. Cost: one more touch when switching on purpose.
- Only finished features get a tab: Home, Zikr and Settings now; Prayer and Qibla join later, five tabs in all (found: specs `app-shell`, app design §7).

## Thresholds

Values in dp and sp (a Flutter app); rule IDs are the plugin's.

- Body text 16 sp, nothing smaller than 14 sp: all ages (told 2026-11-29). PU-TYPE-5 asks 18 for long reading; Vasl has none.
- Targets 48 dp with at least 8 dp between them (PU-BTN-9, Material).
- 16 dp between −1 and the counting area (review 2026-11-30, `tasks.md` 8.3; LAW-FITTS): a touch just below −1 must not count, and a touch just above the counting area must not undo.
- Contrast: WCAG 4.5 : 1 for text and 3 : 1 for control borders; in the dark theme also APCA Lc 60 for text under 24 sp (PU-COL-2).
- Strings fit at 1.5 × the English length: Uzbek and Russian are long.
- Motion at most 250 ms; counting never waits for an animation (LAW-DOHERTY allows 400 ms; ours is stricter).

## Where Vasl differs from `practical-ui`

The product's decisions win (the skill's own rule); each line is the difference, found in the review of 2026-12-01.

- PU-TYPE-3: three weights; 300 only for the 48 and 96 sp numerals ("large thin numerals", app design §6), 500 for titles and labels.
- PU-TYPE-1 and 2: Amiri for Arabic; a serif face for prayer names in rows, not only in headings.
- PU-TYPE-7: caption 14/20 is a little tighter than body 16/24; no effect on reading.
- PU-COL-11: dark is the base theme ("like the ring").
- PU-COL-4 and 8: one state colour (error) and no state surfaces; nothing else needs them yet.
- PU-LAY-6: no shadows, thin lines only.
- PU-COPY-2: captions start lowercase ("zikr today", "total 12").
- PU-BTN-1: a secondary button is a `muted` outline with accent text; a tertiary button has no underline.
- PU-FORM-7: a field's error sits under it (Material); the hint sits above it.
- PU-LESS-1: the source line "screen" and "ring not connected" are shown although they never change in this version (specs `zikr-counting`, `app-shell`).
- PU-BASE-3: from launch, counting takes two touches (the Zikr tab, then the row); the spec sets it.

## Open issues

- "Week" in History: a calendar week from Monday (specs `zikr-history`) or the last 7 days (mockups). With a calendar week, future days show a dash, not 0.
- None about the prayer day streak (#47, decided: the seven-day overview shows the day streak from the journal contract as "Day streak: N days" next to the daily dots; a past day with a missed or unrecorded prayer breaks it, exempt days leave it unchanged, and the current incomplete day does not break it).
- Prayer-streak badges (#50, not implemented, review with the founder): rewards for streaks are not shown. Options: (a) no badges; keep only the day streak and trends; (b) quiet milestone marks without points or competition beside the day streak, such as first completed week, 7-day and 30-day streaks; (c) one longest-streak mark in the trends section. Risk: a badge for the streak may push people to mark prayers on time for the number (see the 2026-11-23 streak decision). Any badge must keep worship free, avoid loss-framing when a streak resets, and have founder-chosen wording and thresholds. Recommendation: (b), only after the founder decides.
- The brand glow colour: turquoise (app accent) or amber (3D model, earlier logo concepts). `docs/brand.md` says the backlight colour is chosen in the app; whether the app accent follows that choice is unknown, and a free colour cannot keep the contrast above.
- Tab labels: "Настройки" needs about 71 dp at 14 sp; with five tabs a 320 dp phone gives 64 dp each, so it does not fit even in Russian, and at font scale 2.0 it does not fit with three tabs (review 2026-12-01). Decide whether labels wrap to two lines or stop growing past a scale, and choose short Uzbek labels with a native speaker.
- "ring not connected" on Home in a version without a ring reads like a fault (review 2026-12-01); hide it until the ring layer exists, or later make it a way into the ring screen.
- The serif face for prayer names, and its Cyrillic and Uzbek coverage.
- Task frequencies and everyday products are assumed: check them with five people (`ux-rules`, LAW-AESTHETIC-USABILITY: watch what people do); the same test can show whether people find the way out of the count screen.

## Out of scope

The ring's own light and vibration (`docs/SPEC.md`); the hidden developer mode.
