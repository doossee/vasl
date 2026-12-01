# zikr-counting

## Purpose

Counting zikr in stages and sequences, with vibration and −1, so that a count is never lost or reset by itself. Taps come from the screen now and from the ring later.

## ADDED Requirements

### Requirement: Count every touch
The app SHALL add exactly one to the count for every touch that lands on the counting area, including several fingers touching at the same moment. The −1 control MUST NOT count as a touch, and it SHALL sit at the top of the count screen, above the counting area, away from the thumb that counts at the bottom.

#### Scenario: Thirty touches
- **WHEN** the person touches the counting area 30 times
- **THEN** the count is 30

#### Scenario: Two fingers at once
- **WHEN** two fingers touch the counting area at the same moment
- **THEN** the count increases by 2

#### Scenario: Pressing −1
- **WHEN** the person presses −1 at count 5
- **THEN** the count is 4 and no touch is added

#### Scenario: −1 is out of the thumb's way
- **WHEN** the count screen is shown
- **THEN** −1 is at the top right, above the counting area, and only "total" is at the bottom

### Requirement: Stages of a sequence
The app SHALL show the current stage's phrase, the count within the stage and the stage target, derived from the total and the stage targets. A sequence is complete when the total equals the sum of its targets.

#### Scenario: Inside the first stage
- **WHEN** the sequence has targets 33, 33, 34 and the total is 32
- **THEN** the first stage's phrase is shown with 32 of 33

#### Scenario: Next stage begins
- **WHEN** the total reaches 33 in that sequence
- **THEN** the second stage's phrase is shown with 0 of 33

#### Scenario: Sequence complete
- **WHEN** the total reaches 100 in that sequence
- **THEN** the third stage shows 34 of 34 and the sequence is complete

### Requirement: Vibration feedback
The app SHALL vibrate for 40 ms on every counted touch, for 400 ms when a stage ends, and three times for 150 ms with 120 ms pauses when the sequence ends (SPEC §3.1). Counting MUST continue without errors on a device without a vibration motor.

#### Scenario: Full after-prayer sequence
- **WHEN** the person completes the 33, 33, 34 sequence with 100 touches
- **THEN** there are 97 tap vibrations, 2 stage-end vibrations and 1 sequence-end vibration

#### Scenario: No vibration motor
- **WHEN** the device has no vibration motor and the person touches the counting area
- **THEN** the count increases and no error is shown

### Requirement: New round after completion
After a sequence is complete, the next touch SHALL start a new round of the same sequence.

#### Scenario: Touch after completion
- **WHEN** the sequence is complete at 100 and the person touches again
- **THEN** a new round starts with count 1 and the finished round stays in the history

### Requirement: The count never resets by itself
Every counted touch SHALL be saved immediately (SPEC §9a R1). The count MUST be the same after the app is closed, killed by the system, or the phone is rebooted.

#### Scenario: App killed mid-zikr
- **WHEN** the person has counted 7 and the system kills the app, then the person opens it again
- **THEN** the same sequence is open with count 7

#### Scenario: Fast touches
- **WHEN** the person makes 100 touches as fast as possible
- **THEN** all 100 are saved

### Requirement: Save failure is visible
If saving a touch fails, the app SHALL show the last saved number and a message asking to check free space. The next touch SHALL be counted normally once saving works again.

#### Scenario: Storage fails on the fifth touch
- **WHEN** saving fails on the fifth touch
- **THEN** the number shows 4 and the message "Couldn't save the count. Check free space." is visible
- **AND WHEN** the next touch is saved successfully
- **THEN** the number shows 5

### Requirement: Undo the last touch
The person SHALL be able to remove the last counted touch of the current round with −1. At count 0, −1 MUST do nothing. Undo on a complete sequence reopens it.

#### Scenario: Undo across a stage boundary
- **WHEN** the second stage shows 0 of 33 and the person presses −1
- **THEN** the first stage shows 32 of 33

#### Scenario: Undo after completion
- **WHEN** the sequence is complete at 100 and the person presses −1
- **THEN** the count is 99 and the sequence is no longer complete

#### Scenario: Undo at zero
- **WHEN** the count is 0 and the person presses −1
- **THEN** nothing changes

### Requirement: Touches belong to their day
Every touch SHALL belong to the local calendar day on which it was made, and −1 SHALL remove a touch from the day it was made.

#### Scenario: Across midnight
- **WHEN** one touch is made at 23:59:58 and another at 00:00:01
- **THEN** each day has 1
- **AND WHEN** the person presses −1
- **THEN** the second day has 0 and the first day still has 1

### Requirement: Switching zikr keeps history
Starting a different sequence SHALL finish the current round; its touches MUST stay in the history. While the current round is unfinished (its count is above 0 and its sequence is not complete), the app SHALL first ask the person to confirm, naming the round and its place in it; if the person cancels, the round MUST stay open unchanged.

#### Scenario: Switch mid-round
- **WHEN** the person has 10 in one sequence, starts another and confirms
- **THEN** the new sequence starts at 0 and today's total still includes the 10

#### Scenario: Cancel the switch
- **WHEN** a round of "After prayer" is open at 45 (12 of 33 in the second stage) and the person picks another zikr
- **THEN** the app asks "Finish “After prayer” at 12 of 33?"
- **AND WHEN** the person cancels
- **THEN** "After prayer" stays open at 45

#### Scenario: Nothing to lose
- **WHEN** the open round is at 0 or its sequence is complete and the person picks another zikr
- **THEN** the other zikr opens at 0 without a question

### Requirement: Source of each touch
Every counted touch SHALL record its source, screen or ring, and the count screen SHALL show the current source.

#### Scenario: Screen touch
- **WHEN** the person counts by touching the screen
- **THEN** the count screen shows the source "screen"

### Requirement: Readable for everyone
The count screen SHALL announce the number to screen readers as "N of M" and MUST fit a 320×568 screen at text scale 2.0 with a 200-character phrase in both themes without clipped or overlapping text.

#### Scenario: Large text on a small screen
- **WHEN** the screen is 320×568, text scale is 2.0 and the phrase has 200 characters
- **THEN** all text is visible without overflow in the dark and light themes

#### Scenario: Screen reader
- **WHEN** a screen reader focuses the number in stage 1 at 12
- **THEN** it reads "12 of 33"
