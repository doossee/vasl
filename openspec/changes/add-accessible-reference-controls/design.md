# Reference control accessibility design

## Labels

Existing actions keep their localized text or tooltips and expose button semantics: calendar (`open-habits`, `open-planner-timeline`, `planner-browse-dates`, month arrows), prayer alert (`fajr-alarm`), prayer journal date arrows and pause, and fasting (`prayer-fasting`, `fasting-add`). `app/lib/ui/prayer/widgets/prayer_timetable_screen.dart` adds key `prayer-previous-date` to pair with `prayer-next-date`.

## Focus and date navigation

`app/lib/ui/prayer/widgets/prayer_journal_screen.dart` makes the prayer row stateful with a `FocusNode`; after its mark dialog closes, focus returns to that row before saving the mark. `app/lib/ui/habits/widgets/planner_timeline_screen.dart` adds `_QuickAddButton` with a `FocusNode`; it focuses the trigger before opening the quick-add bottom sheet and requests focus again after the sheet or editor returns.

Date controls remain labelled by `prayerPreviousDate`, `prayerNextDate`, `prayerJournalPreviousDay` and `prayerJournalNextDay`; previous/next moves between civil days and Today returns to the live day.

## Tests and verification

`app/test/ui/accessibility/reference_controls_test.dart` verifies localized labels in `en`, `ru`, `uz` and `uz_Cyrl`, tab focus order from the prayer alert action to the reminder and journal buttons, date navigation, focus return after dismissing the planner sheet and the prayer mark dialog, and small-screen/large-text rendering in both themes. `docs/testing/reference-controls-accessibility.md` records checks and screenshots.
