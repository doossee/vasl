# app-shell

## Purpose

The frame of the app: its tabs, the home screen, and guarantees that hold everywhere in the app, such as working without a network.

## ADDED Requirements

### Requirement: Only finished tabs
The app SHALL show only tabs whose features are finished. After this change the tabs are Home, Zikr and Settings.

#### Scenario: Tabs on first launch
- **WHEN** the person opens the app
- **THEN** exactly three tabs are shown: Home, Zikr, Settings

### Requirement: Today's total on Home
The home screen SHALL show today's zikr total, update it as the person counts, and start again from 0 at local midnight without a restart.

#### Scenario: Counting updates Home
- **WHEN** the person makes 5 touches on the Zikr tab and returns to Home
- **THEN** Home shows 5

#### Scenario: Midnight
- **WHEN** Home shows 5 and the local time passes midnight
- **THEN** Home shows 0 without restarting the app

### Requirement: Ring status line
The home screen SHALL show the ring status; until the ring layer exists it MUST read "ring not connected".

#### Scenario: No ring
- **WHEN** the person opens Home
- **THEN** the ring line reads "ring not connected"

### Requirement: Resume the open round
On launch, if a round is open, the Zikr tab SHALL show it with its current number.

#### Scenario: Launch with an open round
- **WHEN** a round is open at 21 and the person launches the app and opens Zikr
- **THEN** that round is shown at 21

### Requirement: No network
The app MUST NOT use the network. The Android release build MUST NOT request the INTERNET permission.

#### Scenario: Release manifest
- **WHEN** the release APK's permissions are listed
- **THEN** `android.permission.INTERNET` is not among them
