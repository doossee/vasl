# Design profile: Vasl

Written on 2026-11-29 with the `design-profile` skill of the founder's design plugin; updated on 2026-11-30 after a review of the screen mockups by the plugin's `design-reviewer`, and on 2026-12-01 with the founder's decision on the count screen's tabs. Every line is **found** (with its source), **told** (by the founder, with the date) or **assumed**. Design agents and reviewers read this file. The tokens themselves live in `openspec/changes/add-zikr-foundation/design.md`, section "Design tokens".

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
- Colour tokens (found: `design.md` Palette; contrast against the background computed on 2026-11-29 and rechecked on 2026-11-30):

| Role | Dark | Light | Contrast on background, dark / light |
|---|---|---|---|
| background | `#0B0B0B` | `#F7F5F0` | — |
| text | `#F1EFE8` | `#2C2C2A` | 17.1 / 12.8 |
| muted | `#888780` | `#5F5E5A` | 5.5 / 6.0 |
| hairline | `#2C2C2A` | `#D3D1C7` | 1.4 / 1.4: dividers only |
| accent | `#5DCAA5` | `#0F6E56` | 9.8 / 5.7 |
| error | `#F09595` | `#A32D2D` | 8.9 / 6.5 |

- Pairs that must never be the only sign of a state (found: review 2026-11-30): accent against muted is 1.8 : 1 dark and 1.05 : 1 light, so a selected tab, segment or item also changes shape or weight (an outline, a check mark, weight 500); a `hairline` fill is 1.4 : 1, so it never marks a selection and never draws a track or outline that carries meaning (use `muted`, or `accent` with `background` text: 9.8 / 5.7).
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
- 2026-11-23: prayers are marked on time / late / missed, with a day streak and a week view (found: app design §7). Reason: a gentle habit tracker. Cost: what a missed prayer does to the streak is not decided (open issue).
- 2026-11-28: Material widgets come from `material_ui` (found: `design.md` Decision 14). Reason: `package:flutter/material.dart` is deprecated since Flutter 3.50.
- 2026-11-29: the system typeface for interface text (told). Reason: familiar to older people, no extra download. Cost: Android and iPhone look slightly different.
- 2026-11-29: Material's `outline` is `muted` and `outlineVariant` is `hairline` (found: `design.md`). Reason: borders of fields and buttons need 3 : 1 (WCAG 1.4.11); `hairline` gives 1.4 : 1.
- 2026-11-30: Arabic text uses Amiri 1.003 (told, issue #2). Reason: classic naskh, the same on every phone. Cost: about 0.5 MB in the app.
- 2026-11-30: −1 sits at the top right of the count screen, above the counting area; only "total" stays at the bottom (told; `tasks.md` 8.3). Reason: at the bottom it sat where the thumb counts without looking, so an accidental −1 was likely. Cost: −1 cannot be reached with the counting thumb (a rare action).
- 2026-12-01: the count screen hides the tab bar; a 48 dp back arrow at the top left and the system back lead to the zikr list, and the round stays open (told; specs `app-shell`, `tasks.md` 11.3). Reason: under the counting area the tab bar sat where the thumb counts without looking, so counting could switch the tab. Cost: another tab is two touches away from the count screen.
- Only finished features get a tab: Home, Zikr and Settings now; Prayer and Qibla join later, five tabs in all (found: specs `app-shell`, app design §7).

## Thresholds

The plugin's keys end in `-web`; this is a Flutter app, so its values are in dp and sp.

- `text.body-web` = 16 sp for body text, and nothing smaller than 14 sp: all ages (told 2026-11-29).
- `act.target-web` = 48 dp: Material's size; older people, one hand.
- `act.danger-gap` = 16 dp between −1 and the counting area (review 2026-11-30, `tasks.md` 8.3): a touch just below −1 must not count, and a touch just above the counting area must not undo.
- `state.text-expansion` = 1.5 ×: Uzbek and Russian strings are long.
- `motion.frequent-max` = 250 ms; counting never waits for an animation.

## Open issues

- "Week" in History: a calendar week from Monday (specs `zikr-history`) or the last 7 days (mockups). With a calendar week, future days show a dash, not 0.
- The prayer day streak: what the person sees after a missed prayer. If the streak drops to zero, it may push people to mark "on time" for the number; options are week dots without a number, or a count that never resets.
- The brand glow colour: turquoise (app accent) or amber (3D model, earlier logo concepts). `docs/brand.md` says the backlight colour is chosen in the app; whether the app accent follows that choice is unknown, and a free colour cannot keep the contrast above.
- Short Uzbek labels for five tabs, chosen with a native speaker.
- The serif face for prayer names, and its Cyrillic and Uzbek coverage.
- Task frequencies and everyday products are assumed: check them with five people (`ui-rules`, `user-test.md`); the same test can show whether people find the way out of the count screen.

## Out of scope

The ring's own light and vibration (`docs/SPEC.md`); the hidden developer mode.
