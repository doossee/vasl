# Tasks

Each group is one GitHub issue and one pull request; groups 6 and 7 start with a separate contract pull request that says `Part of #N`. Interfaces, palette and strings: `design.md`. Behavior: `specs/`. Tests come first in every group: write the test, watch it fail, then implement. Tick a box in the same pull request that does the work.

## 1. Environment, scaffold and CI (#1, backend: sisharpchi)

- [x] 1.1 Install Flutter 3.50.1 stable, JDK 17, Android SDK platform 36, NDK 28.2.13676358; `flutter doctor` shows check marks for Flutter and the Android toolchain
- [x] 1.2 Run `flutter create --org uz.vasl --project-name vasl --platforms android,ios app`; set the application ID and bundle ID to `uz.vasl.app`; add the dependencies from design.md Decision 1; `flutter pub get` succeeds (record any version change in the pull request)
- [x] 1.3 Create the folders from `docs/architecture.md` and `test/architecture_test.dart`, which enforces the design.md table "Layer rules"; verify by adding one forbidden import per layer locally and watching the test fail
- [x] 1.4 Add `analysis_options.yaml` from design.md; `flutter analyze` prints `No issues found!`
- [x] 1.5 Write the test `app starts` (pumps `VaslApp`, finds the text `vasl`), watch it fail, add `VaslApp` in `lib/app.dart`, `clockProvider` in `lib/config/dependencies.dart` and `FakeClock` in `testing/fakes/`; `flutter test` passes
- [x] 1.6 Add `.github/workflows/ci.yml` with jobs `app`, `firmware`, `specs` from design.md; the pull request shows three green checks
- [ ] 1.7 Write `app/README.md`: how to run the app, run tests, regenerate code; another developer follows it on a clean clone

## 2. Theme (#2, frontend: NodirbekXaydarov)

- [x] 2.1 Ask the founder in the issue for consent to add the Amiri 1.003 font (github.com/aliftype/amiri, OFL, about 1 MB); if yes, add `assets/fonts/Amiri-Regular.ttf` and `assets/fonts/OFL.txt`; if no, `arabicFontFamily` is null and the system font is used
- [x] 2.2 Tests in `test/ui/core/theme/vasl_theme_test.dart`: each theme's colors equal the design.md palette; the `ColorScheme` follows the design.md mapping; `contrastRatio(text, background)`, `contrastRatio(muted, background)`, `contrastRatio(accent, background)` and `contrastRatio(error, background)` are ≥ 4.5 in both themes; `cardTheme.elevation == 0`; the `TextTheme` follows the design.md type table (for example `bodyLarge` is 16 with line height 24, `displayLarge` is 96, weight 300, with tabular figures) and no slot is below 14; buttons have a `StadiumBorder`; they fail first
- [x] 2.3 Add `material_ui: 1.11.1` to `pubspec.yaml` (design.md Decision 14); add the Decision 14 entries of the layer table to `test/architecture_test.dart` and watch the test fail on a temporary `package:flutter/material.dart` import in `lib/app.dart`
- [x] 2.4 Replace the temporary `VaslColors` from task 1 with the design.md one; add `vasl_tokens.dart`; implement `vaslTheme` (design.md "Design tokens"), `arabicStyle` and `contrastRatio`; make `VaslApp` a `MaterialApp` from `material_ui` with `theme` and `darkTheme` from `vaslTheme` and the Decision 14 delegates; `flutter test` passes and `flutter analyze` prints `No issues found!`
- [ ] 2.5 Dark `muted` becomes `#B4B2A9` (founder's decision 2026-12-01; design.md Palette; specs `app-settings`, "Contrast"): change the expected value in `vasl_theme_test.dart` first and watch it fail, then `VaslColors`; `flutter test` passes

## 3. Languages and settings (#3, frontend: NodirbekXaydarov)

- [x] 3.1 Tests: `resolveLocale(null, [Locale('uz','UZ')])` → `uz`; device `uz-Cyrl` → `uz_Cyrl`; `ru_UZ` → `ru`; `tr` → `en`; a chosen language wins over the device; settings are the same after the provider is recreated on the same storage; all four ARB files have the same keys; they fail first
- [x] 3.2 Add the design.md strings to the four ARB files from task 1 (keep `appName`); add `SettingsRepository` and its shared_preferences implementation, `AppSettings`, `appSettingsProvider`, `resolveLocale`, `localeTag`, and `settingsRepositoryProvider`; `VaslApp` takes `themeMode` and `locale` from `appSettingsProvider`
- [x] 3.3 Settings screen: theme (system, light, dark) and language (phone language, then the four language names written in their own language); changing either changes the screen immediately; `flutter test test/ui/settings test/l10n` passes

## 4. Counting rules (#4, backend: sisharpchi)

- [x] 4.1 Tests in `test/domain/`: for `[33,33,34]`: `0` → stage 0, count 0; `32` → 0/32; `33` → stage 1, count 0; `66` → stage 2, count 0; `99` → 2/33; `100` → stage 2, count 34, `isComplete`; `101` and `-1` → `RangeError`. Events: `32` counted, `33` stageDone, `66` stageDone, `100` sequenceDone; single stage `[1]`, tap 1 → sequenceDone. They fail first
- [x] 4.2 Tests: `validatePhrase`: `''`, `'   '` → error; Arabic text and 200 characters → null. `validateTarget`: `'0'`, `'-5'`, `'100000'`, `'abc'`, `''` → error; `'1'`, `' 99999 '` → null. JSON round trip of every model gives an equal object
- [x] 4.3 Tests: `dayKey`; `rangeFor(week, Tuesday 2026-11-24)` → `('2026-11-23','2026-11-29')`; `rangeFor(month, 2026-11-24)` → `('2026-11-01','2026-11-30')`; February 2028 ends on `-29`; `day` → today twice
- [x] 4.4 Implement `lib/domain/models/`; `flutter test test/domain` passes

## 5. Ready-made zikrs with draft protection (#5, backend: sisharpchi)

- [x] 5.1 Tests: `after_prayer.targets == [33,33,34]`; `visibleCatalog(showDrafts: false)` contains no sequence with an unreviewed phrase; with `true` it contains all 3; every sequence has a name and every phrase a transliteration and a meaning for the 4 languages; they fail first
- [x] 5.2 Implement `zikrCatalog`: `after_prayer` = `سُبْحَانَ اللّٰهِ` 33, `الْحَمْدُ لِلّٰهِ` 33, `اللّٰهُ أَكْبَرُ` 34; separately `لَا إِلٰهَ إِلَّا اللّٰهُ` 100 and `أَسْتَغْفِرُ اللّٰهَ` 100; all `reviewed: false`; tests pass
- [x] 5.3 Write `docs/content/zikr-texts.md`: a table for the reviewer with Arabic, transliteration and meaning in 4 languages, source, who reviewed it and when

## 6. Database and repository (#6, backend: sisharpchi)

- [x] 6.1 Contract pull request (`Part of #6`): `ZikrRepository`, `ZikrSessionRow`, `zikrRepositoryProvider` (implementation may throw `UnimplementedError`), and `FakeZikrRepository` in `testing/fakes/`; merged first so task 7 and the frontend's tasks 9 and 10 can start
- [x] 6.2 Contract tests in `test/data/repositories/zikr_repository_contract.dart`, run against the drift implementation (database in a temporary file) and the fake: 7 taps → `total == 7`; close and reopen the database → `openSession()!.total == 7` (drift only); taps at 23:59:58 and 00:00:01 local → one in each day; `undoLastTap` removes from the second day; `undoLastTap` at 0 → `false`; ended session at 100 → `openSession()` is null; undo on it → `endedAt == null`, `total == 99`; `endSession` with no taps deletes the session; `dayTotals` returns only days with taps; deleting a custom zikr does not change a session in progress or the history. They fail first
- [x] 6.3 Implement `AppDatabase` (tables and column types from design.md, `schemaVersion` 1, `build.yaml` set up for `make-migrations`), `appDatabaseProvider` and `DriftZikrRepository`; run `dart run build_runner build`; contract tests pass for both implementations

## 7. Live count and vibration (#7, backend: sisharpchi)

- [x] 7.1 Contract pull request (`Part of #7`): `ZikrState`, `ZikrController` with the design.md methods (bodies may throw `UnimplementedError`), `zikrControllerProvider`, `ZikrHaptics`, `hapticsProvider`, and `FakeZikrController` and `FakeHaptics` in `testing/fakes/`; merged first so the frontend can start task 8
- [x] 7.2 Tests with `FakeClock`, `FakeHaptics` and `FakeZikrRepository`: 100 `tap` calls without waiting → after `idle()` the repository has 100; vibrations 97 × tap, 2 × stageDone, 1 × sequenceDone; the 100th tap ends the round (`openSession()` is null); 101st tap → new session, count 1, and `dayTotals` for today is 101; `restore()` in a new controller on the same repository → same number; the repository throws on the 5th tap → number 4, `saveFailed == true`, the next tap works; `undo` from stage 1, count 0 → stage 0, count 32; `undo` at 0 → nothing changes; `undo` after completion at 100 → 99, not complete; switching the sequence finishes the previous session and its taps stay in the history. They fail first
- [x] 7.3 Tests for `VibrationHaptics` through a mocked platform channel: `tap` → 40 ms; `stageDone` → 400 ms; `sequenceDone` → pattern `[0,150,120,150,120,150]`; a device without a vibration motor → no exception
- [x] 7.4 Implement; `flutter test test/ui/zikr/view_models test/data/services` passes

## 8. Count screen (#8, frontend: NodirbekXaydarov)

- [x] 8.1 Widget tests with `FakeZikrController`: touch → 1; 30 touches → 30; two fingers at once → +2; "−1" → decreases by 1 and adds nothing; after 33 touches the second stage's phrase and "0" are visible; the source line shows `sourceScreen`; `saveFailed` → the `saveFailed` text is visible; 320×568 screen with `textScaler` 2.0, a 200-character phrase, both themes → no overflow; the number's semantics label is `countOfTarget` ("12 of 33" in English). They fail first
- [x] 8.2 Implement per the mockup: name and source at the top; Arabic text right to left, transliteration, large number, "of N", stage bars; "total N" and "−1" at the bottom. Count with `Listener.onPointerDown` on `zikr-area`; the "−1" area is ≥ 48×48 and outside `zikr-area`; tests pass
- [ ] 8.3 Move "−1" to the top (founder's decision 2026-11-30; replaces "−1 at the bottom" in 8.2): the top row holds the name with the source under it on the left and "−1" on the right, above and outside `zikr-area`; "total N" stays alone at the bottom, inside `zikr-area`, so a touch on it counts; at least 16 dp between the bottom edge of `zikr-undo` and the top edge of `zikr-area` (`docs/design-profile.md`, `act.danger-gap`). Test first: the top edge of `zikr-area` is at least 16 dp below the bottom edge of `zikr-undo`; a tap on the "total N" text adds 1; the 8.1 tests still pass, including 320×568 at `textScaler` 2.0 with no overflow
- [ ] 8.4 Count screen details (founder's decisions after the design review of 2026-12-01; design.md Palette and Strings): the source line shows `Icons.smartphone_outlined` (`VaslSize.iconInline`, `muted`) before "screen" instead of the ring's oval, which stands for the ring only; at count 0 of a round the screen shows `countHint` in `muted` under the stage label; when the sequence is complete it shows `roundDone` in `text` (not accent) in the same place; that place has a fixed height, so the number does not move when a message appears. Test first: at 0 `countHint` is visible and after one touch it is gone; at 100 of 100 `roundDone` is visible; the number's top edge is at the same y at 99 and at 100; the 8.1 overflow test still passes

## 9. Zikr picker and custom zikr (#9, frontend: NodirbekXaydarov)

- [ ] 9.1 Tests with `FakeZikrRepository`: the list is `visibleCatalog` plus custom ones; empty phrase and target `0`, `100000`, `abc` → error text by the field, nothing saved; `Субханаллахи ва бихамдихи` / `100` → appears in the list and opens a count "of 100"; deleting a custom one asks for confirmation with `deleteCustomTitle`, and Cancel keeps it; rows show `nameFor` the current language; the open session is the first row with its current number. They fail first
- [ ] 9.2 Implement `ZikrPickerScreen`, `CustomZikrForm` and their view model; tests pass
- [ ] 9.3 Picker and form details (founder's decisions after the design review of 2026-12-01; specs `zikr-counting`, "Switching zikr keeps history"; design.md Strings): picking another zikr while a round is unfinished asks `finishRoundTitle` with `finishRound` and `cancel`; rows that open a zikr end with `Icons.chevron_right` (`muted`); 8 dp between a custom row and its delete button; "History" is an outlined button like "−1"; the form shows `targetHint` in `muted` between the "Target" label and its field; the target error starts with `Icons.error_outline` (`VaslSize.iconInline`) and the field's error border is 2 dp; `targetRange` reads "99 999". Test first: with "After prayer" open at 45, picking another zikr shows the question, Cancel keeps 45, Finish opens the other at 0 and today's total still includes 45; with the open round at 0 or complete there is no question; `targetHint` is visible above the target field; the error line has the icon

## 10. History (#10, frontend: NodirbekXaydarov)

- [ ] 10.1 Tests with `FakeZikrRepository` and a fake clock: day, week and month use `rangeFor`; days without zikr show 0; the total equals the sum of the days. They fail first
- [ ] 10.2 Implement `HistoryScreen` and its view model; tests pass

## 11. Home and tabs (#11, frontend: NodirbekXaydarov)

- [ ] 11.1 Tests with the real controller on `FakeZikrRepository`: exactly 3 tabs; after 5 touches on "Zikr", Home shows 5; with `FakeClock` at 23:59:59, set the clock to 00:00:01 and `pump(2 s)` → Home shows 0 without a restart; the ring line says "ring not connected"; changing theme and language in settings changes the screen immediately; on launch with an open session, Zikr shows its number; with no open session, Zikr shows the picker. They fail first
- [ ] 11.2 Implement `todayProvider` (design.md Decision 12), `HomeScreen`, `VaslTab`, `vaslTabs`, and wire them in `app.dart` and `main.dart`; `flutter test` (all) passes and `flutter analyze` is clean
- [ ] 11.3 No tabs on the count screen (founder's decision 2026-12-01; specs `app-shell`, "No tabs on the count screen"): while the Zikr tab shows `ZikrCountScreen`, the tab bar is hidden; a back arrow (Material's `BackButton`, at least 48 × 48 dp) sits at the left of the 8.3 top row, before the name; the arrow and the system back lead to `ZikrPickerScreen` with the tab bar, and the round stays open. Test first: with a round open at 21 the tab bar is not found and the back arrow is; pressing the arrow shows the picker with the tab bar and a first row at 21; opening that row shows 21 again; a simulated system back on the count screen shows the picker; at 320×568 with `textScaler` 2.0 the top row (back arrow, name with source, −1) does not overflow

## 12. Release build and phone check (#12, backend: sisharpchi)

- [ ] 12.1 Integration test `integration_test/count_survives_restart_test.dart` on an emulator or phone: 7 touches, tear down the app and its database, start again → 7; result pasted in the pull request
- [ ] 12.2 `flutter build apk --debug --dart-define=VASL_SHOW_DRAFTS=true` prints `✓ Built build/app/outputs/flutter-apk/app-debug.apk`; `flutter build ios --no-codesign` builds (on a Mac)
- [ ] 12.3 `flutter build apk --release`, then `apkanalyzer manifest permissions <apk>` shows no `android.permission.INTERNET`
- [ ] 12.4 `.github/workflows/release.yml`: on `release: published` with a tag `app-v*`, build the release APK signed with the key from repository secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) and upload it to that release; without the secrets it fails with a message naming them
- [ ] 12.5 Write `docs/testing/plan-1-phone-check.md` for the founder, one step at a time with the expected screen: install; 33 touches and vibration; close from recent apps and open → same number; reboot → same number; change language and theme; note phone model and Android version
- [ ] 12.6 Send the debug APK to the founder; he posts the result in the issue and closes it (the pull request says `Part of #12`); whatever is found becomes new issues before the next change

## Workflow follow-up

- After every group is merged, the founder archives the change: `openspec archive add-zikr-foundation`.
- After task 1 is merged, the founder adds the checks `app`, `firmware`, `specs` as required in the `master` ruleset.
