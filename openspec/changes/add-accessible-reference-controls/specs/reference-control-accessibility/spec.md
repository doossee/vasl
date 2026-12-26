## ADDED Requirements

### Requirement: Reference actions have localized labels

Fasting, pause, calendar and prayer alert actions SHALL expose meaningful localized labels and button semantics in `en`, `ru`, `uz` and `uz_Cyrl`.

#### Scenario: Label the reference actions

- **WHEN** the approved screens render in each language
- **THEN** the calendar, prayer alert, prayer journal date arrows, pause and fasting actions are announced with their localized labels
- **AND** icon-only controls are announced as buttons

### Requirement: Predictable focus order and date navigation

Keyboard and screen-reader focus SHALL follow the visible order of the Prayer screen actions, and previous/next date controls SHALL move between days and return to today.

#### Scenario: Tab through Prayer actions

- **WHEN** focus starts on the Fajr alarm action in the Prayer tab and the person presses Tab
- **THEN** focus moves to Prayer reminders and then Prayer journal

#### Scenario: Navigate dates

- **WHEN** the person opens Prayer journal on 2026-12-07 and taps the previous-day action
- **THEN** the screen shows 2026-12-06, and next-day returns to 2026-12-07

### Requirement: Focus returns after dismissing a sheet or dialog

Dismissing the planner quick-add sheet or the prayer mark dialog SHALL return focus to the control that opened it.

#### Scenario: Dismiss the planner quick-add sheet

- **WHEN** a person opens quick add for Maghrib and cancels the sheet
- **THEN** focus returns to the Maghrib quick-add button

#### Scenario: Dismiss the prayer mark dialog

- **WHEN** a person selects Missed for yesterday's Fajr in the prayer journal
- **THEN** the mark is saved and focus returns to the Fajr row

### Requirement: Large text and themes keep the controls usable

The reference screens SHALL render without overflow in both themes at 320 x 568 dp with text scale 2.0 in all four locales.

#### Scenario: Render at small size and large text

- **WHEN** Home and Prayer render in each locale and theme at 320 x 568 dp with text scale 2.0
- **THEN** the labeled controls remain visible and no layout overflow occurs
