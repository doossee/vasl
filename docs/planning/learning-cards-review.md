# Learning cards review

Issue [#40](https://github.com/doossee/vasl/issues/40) · Evidence checked 27 December 2026

This review inventories the three learning-card concepts named by the reference listings — Quran themes, Sunnah reminders and Arabic learning cards — separately from Mindful's reading journal. No learning-card screen, sample content, attribution or review record was reachable on the reference Android phone, so this document records what is known and what the founder must decide before any implementation.

## Sources checked

| Source | What it establishes | Limits |
|---|---|---|
| Reference phone walkthrough, 27–28 December 2026 | Pillars 3.0.20 (194) and Mindful 1.0.3 (12) on Android 13. Full screen-by-screen evidence is in [`docs/testing/reference-device-walkthrough.md`](../testing/reference-device-walkthrough.md); the relevant sanitised screenshots are on branch `evidence/70-reference-walkthrough`. | No learning-card route was exposed in either installed app or account. Pillars Tracker page 4 shows one Quran verse; Mindful Inbox and Search are placeholders. |
| Mindful App Store listing, version 1.0.3 | The feature list includes **“Quran themes, Sunnah reminders, and Arabic learning cards”** and describes the app as a prayer-anchored day planner with habits and balance stats. [App Store](https://apps.apple.com/za/app/mindful-so/id6787871842) | Marketing copy only. No card list, sample, navigation, author, source, translation or review statement is published. The listing's Information section says **Languages: English**, while “What's New” says **Added Uzbek Language**. |
| Mindful Google Play listing | Repeats the same feature line in the About section. The first four store-screenshot variants show Today, Habits, Statistics and the Books reading journal. [Google Play](https://play.google.com/store/apps/details?id=com.mindful.so) | Listing updated 27 December 2026; screenshots show no learning-card screen. Store metadata is not evidence of an Android feature being available in this installed build/account. |
| Installed Mindful 1.0.3 build | Sidebar has **Search, Today, Diary, Books, Inbox**, Private pages and Settings. **Search** and **Inbox** show **Coming in a later update**. **Books** is the reading journal: empty state and **Add a book** (title, total pages, label Islam / Dunya / Fiction). | No Learning/Cards tab, card browser, card review, notification, bookmark, language switch or content attribution was visible. Account/profile state redacted in evidence. |

## Separate inventories

| Concept | Public claim | Observed on device | Navigation | Attribution and language | Status / decision |
|---|---|---|---|---|---|
| **Quran themes** | Named in the Mindful store feature line. [App Store](https://apps.apple.com/za/app/mindful-so/id6787871842) · [Google Play](https://play.google.com/store/apps/details?id=com.mindful.so) | No Quran-theme browser, theme list, reflections or reading plan was reachable. Pillars Tracker page 4 shows Quran 40:60 with Arabic, an English rendering and the citation; that is a single tracker verse, not a learning-card experience. | No entry point in either installed app. Mindful Books is the reading journal, not themes. | No translator, mushaf edition, language set or review statement was shown for Mindful learning content. The observed Pillars verse carries only the citation in the UI. | Unverified. Treat as a separate possible content product, not as part of the approved reading journal. |
| **Sunnah reminders** | Named in the same Mindful store feature line. | No Sunnah reminder list, reminder setup, notification permission prompt, sample reminder or schedule was visible. Mindful Settings exposed appearance, city, server and sign-out, but no reminder list in this build/account. | No entry point. | No hadith source, grading, narrator, translation, frequency or review statement was shown. | Unverified and potentially sensitive: daily religious reminders need sourced, graded content and a named review process before release. |
| **Arabic learning cards** | Named in the same Mindful store feature line. | No card deck, Arabic lesson, vocabulary/letter exercise, audio or progress screen was visible. Mindful Inbox is a placeholder. | No entry point. | No Arabic text, transliteration, translation, audio, author, pedagogical level or language coverage was shown. | Unverified. The public listing does not distinguish this from Quran themes or Sunnah reminders. |

## What the installed app actually exposes

- **Mindful Books** is a reading journal, already covered by Vasl drafts 10.1 (start a reading journal) and 10.2 (record reading progress) and implemented in #67/#68. Its first-use form asks only for title, total pages and a label. It is not a learning-card store and should not be used as evidence that learning cards exist.
- **Mindful Search / Inbox** show **Coming in a later update** in the installed 1.0.3 build. Either a navigation surface for future content was not implemented on Android or the feature is gated/server-enabled. The public listing's feature line alone cannot tell which.
- **Pillars Tracker page 4** shows a cited Quran verse alongside weekly trends, prayer trends and fasting tally. This is a tracker carousel page, not a separate Quran-theme or learning-card product. Its citation (Quran 40:60) is the only content attribution observed on the reference phone.
- **Pillars Settings** exposes language, themes, FAQs, newsletter and other settings but no learning-content entry. Mindful language support is described inconsistently between the App Store Information section (English) and release note (Uzbek).

## Existing Vasl constraints

- The approved app design keeps v1 offline and minimal, with no account/cloud. The [backlog decision](../superpowers/specs/2026-11-23-vasl-app-design.md) says learning cards are built through their own OpenSpec change approved by the founder; worship features are never behind a paywall.
- Vasl currently supports Uzbek Latin, Uzbek Cyrillic, Russian and English, and its design profile requires Arabic text to be shown right-to-left. Any Arabic learning content would need all four locales, RTL handling and a font decision (Amiri is existing for Arabic zikr text).
- The design already requires zikr drafts to be reviewed before distribution. The same principle applies to Quran themes, Sunnah reminders and Arabic study content: source, translation, grading and religious review must be approved before users see them. No such review evidence exists for the reference feature line.

## Evidence references

- Device walkthrough and coverage limits: [`docs/testing/reference-device-walkthrough.md`](../testing/reference-device-walkthrough.md)
- Sanitised screenshots on `evidence/70-reference-walkthrough`: `70-mindful-sidebar.png`, `70-mindful-inbox.png`, `70-mindful-search.png`, `70-mindful-books-empty.png`, `70-mindful-add-book.png`, `70-pillars-tracker.png`, `70-pillars-tracker-verse.png`
- Earlier 6 December audit: [`docs/planning/reference-app-backlog.md`](reference-app-backlog.md) (Learning and personal preferences, item 8.1; Coverage limits)

## Unresolved decisions and recommended next action

1. **Which concept, if any, is in scope?** Decide separately on Quran themes, Sunnah reminders and Arabic learning cards. They have different content sources, review needs and user value; the store feature line does not define them.
2. **Access or defer.** Obtain a reference build/account or public demo that actually exposes the learning cards, or explicitly confirm they are out of scope for Vasl. Do not invent navigation, content or behaviour from store copy.
3. **Content governance before implementation.** If approved, require for each concept: named content owner, approved source and edition, translation and language coverage, attribution shown in the UI, religious-review sign-off, and an update/correction process. Sunnah reminders additionally need hadith grading/source references.
4. **Platform and notification scope.** Any reminder behaviour needs an approved notification/permission design and an iPhone **then test** check; no Android learning-card/reminder surface was verified here.
5. **Keep reading separate.** Continue to treat Mindful Books as the reading journal (drafts 10.1–10.2) and do not fold learning cards into it without a founder decision.

**Recommended next action:** the founder reviews the three concepts separately and either defers them (no code change) or approves a dedicated OpenSpec change with a content owner, source list and religious reviewer. Until then, implement only the already approved drafts and keep worship learning content out of scope.
