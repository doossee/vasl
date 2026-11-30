# Design profile: Vasl

Written on 2026-11-29 with the `design-profile` skill of the founder's design plugin. Every line is **found** (with its source), **told** (by the founder on 2026-11-29) or **assumed**. Design agents and reviewers read this file. The tokens themselves live in `openspec/changes/add-zikr-foundation/design.md`, section "Design tokens".

## Product

A minimalist smart ring for Muslims and its phone app. Zikr is counted by thumb taps on the ring or by touching the screen; the app reminds about prayers (found: `docs/SPEC.md`, `AGENTS.md`). The first app version counts zikr on the screen, without a ring (found: change `add-zikr-foundation`).

## People and tasks

One role: a Muslim who does zikr (found: `docs/SPEC.md`). Frequencies are **assumed** until checked with people.

- Count a zikr: several times a day, often after each of the five prayers ("After prayer": 33 / 33 / 34) (found: app design §7).
- See today's total: daily (found: app design §7).
- Pick a ready-made zikr or make a custom one: weekly or rarer.
- Look at history by day, week or month: weekly.
- Later: prayer times five times a day, qibla (found: app design §5, §9).

Risky: −1 removes a counted touch; deleting a custom zikr asks for confirmation (found: specs `zikr-library`); a count must never reset by itself (found: SPEC §9a R1).

## Audience experience

- All ages, including older people who rarely use apps (told). Text and targets are sized for them.
- Products used every day: Telegram, a bank app, a prayer-time app (**assumed**; check in interviews).
- Reference products: Pillars, Sajda, Nothing X, for their principles, not their looks (found: app design §6).

## Devices and conditions

- Android phones first, 360–412 dp wide (**assumed**); iOS must compile (found: `AGENTS.md`).
- Counting happens with one hand, without looking at the screen, in the dark at night and in the mosque in silence (told). So the counting area is the largest target, feedback is vibration (found: specs `zikr-counting`), the app makes no sounds, and the dark theme must be comfortable at night.
- Offline; no network permission (found: `docs/architecture.md`).

## Languages and locales

- Uzbek (Latin), Uzbek (Cyrillic), Russian, English; English is the fallback (found: specs `app-settings`).
- Arabic zikr text is shown right to left, with transliteration (found: `tasks.md` 8.2).
- Longest languages: Uzbek and Russian (**assumed**); strings must fit at 1.5 × the English length.
- Weeks start on Monday (found: specs `zikr-history`). The Hijri date comes later.

## Accessibility target

WCAG 2.2 AA (**assumed** default). Contrast of 4.5 or more for text is already a test in task 2 (found). Layouts must work at system font scale 2.0 (found: `design.md` Review Focus). Screen reader: TalkBack (**assumed**).

## Platforms and design system

- Flutter; Material 3 widgets from the `material_ui` package (found: `design.md` Decision 14).
- Themes: system, light, dark (found: specs `app-settings`).
- Interface text uses the system typeface: Roboto on Android, SF on iOS (told). Arabic uses Amiri if the founder agrees in issue #2, otherwise the system font (found: `tasks.md` 2.1).
- Colour tokens (found: `design.md` Palette; contrast against the background computed on 2026-11-29):

| Role | Dark | Light | Contrast on background, dark / light |
|---|---|---|---|
| background | `#0B0B0B` | `#F7F5F0` | — |
| text | `#F1EFE8` | `#2C2C2A` | 17.1 / 12.8 |
| muted | `#888780` | `#5F5E5A` | 5.5 / 6.0 |
| hairline | `#2C2C2A` | `#D3D1C7` | 1.4 / 1.4: dividers only |
| accent | `#5DCAA5` | `#0F6E56` | 9.8 / 5.7 |
| error | `#F09595` | `#A32D2D` | 8.9 / 6.5 |

- Type, spacing, radius, size and motion tokens: `design.md`, "Design tokens" (added 2026-11-29).

## Brand

Fixed: the wordmark "vasl" in lowercase (found: `docs/brand.md`, `app/lib/l10n/app_en.arb`); one accent colour, the glow of the ring's mark, turquoise by default (found: app design §6); the horizontal oval of the mark (found: `docs/brand.md`). The logo is not final (found: `docs/brand.md`). May adapt: the accent's lightness per theme (found: Palette).

## Taste

calm 1 · spacious 4 · strict 2 · brand-led 2 · conventional 2 (**assumed** from app design §6: matte black, thin lines, lots of whitespace, one accent, large thin numerals; familiar controls, because the audience includes older people).

## Team principles

- "The count never resets by itself." (found: SPEC §9a R1)
- No filled cards, thin dividers, one accent colour; everything except the main number is small and muted (found: app design §6).
- Worship is never behind a paywall (found: `CLAUDE.md`).

## Decisions already taken

- 2026-11-23: dark base "like the ring"; the light theme has the same layout (found: app design §6).
- 2026-11-28: Material widgets come from `material_ui` (found: `design.md` Decision 14).
- 2026-11-29: the system typeface for interface text (told).

## Thresholds

- `text.body` = 16 sp for body text, and nothing smaller than 14 sp: all ages (told).
- `act.target` = 48 dp: Material's size; older people, one hand.
- `state.text-expansion` = 1.5 ×: Uzbek and Russian strings are long.
- `motion.frequent-max` = 250 ms; counting never waits for an animation.

## Open issues

- The Palette mapped Material's `outline` to `hairline`, which would give text-field and button borders 1.4 : 1 contrast, below the 3 : 1 that WCAG 1.4.11 requires. Fixed in `design.md` on 2026-11-29: `outline` = `muted`, `outlineVariant` = `hairline`.
- −1 at the bottom of the count screen (`tasks.md` 8.2) sat where the thumb counts without looking, so an accidental −1 was likely. Decided by the founder on 2026-11-30: −1 moves to the top right, above the counting area; only "total" stays at the bottom (`tasks.md` 8.3).
- Task frequencies and everyday products are assumed: check them with five people (`ui-rules`, `user-test.md`).

## Out of scope

The ring's own light and vibration (`docs/SPEC.md`); the hidden developer mode.
