# Vasl, plan 1: app foundation and zikr — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The Vasl app on the founder's phone: zikr by touching the screen, sequences and custom zikr, −1, history, dark and light themes, 4 languages.

**Architecture:** Pure counting logic (`progressFor`) separate from storage. Each tap is a separate row in the database; totals and progress are computed from the rows, so the count cannot "reset". The tap source (`screen` / `ring`) exists from day one so that plan 2 connects the ring without reworking the screens.

**Tech Stack:** Flutter 3.50.1 (Dart 3.14.0), flutter_riverpod 3.5.0, drift 2.35.4 + drift_flutter 0.3.1, drift_dev 2.35.3, build_runner 2.17.1, shared_preferences 2.5.6, intl 0.20.3, vibration 3.2.1. Versions taken from pub.dev on 2026-11-24; Task 1 checks that they work together (`flutter pub get`); on a conflict, the nearest compatible version is taken and recorded here.

**Spec:** `docs/superpowers/specs/2026-11-23-vasl-app-design.md` (and `docs/SPEC.md` §3.1, §7, §9a)

## Roadmap (this file is plan 1 only)

| Plan | Result | Depends on |
|---|---|---|
| **1** | Foundation and zikr by touching the screen | — |
| 2 | Ring layer, virtual ring, "Taps" screen, developer mode | 1 |
| 3 | Prayer, notifications, prayer logging, Hijri date, qibla | 1 |
| 4 | Colmi R02: chip identification, measurements, reflashing, background counting | 2 and the ring in hand |
| 5 | Build signing, failure report, distribution to the founder's acquaintances | 1–3 |

For plan 3: the `adhan` package from the design has not been updated since 2023; choose a replacement (candidate `adhan_dart` 2.0.1) and check it against muslim.uz.

## Global Constraints

- App code lives in `app/`. Dart package name `vasl`, application ID `uz.vasl.app`.
- Platforms: Android (tested first) and iOS; the iOS build must compile.
- No network, account, analytics or ads. The INTERNET permission is absent from the Android release manifest.
- "The count never resets by itself" (SPEC 9a R1): every counted tap is written to the database immediately.
- Languages: `uz` (Latin), `uz_Cyrl`, `ru`, `en`. Phone language not in the list → `en`.
- Dark theme colors: background `#0B0B0B`, text `#F1EFE8`, muted `#888780`, line `#2C2C2A`, accent `#5DCAA5`. Light: `#F7F5F0`, `#2C2C2A`, `#5F5E5A`, `#D3D1C7`, `#0F6E56`.
- No filled cards; dividers are thin lines; one accent color.
- Vibration (SPEC §3.1): tap 40 ms; end of stage 400 ms; end of sequence 3 × 150 ms with 120 ms pauses.
- Religious texts are drafts: in the build for the founder's acquaintances, unreviewed texts are not shown.
- Only finished tabs are shown: in plan 1 these are Home, Zikr, Settings.
- Any download and installation only after the founder's separate consent (file, source, size).
- Commit messages in English, with the trailer `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. The app is killed by the system mid-zikr → on launch it continues from the same number (Task 6, Task 7).
2. Fast touches and a two-finger touch → each touch is counted exactly once (Task 8).
3. Zikr across midnight → a tap belongs to the day it was made, −1 removes it from that same day, "today" updates by itself (Task 6, Task 11).
4. Write to disk failed → the number on screen goes back to the saved one, the person sees a message (Task 7).
5. Custom phrase: empty, whitespace only, Arabic, 200 characters; target 0, 100000, not a number; large system font 2.0 → a clear error or tidy wrapping, no crashes (Task 8, Task 9).

## File structure

```
app/lib/main.dart, app.dart            launch, MaterialApp, tab shell
app/lib/theme/vasl_theme.dart          colors and ThemeData
app/lib/settings/app_settings.dart     theme and language, storage
app/lib/settings/settings_screen.dart
app/lib/l10n/app_{en,ru,uz,uz_Cyrl}.arb
app/lib/zikr/zikr_models.dart          phrase, stage, sequence, progressFor
app/lib/zikr/zikr_catalog.dart         ready-made zikrs (drafts)
app/lib/zikr/zikr_database.dart        drift tables
app/lib/zikr/zikr_repository.dart      the only entry point to the database
app/lib/zikr/zikr_controller.dart      live count
app/lib/zikr/zikr_haptics.dart
app/lib/zikr/zikr_{count,picker,history}_screen.dart, custom_zikr_form.dart
app/lib/home/home_screen.dart
app/test/…                             mirrors lib/
```

---

### Task 1: Environment, repository, empty app

**Files:** Create: `app/` (via `flutter create`), `app/test/app_smoke_test.dart`; Modify: `.gitignore`

**Interfaces:** Produces: `class VaslApp extends StatelessWidget` in `app/lib/app.dart`

- [ ] **Step 1: Founder's consent to install.** Flutter 3.50.1 arm64 (storage.googleapis.com, 2.1 GB archive); JDK 17 and Android command-line tools via Homebrew (state the size before installing). The Android SDK licenses (`flutter doctor --android-licenses`) are accepted **by the founder himself**.
- [ ] **Step 2: Check the environment.** Run: `flutter doctor` — Expected: check marks for Flutter and Android toolchain.
- [ ] **Step 3: Repository.** If the founder already has a private repository on GitHub, work in its clone; otherwise `git init` locally, without a remote. Add `app/build/`, `app/.dart_tool/`, `*.jks`, `key.properties`, `.claude/settings.local.json` to `.gitignore`. The first commit is the current documents.
- [ ] **Step 4: Create the project.** Run: `flutter create --org uz.vasl --project-name vasl --platforms android,ios app`, then change the applicationId and bundle id to `uz.vasl.app`. Add the dependencies from Tech Stack.
- [ ] **Step 5: Test.**

```dart
testWidgets('app starts', (t) async {
  await t.pumpWidget(const VaslApp());
  expect(find.text('vasl'), findsOneWidget);
});
```

- [ ] **Step 6:** `cd app && flutter test` — FAIL first, PASS after `VaslApp` is implemented; `flutter analyze` — `No issues found!`
- [ ] **Step 7: Commit** `feat: scaffold vasl flutter app`

### Task 2: Theme

**Files:** Create: `app/lib/theme/vasl_theme.dart`; Test: `app/test/theme/vasl_theme_test.dart`

**Interfaces:** Produces: `class VaslColors extends ThemeExtension<VaslColors> { Color background, text, muted, hairline, accent; }`, `ThemeData vaslTheme(Brightness b)`, `double contrastRatio(Color a, Color b)`, `const arabicFontFamily = 'Amiri'`

- [ ] **Step 1: Consent for the font** Amiri 1.003 (github.com/aliftype/amiri, 1 MB, OFL license). `Amiri-Regular.ttf` and the license file go into the project. If declined, `arabicFontFamily` is not set and the system font is used.
- [ ] **Step 2: Tests.** For each theme: colors equal the values from Global Constraints; `contrastRatio(text, background)`, `contrastRatio(muted, background)` and `contrastRatio(accent, background)` ≥ 4.5; `cardTheme.elevation == 0`.
- [ ] **Step 3:** Run `flutter test test/theme` — FAIL → implementation → PASS
- [ ] **Step 4: Commit** `feat: add dark and light themes`

### Task 3: Languages and settings

**Files:** Create: `app/l10n.yaml`, four ARB files, `settings/app_settings.dart`, `settings/settings_screen.dart`; Test: `app/test/settings/app_settings_test.dart`, `app/test/l10n/arb_keys_test.dart`

**Interfaces:** Produces: `class AppSettings { final ThemeMode themeMode; final Locale? locale; }`, `final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>` with `setThemeMode(ThemeMode)`, `setLocale(Locale?)`; `Locale resolveLocale(Locale? chosen, List<Locale> device)`; `String localeTag(Locale)` → `'uz' | 'uz_Cyrl' | 'ru' | 'en'`

Strings (draft, the founder checks the Uzbek):

| Key | ru | uz | uz_Cyrl | en |
|---|---|---|---|---|
| tabHome | Главная | Bosh sahifa | Бош саҳифа | Home |
| tabZikr | Зикр | Zikr | Зикр | Zikr |
| tabSettings | Настройки | Sozlamalar | Созламалар | Settings |
| zikrToday | зикр сегодня | bugungi zikr | бугунги зикр | zikr today |
| ringNotConnected | кольцо не подключено | uzuk ulanmagan | узук уланмаган | ring not connected |
| ofTarget | из {n} | {n} dan | {n} дан | of {n} |
| totalCount | всего {n} | jami {n} | жами {n} | total {n} |
| sourceScreen | экран | ekran | экран | screen |
| customZikr | Свой зикр | O‘z zikrim | Ўз зикрим | Custom zikr |
| phrase | Фраза | Ibora | Ибора | Phrase |
| target | Цель | Maqsad | Мақсад | Target |
| phraseRequired | Введите фразу | Iborani kiriting | Иборани киритинг | Enter a phrase |
| targetRange | Число от 1 до 99999 | 1 dan 99999 gacha son | 1 дан 99999 гача сон | A number from 1 to 99999 |
| save | Сохранить | Saqlash | Сақлаш | Save |
| history | История | Tarix | Тарих | History |
| day / week / month | День / Неделя / Месяц | Kun / Hafta / Oy | Кун / Ҳафта / Ой | Day / Week / Month |
| saveFailed | Не удалось сохранить счёт. Проверьте свободное место. | Hisob saqlanmadi. Bo‘sh joyni tekshiring. | Ҳисоб сақланмади. Бўш жойни текширинг. | Couldn't save the count. Check free space. |
| theme | Тема | Mavzu | Мавзу | Theme |
| themeSystem / Light / Dark | Системная / Светлая / Тёмная | Tizim / Yorug‘ / Tungi | Тизим / Ёруғ / Тунги | System / Light / Dark |
| language | Язык | Til | Тил | Language |
| afterPrayer | После намаза | Namozdan keyin | Намоздан кейин | After prayer |
| undo | −1 | −1 | −1 | −1 |

- [ ] **Step 1: Tests.** `resolveLocale(null, [Locale('uz','UZ')])` → `uz`; device `uz-Cyrl` → `uz_Cyrl`; `ru_UZ` → `ru`; `tr` → `en`; the chosen language takes priority over the device. Settings are the same after the provider is recreated. All ARB files have the same set of keys.
- [ ] **Step 2:** FAIL → implementation → `flutter test test/settings test/l10n` PASS
- [ ] **Step 3: Commit** `feat: add localization and settings`

### Task 4: Counting logic

**Files:** Create: `app/lib/zikr/zikr_models.dart`; Test: `app/test/zikr/zikr_models_test.dart`

**Interfaces:** Produces:

```dart
enum ZikrSource { screen, ring }
enum ZikrTapEvent { counted, stageDone, sequenceDone }
class ZikrPhrase { final String id; final String? arabic; final Map<String,String> translit, meaning; final bool reviewed;
  String translitFor(String localeTag); }        // key '*' = for all languages
class ZikrStage { final ZikrPhrase phrase; final int target; }
class ZikrSequence { final String id; final List<ZikrStage> stages; List<int> get targets; int get sum; }
class ZikrProgress { final int stageIndex, countInStage, stageTarget, total; final bool isComplete; }
ZikrProgress progressFor(List<int> targets, int total);
ZikrTapEvent eventForTap(List<int> targets, int newTotal);
String? validatePhrase(String raw);              // null = ok, otherwise key 'phraseRequired'
String? validateTarget(String raw);              // null = ok, otherwise key 'targetRange'
String dayKey(DateTime local);                   // 'YYYY-MM-DD'
```

All classes support `toJson` / `fromJson`.

- [ ] **Step 1: Tests.** For `[33,33,34]`: `0` → stage 0, count 0; `32` → 0/32; `33` → stage 1, count 0; `66` → stage 2, count 0; `99` → 2/33; `100` → stage 2, count 34, `isComplete`; `101` and `-1` → `RangeError`. Events: `32` counted, `33` stageDone, `66` stageDone, `100` sequenceDone. Single-stage target `[1]`, tap 1 → sequenceDone. `validatePhrase`: `''`, `'   '` → error; Arabic text and 200 characters → null. `validateTarget`: `'0'`, `'-5'`, `'100000'`, `'abc'`, `''` → error; `'1'`, `' 99999 '` → null. A JSON round trip gives an equal object.
- [ ] **Step 2:** FAIL → implementation → PASS
- [ ] **Step 3: Commit** `feat: add zikr counting logic`

### Task 5: Ready-made zikrs with draft protection

**Files:** Create: `app/lib/zikr/zikr_catalog.dart`, `docs/content/zikr-texts.md`; Test: `app/test/zikr/zikr_catalog_test.dart`

**Interfaces:** Consumes: Task 4. Produces: `const List<ZikrSequence> zikrCatalog`; `List<ZikrSequence> visibleCatalog({required bool showDrafts})`; `const showDrafts = bool.fromEnvironment('VASL_SHOW_DRAFTS')`

Contents: `after_prayer` = `سُبْحَانَ اللّٰهِ` 33, `الْحَمْدُ لِلّٰهِ` 33, `اللّٰهُ أَكْبَرُ` 34; separately `لَا إِلٰهَ إِلَّا اللّٰهُ` 100; `أَسْتَغْفِرُ اللّٰهَ` 100. All `reviewed: false`. `docs/content/zikr-texts.md` is a table for the reviewer: Arabic, transliteration and meaning in 4 languages, source, who reviewed it and when.

- [ ] **Step 1: Tests.** `after_prayer.targets == [33,33,34]`; `visibleCatalog(showDrafts: false)` contains no sequence with an unreviewed phrase; with `true` it contains all 3; every phrase has a transliteration and a meaning for 4 languages.
- [ ] **Step 2:** FAIL → implementation → PASS
- [ ] **Step 3: Commit** `feat: add draft zikr catalog`

### Task 6: Database and repository

**Files:** Create: `zikr_database.dart`, `zikr_repository.dart`; Test: `app/test/zikr/zikr_repository_test.dart`

**Interfaces:** Produces:

```dart
// tables:  zikr_sessions(id, sequence_id, sequence_json, started_at, ended_at?)
//          zikr_taps(id, session_id, at_utc_ms, day, source)   custom_sequences(id, json)
class ZikrSessionRow { final int id; final ZikrSequence sequence; final int total; final DateTime? endedAt; }
class ZikrRepository {
  Future<ZikrSessionRow?> openSession();
  Future<ZikrSessionRow> startSession(ZikrSequence s, DateTime now);
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source);
  Future<bool> undoLastTap(int sessionId);          // reopens a finished session
  Future<void> endSession(int sessionId, DateTime now); // an empty session is deleted
  Future<ZikrSessionRow> session(int id);
  Stream<int> watchDayTotal(String day);
  Future<Map<String,int>> dayTotals(String fromDay, String toDay);
  Future<void> saveCustom(ZikrSequence s); Future<List<ZikrSequence>> customSequences(); Future<void> deleteCustom(String id);
}
```

A session stores a snapshot of the sequence: editing a custom zikr does not change a count already in progress. `counts[]` from SPEC is computed via `progressFor` and is not stored separately.

- [ ] **Step 1: Tests** (database in a file in a temporary folder). 7 taps → `total == 7`; **close the database, open it again** → `openSession()!.total == 7`. Taps at 23:59:58 and 00:00:01 → one in each day; `undoLastTap` removes from the second day. `undoLastTap` at 0 → `false`. Finished session at 100, undo → `endedAt == null`, `total == 99`. `endSession` with no taps deletes the session. Deleting a custom zikr does not break a session in progress or the history.
- [ ] **Step 2:** FAIL → implementation (`dart run build_runner build`) → PASS
- [ ] **Step 3: Commit** `feat: persist zikr taps`

### Task 7: Live count and vibration

**Files:** Create: `zikr_controller.dart`, `zikr_haptics.dart`; Test: `app/test/zikr/zikr_controller_test.dart`

**Interfaces:** Consumes: Task 4, 6. Produces:

```dart
abstract class ZikrHaptics { void tap(); void stageDone(); void sequenceDone(); }
class ZikrState { final ZikrSequence? sequence; final ZikrProgress? progress; final ZikrSource source; final bool saveFailed; }
final zikrControllerProvider = NotifierProvider<ZikrController, ZikrState>;
// ZikrController: Future<void> restore(); Future<void> start(ZikrSequence); void tap(ZikrSource); Future<void> undo(); Future<void> finish(); Future<void> idle();
```

`tap` changes the number immediately, writes run strictly one after another in a queue; `idle()` waits for the queue to finish. After `sequenceDone` the next tap starts a new session of the same sequence.

- [ ] **Step 1: Tests** (fake clock and vibration). 100 `tap` calls in a row without waiting → after `idle()` the database has 100; vibrations: 97 × tap, 2 × stageDone, 1 × sequenceDone. 101st tap → new session, count 1. `restore()` in a new controller on the same database → the same number. The repository throws an error on the 5th tap → number 4, `saveFailed == true`, the next tap works again. `undo` from stage 1, count 0 → stage 0, count 32. Switching the sequence finishes the previous session; its taps stay in the history.
- [ ] **Step 2: Vibration test.** Via a mocked channel: `tap` → 40 ms; `stageDone` → 400 ms; `sequenceDone` → pattern `[0,150,120,150,120,150]`; a device without a vibration motor → no exception.
- [ ] **Step 3:** FAIL → implementation → PASS
- [ ] **Step 4: Commit** `feat: add live zikr controller`

### Task 8: Count screen

**Files:** Create: `zikr_count_screen.dart`; Test: `app/test/zikr/zikr_count_screen_test.dart`

**Interfaces:** Consumes: Task 2, 3, 7. Produces: `class ZikrCountScreen extends ConsumerWidget`; keys `Key('zikr-area')`, `Key('zikr-undo')`

Layout per the mockup: at the top, the name and the source; Arabic text right-to-left, transliteration, large number, "of N", stage bars; at the bottom, "total N" and "−1". Counting is done by `Listener.onPointerDown` on `zikr-area` (a plain `onTap` loses two-finger touches). The "−1" area is ≥ 48×48 and is not part of `zikr-area`.

- [ ] **Step 1: Tests.** Touch → 1. 30 touches in a row → 30. **Two fingers at once** → +2. "−1" → decreases by 1 and does not add. After 33 touches, the second stage's phrase and "0" are visible. `saveFailed` → the `saveFailed` text is visible. Screen 320×568 with `textScaler` 2.0, a 200-character phrase, both themes → no overflow. The number has a semantics label "N of M".
- [ ] **Step 2:** FAIL → implementation → PASS
- [ ] **Step 3: Commit** `feat: add zikr count screen`

### Task 9: Zikr picker and custom zikr

**Files:** Create: `zikr_picker_screen.dart`, `custom_zikr_form.dart`; Test: `app/test/zikr/zikr_picker_test.dart`

**Interfaces:** Consumes: Task 4–8. Produces: `class ZikrPickerScreen extends ConsumerWidget`, `class CustomZikrForm extends ConsumerStatefulWidget`

- [ ] **Step 1: Tests.** List = `visibleCatalog` + custom ones. Empty phrase and target `0`, `100000`, `abc` → error text by the field, nothing saved. `Субханаллахи ва бихамдихи` / `100` → appears in the list and opens a count "of 100". Deleting a custom one asks for confirmation. The open session is shown as the first row with its current number.
- [ ] **Step 2:** FAIL → implementation → PASS
- [ ] **Step 3: Commit** `feat: add zikr picker and custom zikr`

### Task 10: History

**Files:** Create: `zikr_history_screen.dart`; Test: `app/test/zikr/zikr_history_test.dart`

**Interfaces:** Consumes: Task 6. Produces: `enum HistoryRange { day, week, month }`, `(String from, String to) rangeFor(HistoryRange r, DateTime now)`, `class ZikrHistoryScreen extends ConsumerWidget`

- [ ] **Step 1: Tests.** `rangeFor(week, Tuesday 2026-11-24)` → `('2026-11-23','2026-11-29')` (week starts on Monday); `month` → `('2026-11-01','2026-11-30')`; February 2028 → `…-29`. Days without zikr are shown as 0. Total = sum of the days.
- [ ] **Step 2:** FAIL → implementation → PASS
- [ ] **Step 3: Commit** `feat: add zikr history`

### Task 11: Home and tabs

**Files:** Create: `home/home_screen.dart`; Modify: `app.dart`, `main.dart`; Test: `app/test/home/home_screen_test.dart`

**Interfaces:** Consumes: everything above. Produces: `final clockProvider = Provider<DateTime Function()>`, `class HomeScreen extends ConsumerWidget`, `class VaslTab { icon, label, builder }` and `final List<VaslTab> vaslTabs` (plan 3 will add prayer and qibla here)

- [ ] **Step 1: Tests.** Exactly 3 tabs. After 5 touches on "Zikr", Home shows 5. The clock passes midnight → Home shows 0 without a restart. Ring line: "ring not connected". Changing theme and language in settings changes the screen immediately. On launch with an open session, Zikr shows its number.
- [ ] **Step 2:** FAIL → implementation → `flutter test` (all) PASS, `flutter analyze` clean
- [ ] **Step 3: Commit** `feat: add home screen and tabs`

### Task 12: Check on the founder's phone

**Files:** Create: `docs/testing/plan-1-phone-check.md`

- [ ] **Step 1: Build.** Run: `flutter build apk --debug --dart-define=VASL_SHOW_DRAFTS=true` — Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`. Run: `flutter build ios --no-codesign` — Expected: it builds (CocoaPods may be needed; installed only with consent).
- [ ] **Step 2: Check the manifest.** Run: `flutter build apk --release` and `apkanalyzer manifest permissions <apk>` — Expected: no `android.permission.INTERNET`.
- [ ] **Step 3: Instructions for the founder** in `docs/testing/plan-1-phone-check.md`, one step at a time with the expected screen: installation; 33 touches and vibration; close the app from the recent apps list and open it again — same number; reboot the phone — same number; changing language and theme; phone model and Android version.
- [ ] **Step 4:** The founder sends the result; whatever is found is fixed before plan 2.
- [ ] **Step 5: Commit** `docs: add phone check for plan 1`
