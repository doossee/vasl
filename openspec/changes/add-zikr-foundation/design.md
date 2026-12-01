# Design: app foundation and zikr by touching the screen

## Context

There is no app code yet (`app/` is empty). The behavior comes from the approved app design (`docs/superpowers/specs/2026-11-23-vasl-app-design.md`, §6–§10) and SPEC.md §3.1, §7, §9a. The structure follows `docs/architecture.md`: `lib/domain` (pure Dart rules), `lib/data` (storage and platform), `lib/ui` (view models and widgets). sisharpchi (backend) and NodirbekXaydarov (frontend) work in parallel. The frontend never waits for a backend implementation, only for its contract.

## Goals / Non-Goals

**Goals:**
- A zikr counter the founder's acquaintances can use daily on Android, in four languages, with no lost counts.
- A foundation where the ring layer, prayer times and qibla are added as new folders, not rewrites.

**Non-Goals:**
- Ring connection, virtual ring, "Taps" screen, developer mode (next change).
- Prayer times, notifications, Hijri date, qibla (later change).
- Release signing key and distribution to acquaintances (done before the first release; see `docs/engineering/git-and-releases.md`).

## Decisions

1. **Stack.** Flutter 3.50.1 (Dart 3.14.0), flutter_riverpod 3.5.0, drift 2.35.4 + drift_flutter 0.3.1, drift_dev 2.35.3, build_runner 2.17.1, shared_preferences 2.5.6, intl 0.20.3, vibration 3.2.1, collection (deep equality in pure Dart), material_ui 1.11.1 (Material widgets, Decision 14), flutter_lints (version from `flutter create`), and from the Flutter SDK: flutter_localizations, integration_test (dev). Versions taken from pub.dev on 2026-11-24 (material_ui on 2026-11-28). If `flutter pub get` finds a conflict (flutter_localizations pins `intl`), take the version the SDK requires and record it in the pull request of task 1.
2. **Every tap is a row.** Totals and progress are computed from rows, so nothing can "reset" a stored number. The tap source (`screen` / `ring`) exists from day one, so the ring layer connects without reworking screens.
3. **A session stores a snapshot of its sequence.** Editing or deleting a custom zikr does not change a count in progress or the history.
4. **Writes are queued.** `tap` updates the number on screen at once; writes run one after another; a failed write rolls the number back to the saved one.
5. **Counting uses `Listener.onPointerDown`.** A plain `onTap` loses two-finger touches.
6. **Time is injected.** Code never calls `DateTime.now()` directly; it reads `clockProvider`, so tests can cross midnight.
7. **Unreviewed texts are hidden** unless the build sets `--dart-define=VASL_SHOW_DRAFTS=true`.
8. **Generated files are committed** (drift `*.g.dart`, `lib/l10n/app_localizations*.dart`). CI regenerates them and fails if the result differs.
9. **One database** (`AppDatabase`, `schemaVersion` 1) for the whole app; later features add tables to it with step-by-step migrations (`dart run drift_dev make-migrations`).
10. **Contracts first.** For tasks 6 and 7, the backend first merges a small pull request with the public API (bodies may throw `UnimplementedError`) and a fake in `app/testing/fakes/`. The frontend builds and tests against the fake. A contract pull request says `Part of #N`, not `Closes #N`, so the issue stays open.
11. **Rounds end at completion.** When a tap completes the sequence, the controller calls `endSession`. `openSession()` returns the newest session whose `endedAt` is null, or null. After a restart at 100 there is no open round, and Zikr shows the picker. Undo on a finished round reopens it.
12. **"Today" is a stream.** `todayProvider` emits `dayKey(clock())` at start and again at every local midnight (a `Timer` to the next midnight, then re-reading the clock), so Home and History change day without a restart.
13. **Settings storage is small and frontend-written.** `SettingsRepository` and its shared_preferences implementation sit in `lib/data/` per the layer rules but are written by the frontend in task 3; the backend reviews them.
14. **Material comes from `material_ui`.** Flutter 3.50 deprecates the Material and Cupertino libraries inside the SDK; the replacement is the `material_ui` package from flutter.dev (1.11.1, needs Flutter 3.47 or newer). Code imports `package:material_ui/material_ui.dart`, never `package:flutter/material.dart` or `package:flutter/cupertino.dart`: their classes (`ThemeData`, `MaterialLocalizations` and the rest) are different types and do not mix with the package's. `VaslApp` is a `MaterialApp` from the package with `localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` (`GlobalMaterialLocalizations` from `material_ui`; `app.dart` does not import `flutter_localizations`, which would make the name ambiguous) and `supportedLocales: AppLocalizations.supportedLocales`. The generated `AppLocalizations.localizationsDelegates` is not used: it lists the SDK's deprecated Material delegate, and Material widgets would not find their texts. `flutter_localizations` stays a dependency, because the generated code and `material_ui` use it.

## Ownership and order

| Task (issue) | Owner | Depends on |
|---|---|---|
| 1 (#1) Environment, scaffold, CI | backend | — |
| 2 (#2) Theme | frontend | 1 |
| 3 (#3) Languages and settings | frontend | 1 |
| 4 (#4) Counting rules | backend | 1 |
| 5 (#5) Ready-made zikrs | backend | 4 |
| 6 (#6) Database and repository | backend | 4 (contract unblocks 7, 9, 10) |
| 7 (#7) Live count and vibration | backend | 4, contract of 6 (contract unblocks 8) |
| 8 (#8) Count screen | frontend | 2, 3, contract of 7 |
| 9 (#9) Zikr picker and custom zikr | frontend | 5, 8, contract of 6 |
| 10 (#10) History | frontend | 2, 3, contract of 6 |
| 11 (#11) Home and tabs | frontend | 6, 7, 8, 9, 10 |
| 12 (#12) Release build and phone check | backend | 6, 7, 11 |

Peer review goes to the other app developer, whoever wrote the code (`docs/engineering/git-and-releases.md`).

## Interfaces

Paths are under `app/`. Models in `lib/domain/` and state classes (`ZikrState`, `AppSettings`, `ZikrSessionRow`, `StoredSettings`) implement `==` and `hashCode` (lists and maps through `package:collection`); domain models also have `toJson` / `fromJson`. An implementation file is named `<interface>_<technology>.dart` (`zikr_repository_drift.dart`, `haptics_vibration.dart`).

```dart
// lib/config/dependencies.dart — task 1, extended by tasks 3, 6, 7, 11
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final appDatabaseProvider = Provider<AppDatabase>(...);                 // task 6: AppDatabase(driftDatabase(name: 'vasl'))
final zikrRepositoryProvider = Provider<ZikrRepository>(...);          // task 6
final hapticsProvider = Provider<ZikrHaptics>(...);                     // task 7
final settingsRepositoryProvider = Provider<SettingsRepository>(...);   // task 3
final todayProvider = StreamProvider<String>(...);                      // task 11: Decision 12

// testing/fakes/fake_clock.dart — task 1
class FakeClock { FakeClock(this.now); DateTime now; DateTime call() => now; void advance(Duration d); }

// lib/domain/models/zikr.dart — task 4
enum ZikrSource { screen, ring }
enum ZikrTapEvent { counted, stageDone, sequenceDone }
class ZikrPhrase { final String id; final String? arabic; final Map<String, String> translit, meaning; final bool reviewed;
  String translitFor(String localeTag); }   // key '*' = for all languages
class ZikrStage { final ZikrPhrase phrase; final int target; }
class ZikrSequence { final String id; final Map<String, String> name; final List<ZikrStage> stages;
  String nameFor(String localeTag); List<int> get targets; int get sum; }   // custom zikr: name {'*': phrase}

// lib/domain/models/zikr_progress.dart — task 4
class ZikrProgress { final int stageIndex, countInStage, stageTarget, total; final bool isComplete; }
ZikrProgress progressFor(List<int> targets, int total);   // RangeError when total < 0 or > sum
ZikrTapEvent eventForTap(List<int> targets, int newTotal);

// lib/domain/models/validation.dart — task 4
String? validatePhrase(String raw);   // null = ok, otherwise the l10n key 'phraseRequired'
String? validateTarget(String raw);   // null = ok, otherwise the l10n key 'targetRange'

// lib/domain/models/calendar.dart — task 4
String dayKey(DateTime local);        // 'YYYY-MM-DD'
enum HistoryRange { day, week, month }
(String from, String to) rangeFor(HistoryRange r, DateTime now);   // week starts on Monday

// lib/domain/catalog/zikr_catalog.dart — task 5
const List<ZikrSequence> zikrCatalog;
List<ZikrSequence> visibleCatalog({required bool showDrafts});
const showDrafts = bool.fromEnvironment('VASL_SHOW_DRAFTS');

// lib/data/database/app_database.dart — task 6
class AppDatabase extends _$AppDatabase { AppDatabase(QueryExecutor e); }   // tests: NativeDatabase(File(tmp)) to reopen
// tables (times are int milliseconds since epoch, UTC):
//   zikr_sessions(id int pk, sequence_id text, sequence_json text, started_at_utc_ms int, ended_at_utc_ms int?)
//   zikr_taps(id int pk, session_id int → zikr_sessions, at_utc_ms int, day text 'YYYY-MM-DD', source text 'screen'|'ring')
//   custom_sequences(id text pk, json text)
// The repository computes `day` with dayKey(now.toLocal()) when it writes the tap.

// lib/data/repositories/zikr_repository.dart — task 6 (pure Dart; implementation in zikr_repository_drift.dart)
class ZikrSessionRow { final int id; final ZikrSequence sequence; final int total; final DateTime? endedAt; }
abstract interface class ZikrRepository {
  Future<ZikrSessionRow?> openSession();
  Future<ZikrSessionRow> startSession(ZikrSequence s, DateTime now);
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source);
  Future<bool> undoLastTap(int sessionId);              // reopens a finished session
  Future<void> endSession(int sessionId, DateTime now); // an empty session is deleted
  Future<ZikrSessionRow> session(int id);
  Stream<int> watchDayTotal(String day);
  Future<Map<String, int>> dayTotals(String fromDay, String toDay);   // only days with taps; the view model fills zeros
  Future<void> saveCustom(ZikrSequence s);
  Future<List<ZikrSequence>> customSequences();
  Future<void> deleteCustom(String id);
}
// testing/fakes/fake_zikr_repository.dart — in-memory, passes the same contract tests as the drift one

// lib/data/repositories/settings_repository.dart — task 3, frontend writes it (implementation in settings_repository_prefs.dart)
class StoredSettings { final String themeMode; /* 'system' | 'light' | 'dark' */ final String? localeTag; }
abstract interface class SettingsRepository { Future<StoredSettings> load(); Future<void> save(StoredSettings s); }

// lib/data/services/haptics.dart — task 7 (implementation in haptics_vibration.dart)
abstract interface class ZikrHaptics { void tap(); void stageDone(); void sequenceDone(); }

// lib/ui/zikr/view_models/zikr_controller.dart — task 7 (backend writes it: it holds the counting logic)
class ZikrState { final ZikrSequence? sequence; final ZikrProgress? progress; final ZikrSource source; final bool saveFailed; }
final zikrControllerProvider = NotifierProvider<ZikrController, ZikrState>(ZikrController.new);
// ZikrController: Future<void> restore(); Future<void> start(ZikrSequence s); void tap(ZikrSource source);
//                 Future<void> undo(); Future<void> finish(); Future<void> idle();  // idle() waits for queued writes
// testing/fakes/fake_zikr_controller.dart — part of the contract pull request

// lib/ui/core/theme/vasl_theme.dart — task 2
class VaslColors extends ThemeExtension<VaslColors> { final Color background, text, muted, hairline, accent, error; }
ThemeData vaslTheme(Brightness b);   // ThemeData and ThemeExtension from package:material_ui (Decision 14)
double contrastRatio(Color a, Color b);
const String? arabicFontFamily;   // 'Amiri' if the founder agrees to the font, otherwise null
TextStyle arabicStyle(BuildContext context);   // the "arabic" role of the type table, right to left
// font files: assets/fonts/Amiri-Regular.ttf and assets/fonts/OFL.txt

// lib/ui/core/theme/vasl_tokens.dart — task 2 (values and rules: "Design tokens")
abstract final class VaslSpace {
  static const double s4 = 4, s8 = 8, s12 = 12, s16 = 16, s24 = 24, s32 = 32, s48 = 48, s64 = 64;
  static const double screenEdge = s24;   // left and right padding of every screen
  static const double sectionGap = s32;   // between groups; inside a group s8 or s12
}
abstract final class VaslRadius { static const double small = 8, large = 16; }
abstract final class VaslSize { static const double target = 48, hairline = 1, icon = 24, iconInline = 20; }
abstract final class VaslMotion {
  static const Duration short = Duration(milliseconds: 150), medium = Duration(milliseconds: 250);
  static const Curve curve = Curves.easeOut;
}

// lib/ui/settings/view_models/settings_view_model.dart — task 3
class AppSettings { final ThemeMode themeMode; final Locale? locale; }
final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);
// AppSettingsNotifier: Future<void> setThemeMode(ThemeMode m); Future<void> setLocale(Locale? l);
Locale resolveLocale(Locale? chosen, List<Locale> device);
String localeTag(Locale l);   // 'uz' | 'uz_Cyrl' | 'ru' | 'en'

// lib/ui/zikr/widgets/zikr_count_screen.dart — task 8
class ZikrCountScreen extends ConsumerWidget   // keys: Key('zikr-area'), Key('zikr-undo')

// lib/ui/zikr/widgets/ — task 9
class ZikrPickerScreen extends ConsumerWidget; class CustomZikrForm extends ConsumerStatefulWidget;

// lib/ui/history/widgets/history_screen.dart — task 10
class HistoryScreen extends ConsumerWidget;

// lib/ui/home/widgets/home_screen.dart, lib/ui/shell/tabs.dart — task 11
class HomeScreen extends ConsumerWidget;
class VaslTab { final IconData icon; final String Function(AppLocalizations) label; final WidgetBuilder builder; }
final List<VaslTab> vaslTabs;   // prayer and qibla are added here later
```

## Layer rules checked by `test/architecture_test.dart` (task 1)

| Files in | Must not import |
|---|---|
| `lib/domain/` | `package:flutter`, `package:material_ui`, `dart:ui`, `package:drift`, `package:drift_flutter`, `package:shared_preferences`, `package:vibration`, `package:flutter_riverpod`, anything under `lib/data/`, `lib/ui/`, `lib/config/` |
| `lib/data/` | anything under `lib/ui/` |
| `lib/ui/` | `package:drift`, `package:drift_flutter`, `package:shared_preferences`, `package:vibration`, any `*_drift.dart`, `*_prefs.dart`, `*_vibration.dart` (implementations), `lib/data/database/` |
| every file under `lib/` except generated files | `package:flutter/material.dart`, `package:flutter/cupertino.dart` (Decision 14) |

A future plugin is added to these lists in the change that adds it. Task 2 adds the `package:material_ui` entry and the last row to the test.

## Palette

| Token | Dark | Light |
|---|---|---|
| background | `#0B0B0B` | `#F7F5F0` |
| text | `#F1EFE8` | `#2C2C2A` |
| muted | `#B4B2A9` | `#5F5E5A` |
| hairline | `#2C2C2A` | `#D3D1C7` |
| accent | `#5DCAA5` | `#0F6E56` |
| error | `#F09595` | `#A32D2D` |

Dark `muted` was `#888780` until 2026-12-01; the founder chose `#B4B2A9` after a design review (APCA Lc 38 → 60 on the dark background; WCAG 5.5 → 9.3), so captions stay readable at night. The error color (Claude's call; contrast 8.8 dark, 6.5 light) is used only for field errors and the save-failure message. No filled cards; dividers are thin lines; one accent color. The accent marks only what can be pressed (buttons, links, the selected state of a control) and progress graphics (stage bars, history bars, week dots, the connected ring's mark, the compass needle); text that cannot be pressed uses `text` or `muted` (founder's decision 2026-12-01). Widgets read colors only from `VaslColors`.

`ColorScheme` for Material widgets: `primary` and `secondary` = accent, `onPrimary` and `onSecondary` = background, `surface` = background, `onSurface` = text, `onSurfaceVariant` = muted, `outline` = muted (borders of text fields and outlined buttons; hairline has 1.4 : 1, below the 3 : 1 that WCAG 1.4.11 asks of controls), `outlineVariant` = hairline (dividers only), `error` = error, `onError` = background.

## Design tokens (task 2)

From `docs/design-profile.md`: people of all ages count with one hand, without looking, at night and in the mosque. Widgets take spacing, sizes, radius and motion only from `vasl_tokens.dart` and text styles only from the theme; no bare numbers or hex values in widgets.

Type: the system typeface (Roboto on Android, SF on iOS); Arabic in `arabicFontFamily`.

| Role | Size / line height | Weight | Color | Material `TextTheme` slots |
|---|---|---|---|---|
| counter | 96 / 100 | 300 | text | `displayLarge` |
| numeral | 48 / 52 | 300 | text | `displayMedium`, `displaySmall` |
| title | 20 / 28 | 500 | text | `headlineLarge`, `headlineMedium`, `headlineSmall`, `titleLarge` |
| body | 16 / 24 | 400; 500 in `titleMedium` and `labelLarge` | text | `titleMedium`, `bodyLarge`, `bodyMedium`, `labelLarge` |
| caption | 14 / 20 | 400; 500 in `titleSmall` | muted | `titleSmall`, `bodySmall`, `labelMedium`, `labelSmall` |
| arabic | 28 / 50 | 400 | text | `arabicStyle`, right to left |

Counter and numeral use tabular figures (`FontFeature.tabularFigures()`), so the number does not shift while counting. No text is smaller than 14.

Rules:
- **Spacing:** only the `VaslSpace` scale; screens are padded by `screenEdge`; groups are separated by `sectionGap`, items inside a group by `s8` or `s12`.
- **Depth:** thin lines only, no shadows: `elevation` 0 for cards, dialogs, sheets and bars; dialogs and sheets have a `hairline` border and a scrim behind them.
- **Shapes:** text fields and chips `VaslRadius.small`; dialogs and sheets `VaslRadius.large`; buttons are pills (`StadiumBorder`), like the oval of the ring's mark.
- **Targets:** every control is at least `VaslSize.target` × `VaslSize.target`; the counting area is the largest target on its screen.
- **Icons:** Material Icons, outlined variants (`Icons.*_outlined`), `VaslSize.icon` in bars and `VaslSize.iconInline` next to text.
- **Motion:** quiet and short, `VaslMotion.short` or `VaslMotion.medium` with `VaslMotion.curve`, no bounce. The number changes at the touch, never after an animation. When the system asks to reduce motion (`MediaQuery.disableAnimationsOf`), transitions are instant.
- **Sound:** none.
- **Text size:** layouts hold at system font scale 2.0 and with strings 1.5 × longer than English.

## Strings

Drafts; the founder checks the Uzbek. Keys are the ARB keys.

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
| targetRange | Число от 1 до 99 999 | 1 dan 99 999 gacha son | 1 дан 99 999 гача сон | A number from 1 to 99,999 |
| targetHint | Сколько раз повторить, от 1 до 99 999 | Necha marta takrorlash: 1 dan 99 999 gacha | Неча марта такрорлаш: 1 дан 99 999 гача | How many times to repeat, from 1 to 99,999 |
| save | Сохранить | Saqlash | Сақлаш | Save |
| history | История | Tarix | Тарих | History |
| day / week / month | День / Неделя / Месяц | Kun / Hafta / Oy | Кун / Ҳафта / Ой | Day / Week / Month |
| saveFailed | Не удалось сохранить счёт. Проверьте свободное место. | Hisob saqlanmadi. Bo‘sh joyni tekshiring. | Ҳисоб сақланмади. Бўш жойни текширинг. | Couldn't save the count. Check free space. |
| theme | Тема | Mavzu | Мавзу | Theme |
| themeSystem / Light / Dark | Системная / Светлая / Тёмная | Tizim / Yorug‘ / Tungi | Тизим / Ёруғ / Тунги | System / Light / Dark |
| language | Язык | Til | Тил | Language |
| languageSystem | Как в телефоне | Telefondagidek | Телефондагидек | Phone language |
| undo | −1 | −1 | −1 | −1 |
| countOfTarget (screen reader) | {count} из {target} | {target} dan {count} | {target} дан {count} | {count} of {target} |
| deleteCustomTitle | Удалить «{name}»? | «{name}» o‘chirilsinmi? | «{name}» ўчирилсинми? | Delete “{name}”? |
| delete | Удалить | O‘chirish | Ўчириш | Delete |
| cancel | Отмена | Bekor qilish | Бекор қилиш | Cancel |
| countHint | Коснитесь экрана, чтобы считать | Sanash uchun ekranga teging | Санаш учун экранга тегинг | Touch the screen to count |
| roundDone | Готово. Следующее касание начнёт новый круг | Tayyor. Keyingi teginish yangi davrani boshlaydi | Тайёр. Кейинги тегиниш янги даврани бошлайди | Done. The next touch starts a new round |
| finishRoundTitle | Закончить «{name}» на {count} из {target}? | «{name}» {target} dan {count} da tugatilsinmi? | «{name}» {target} дан {count} да тугатилсинми? | Finish “{name}” at {count} of {target}? |
| finishRound | Закончить | Tugatish | Тугатиш | Finish |

Language names in the language picker are not translated; each is written in its own language: O‘zbekcha, Ўзбекча, Русский, English. Names of ready-made zikrs ("After prayer" and others) come from the catalog's `name` map, not from ARB files. History's total uses `totalCount`.

## Analysis and CI (task 1)

`app/analysis_options.yaml`: include `package:flutter_lints/flutter.yaml`; `strict-casts`, `strict-inference`, `strict-raw-types` on; extra rules `prefer_single_quotes`, `always_declare_return_types`, `unawaited_futures`, `avoid_print`, `prefer_final_locals`, `directives_ordering`; generated files excluded.

`.github/workflows/ci.yml`, on every pull request and on pushes to `master`, Ubuntu runners, three jobs whose names become required checks:
- `app`: Flutter 3.50.1; `flutter pub get`; `dart format --output=none --set-exit-if-changed` on everything except generated files; regenerate (`flutter gen-l10n` once `l10n.yaml` exists, `dart run build_runner build --delete-conflicting-outputs`) then `git diff --exit-code`; `flutter analyze`; `flutter test --coverage`. Drift tests need the system SQLite library; install `libsqlite3-dev` on the runner if it is missing.
- `firmware`: `firmware/host-test/run.sh`.
- `specs`: Node 22; `OPENSPEC_TELEMETRY=0 npx --yes @fission-ai/openspec@2.2.0 validate --all --strict`.

Actions minutes come from a monthly allowance shared with the owner's other repositories, and one run costs about 5 billed minutes. To keep that low:
- The `push` trigger has `paths-ignore: ['docs/**', '*.md', '.github/ISSUE_TEMPLATE/**']`, so a push to `master` that changes only documentation runs nothing. The `pull_request` trigger has no path filter, so the required checks always report.
- Top-level `concurrency` with `group: ci-${{ github.head_ref || github.run_id }}` and `cancel-in-progress: true`: a new push to a pull request cancels its older run; runs on `master` are never cancelled.
- `timeout-minutes`: 15 for `app`, 5 for `firmware` and `specs` (the default is 360).
- `subosito/flutter-action` with `cache: true` (caches the Flutter SDK).

Actions are pinned to a major version or a commit. macOS runners are not used on pull requests (they cost 10× the minutes); the iOS compile check runs in task 12 and before releases.

## Risks / Trade-offs

- **Two people new to the codebase, maybe new to Flutter.** Mitigation: exact interfaces above, contracts first, small pull requests, tests written first.
- **Fakes drift from real implementations.** Mitigation: the fake repository runs the same contract test suite as the drift repository.
- **Committed generated files cause merge conflicts.** Mitigation: never edit them by hand; on a conflict, take either side and regenerate.
- **Restore is tested on the fake repository in task 7.** Reopening the real database is covered by the contract tests (task 6) and the on-device test (task 12).
- **Debug-signed test builds.** Moving the founder's phone from a debug build to a release-signed one needs a reinstall, which wipes local history. Acceptable for the founder's own testing; acquaintances get only release-signed builds.

## Review Focus

Inputs no single task's tests fully exercise; reviewers check each deliberately.
1. The app is killed by the system mid-zikr → on launch it continues from the same number (tasks 6, 7, 12).
2. Fast touches and a two-finger touch → each touch is counted exactly once (task 8).
3. Zikr across midnight → a tap belongs to the day it was made, −1 removes it from that same day, "today" updates by itself (tasks 6, 11).
4. Write to disk failed → the number on screen goes back to the saved one, the person sees a message (task 7).
5. Custom phrase: empty, whitespace only, Arabic, 200 characters; target 0, 100000, not a number; system font scale 2.0 → a clear error or tidy wrapping, no crashes (tasks 8, 9).
