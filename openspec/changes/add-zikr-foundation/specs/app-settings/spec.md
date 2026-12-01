# app-settings

## Purpose

How the app looks and speaks: dark and light themes in the Vasl palette and four interface languages, chosen by the person and kept between launches.

## ADDED Requirements

### Requirement: Themes
The person SHALL be able to choose System, Light or Dark. Each theme MUST use the Vasl palette (dark background #0B0B0B, text #F1EFE8, accent #5DCAA5; light background #F7F5F0, text #2C2C2A, accent #0F6E56), and text, muted text and accent MUST each have a contrast ratio of at least 4.5 against the background.

#### Scenario: Choosing Light
- **WHEN** the person chooses Light in Settings
- **THEN** the whole app switches to the light palette at once

#### Scenario: Contrast
- **WHEN** the muted color #B4B2A9 is drawn on the dark background #0B0B0B
- **THEN** the contrast ratio is at least 4.5

### Requirement: Interface languages
The app SHALL be available in Uzbek (Latin), Uzbek (Cyrillic), Russian and English. Without a choice, it SHALL follow the phone's language and fall back to English for any other language. A language chosen in Settings MUST win over the phone's language.

#### Scenario: Uzbek phone
- **WHEN** no language is chosen and the phone language is uz-UZ
- **THEN** the app is in Uzbek (Latin)

#### Scenario: Cyrillic Uzbek phone
- **WHEN** no language is chosen and the phone language is uz-Cyrl
- **THEN** the app is in Uzbek (Cyrillic)

#### Scenario: Russian in Uzbekistan
- **WHEN** no language is chosen and the phone language is ru-UZ
- **THEN** the app is in Russian

#### Scenario: Unsupported language
- **WHEN** no language is chosen and the phone language is Turkish
- **THEN** the app is in English

#### Scenario: Choice wins
- **WHEN** the phone is in Russian and the person chooses English
- **THEN** the app is in English

### Requirement: Settings persist and apply at once
A change of theme or language SHALL apply immediately and MUST be the same after the app restarts.

#### Scenario: Restart keeps the choice
- **WHEN** the person chooses Dark and Russian and restarts the app
- **THEN** the app opens dark and in Russian

### Requirement: Every string in every language
Every interface string SHALL exist in all four languages.

#### Scenario: Missing translation
- **WHEN** a string exists in English but not in Uzbek (Cyrillic)
- **THEN** the language completeness test fails
