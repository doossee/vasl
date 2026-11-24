# Vasl, план 1: основа приложения и зикр — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Приложение Vasl на телефоне основателя: зикр касанием экрана, последовательности и свой зикр, −1, история, тёмная и светлая темы, 4 языка.

**Architecture:** Чистая логика счёта (`progressFor`) отдельно от хранения. Каждый тап — отдельная строка в базе, итоги и прогресс вычисляются из строк, поэтому счёт не может «сброситься». Источник тапа (`screen` / `ring`) есть с первого дня, чтобы план 2 подключил кольцо без переделки экранов.

**Tech Stack:** Flutter 3.50.1 (Dart 3.14.0), flutter_riverpod 3.5.0, drift 2.35.4 + drift_flutter 0.3.1, drift_dev 2.35.3, build_runner 2.17.1, shared_preferences 2.5.6, intl 0.20.3, vibration 3.2.1. Версии взяты с pub.dev 2026-11-24; совместимость вместе проверяет Task 1 (`flutter pub get`), при конфликте берётся ближайшая подходящая версия и записывается сюда.

**Spec:** `docs/superpowers/specs/2026-11-23-vasl-app-design.md` (и `docs/SPEC.md` §3.1, §7, §9a)

## Дорожная карта (этот файл — только план 1)

| План | Результат | Зависит от |
|---|---|---|
| **1** | Основа и зикр касанием экрана | — |
| 2 | Слой кольца, виртуальное кольцо, экран «Тапы», режим разработчика | 1 |
| 3 | Намаз, уведомления, отметки, хиджра, кибла | 1 |
| 4 | Colmi R02: определение чипа, замеры, перепрошивка, счёт в фоне | 2 и кольцо на руках |
| 5 | Подпись сборки, отчёт о сбоях, раздача знакомым | 1–3 |

Для плана 3: пакет `adhan` из дизайна не обновлялся с 2023 года; выбрать замену (кандидат `adhan_dart` 2.0.1) и сверить с muslim.uz.

## Global Constraints

- Код приложения — в `app/`. Имя пакета Dart `vasl`, идентификатор приложения `uz.vasl.app`.
- Платформы: Android (проверяется первым) и iOS; iOS-сборка должна собираться.
- Без сети, аккаунта, аналитики и рекламы. Разрешение INTERNET в release-манифесте Android отсутствует.
- «Счёт никогда не сбрасывается сам» (SPEC 9a R1): каждый засчитанный тап сразу пишется в базу.
- Языки: `uz` (латиница), `uz_Cyrl`, `ru`, `en`. Язык телефона не из списка → `en`.
- Цвета тёмной темы: фон `#0B0B0B`, текст `#F1EFE8`, приглушённый `#888780`, линия `#2C2C2A`, акцент `#5DCAA5`. Светлой: `#F7F5F0`, `#2C2C2A`, `#5F5E5A`, `#D3D1C7`, `#0F6E56`.
- Без залитых карточек; разделители — тонкие линии; один акцентный цвет.
- Вибрация (SPEC §3.1): тап 40 мс; конец этапа 400 мс; конец последовательности 3 × 150 мс с паузами 120 мс.
- Религиозные тексты — черновики: в сборке для знакомых непроверенные тексты не показываются.
- Вкладки показываются только готовые: в плане 1 это Главная, Зикр, Настройки.
- Любое скачивание и установка — только после отдельного согласия основателя (файл, источник, размер).
- Сообщения коммитов на английском, с трейлером `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. Приложение убито системой посреди зикра → при запуске продолжает с того же числа (Task 6, Task 7).
2. Быстрые касания и касание двумя пальцами → каждое касание считается ровно один раз (Task 8).
3. Зикр через полночь → тап относится к дню касания, −1 снимает с того же дня, «сегодня» обновляется само (Task 6, Task 11).
4. Запись на диск не удалась → число на экране возвращается к сохранённому, человек видит сообщение (Task 7).
5. Своя фраза: пустая, из пробелов, арабская, 200 символов; цель 0, 100000, не число; крупный системный шрифт 2.0 → понятная ошибка или аккуратный перенос, без падений (Task 8, Task 9).

## Структура файлов

```
app/lib/main.dart, app.dart            запуск, MaterialApp, оболочка с вкладками
app/lib/theme/vasl_theme.dart          цвета и ThemeData
app/lib/settings/app_settings.dart     тема и язык, хранение
app/lib/settings/settings_screen.dart
app/lib/l10n/app_{en,ru,uz,uz_Cyrl}.arb
app/lib/zikr/zikr_models.dart          фраза, этап, последовательность, progressFor
app/lib/zikr/zikr_catalog.dart         готовые зикры (черновики)
app/lib/zikr/zikr_database.dart        таблицы drift
app/lib/zikr/zikr_repository.dart      единственный вход в базу
app/lib/zikr/zikr_controller.dart      живой счёт
app/lib/zikr/zikr_haptics.dart
app/lib/zikr/zikr_{count,picker,history}_screen.dart, custom_zikr_form.dart
app/lib/home/home_screen.dart
app/test/…                             зеркально lib/
```

---

### Task 1: Среда, репозиторий, пустое приложение

**Files:** Create: `app/` (через `flutter create`), `app/test/app_smoke_test.dart`; Modify: `.gitignore`

**Interfaces:** Produces: `class VaslApp extends StatelessWidget` в `app/lib/app.dart`

- [ ] **Step 1: Согласие основателя на установку.** Flutter 3.50.1 arm64 (storage.googleapis.com, 2,1 ГБ архив); JDK 17 и Android command-line tools через Homebrew (размер назвать перед установкой). Лицензии Android SDK (`flutter doctor --android-licenses`) принимает **сам основатель**.
- [ ] **Step 2: Проверить среду.** Run: `flutter doctor` — Expected: галочки у Flutter и Android toolchain.
- [ ] **Step 3: Репозиторий.** Если у основателя уже есть приватный репозиторий на GitHub, работать в его клоне; иначе `git init` локально, без remote. В `.gitignore` добавить `app/build/`, `app/.dart_tool/`, `*.jks`, `key.properties`, `.claude/settings.local.json`. Первый коммит — текущие документы.
- [ ] **Step 4: Создать проект.** Run: `flutter create --org uz.vasl --project-name vasl --platforms android,ios app`, затем заменить applicationId и bundle id на `uz.vasl.app`. Добавить зависимости из Tech Stack.
- [ ] **Step 5: Тест.**

```dart
testWidgets('app starts', (t) async {
  await t.pumpWidget(const VaslApp());
  expect(find.text('vasl'), findsOneWidget);
});
```

- [ ] **Step 6:** `cd app && flutter test` — сначала FAIL, после реализации `VaslApp` PASS; `flutter analyze` — `No issues found!`
- [ ] **Step 7: Commit** `feat: scaffold vasl flutter app`

### Task 2: Тема

**Files:** Create: `app/lib/theme/vasl_theme.dart`; Test: `app/test/theme/vasl_theme_test.dart`

**Interfaces:** Produces: `class VaslColors extends ThemeExtension<VaslColors> { Color background, text, muted, hairline, accent; }`, `ThemeData vaslTheme(Brightness b)`, `double contrastRatio(Color a, Color b)`, `const arabicFontFamily = 'Amiri'`

- [ ] **Step 1: Согласие на шрифт** Amiri 1.003 (github.com/aliftype/amiri, 1 МБ, лицензия OFL). В проект кладутся `Amiri-Regular.ttf` и файл лицензии. При отказе `arabicFontFamily` не задаётся, используется системный шрифт.
- [ ] **Step 2: Тесты.** Для каждой темы: цвета равны значениям из Global Constraints; `contrastRatio(text, background)`, `contrastRatio(muted, background)` и `contrastRatio(accent, background)` ≥ 4.5; `cardTheme.elevation == 0`.
- [ ] **Step 3:** Run `flutter test test/theme` — FAIL → реализация → PASS
- [ ] **Step 4: Commit** `feat: add dark and light themes`

### Task 3: Языки и настройки

**Files:** Create: `app/l10n.yaml`, четыре ARB, `settings/app_settings.dart`, `settings/settings_screen.dart`; Test: `app/test/settings/app_settings_test.dart`, `app/test/l10n/arb_keys_test.dart`

**Interfaces:** Produces: `class AppSettings { final ThemeMode themeMode; final Locale? locale; }`, `final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>` с `setThemeMode(ThemeMode)`, `setLocale(Locale?)`; `Locale resolveLocale(Locale? chosen, List<Locale> device)`; `String localeTag(Locale)` → `'uz' | 'uz_Cyrl' | 'ru' | 'en'`

Тексты (черновик, узбекский проверяет основатель):

| Ключ | ru | uz | uz_Cyrl | en |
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

- [ ] **Step 1: Тесты.** `resolveLocale(null, [Locale('uz','UZ')])` → `uz`; устройство `uz-Cyrl` → `uz_Cyrl`; `ru_UZ` → `ru`; `tr` → `en`; выбранный язык важнее устройства. Настройки после пересоздания провайдера те же. Во всех ARB одинаковый набор ключей.
- [ ] **Step 2:** FAIL → реализация → `flutter test test/settings test/l10n` PASS
- [ ] **Step 3: Commit** `feat: add localization and settings`

### Task 4: Логика счёта

**Files:** Create: `app/lib/zikr/zikr_models.dart`; Test: `app/test/zikr/zikr_models_test.dart`

**Interfaces:** Produces:

```dart
enum ZikrSource { screen, ring }
enum ZikrTapEvent { counted, stageDone, sequenceDone }
class ZikrPhrase { final String id; final String? arabic; final Map<String,String> translit, meaning; final bool reviewed;
  String translitFor(String localeTag); }        // ключ '*' = для всех языков
class ZikrStage { final ZikrPhrase phrase; final int target; }
class ZikrSequence { final String id; final List<ZikrStage> stages; List<int> get targets; int get sum; }
class ZikrProgress { final int stageIndex, countInStage, stageTarget, total; final bool isComplete; }
ZikrProgress progressFor(List<int> targets, int total);
ZikrTapEvent eventForTap(List<int> targets, int newTotal);
String? validatePhrase(String raw);              // null = ок, иначе ключ 'phraseRequired'
String? validateTarget(String raw);              // null = ок, иначе ключ 'targetRange'
String dayKey(DateTime local);                   // 'YYYY-MM-DD'
```

Все классы умеют `toJson` / `fromJson`.

- [ ] **Step 1: Тесты.** Для `[33,33,34]`: `0` → этап 0, счёт 0; `32` → 0/32; `33` → этап 1, счёт 0; `66` → этап 2, счёт 0; `99` → 2/33; `100` → этап 2, счёт 34, `isComplete`; `101` и `-1` → `RangeError`. События: `32` counted, `33` stageDone, `66` stageDone, `100` sequenceDone. Цель из одного этапа `[1]`, тап 1 → sequenceDone. `validatePhrase`: `''`, `'   '` → ошибка; арабский текст и 200 символов → null. `validateTarget`: `'0'`, `'-5'`, `'100000'`, `'abc'`, `''` → ошибка; `'1'`, `' 99999 '` → null. JSON туда и обратно даёт равный объект.
- [ ] **Step 2:** FAIL → реализация → PASS
- [ ] **Step 3: Commit** `feat: add zikr counting logic`

### Task 5: Готовые зикры с защитой черновиков

**Files:** Create: `app/lib/zikr/zikr_catalog.dart`, `docs/content/zikr-texts.md`; Test: `app/test/zikr/zikr_catalog_test.dart`

**Interfaces:** Consumes: Task 4. Produces: `const List<ZikrSequence> zikrCatalog`; `List<ZikrSequence> visibleCatalog({required bool showDrafts})`; `const showDrafts = bool.fromEnvironment('VASL_SHOW_DRAFTS')`

Состав: `after_prayer` = `سُبْحَانَ اللّٰهِ` 33, `الْحَمْدُ لِلّٰهِ` 33, `اللّٰهُ أَكْبَرُ` 34; отдельно `لَا إِلٰهَ إِلَّا اللّٰهُ` 100; `أَسْتَغْفِرُ اللّٰهَ` 100. Все `reviewed: false`. `docs/content/zikr-texts.md` — таблица для проверяющего: арабский, транслитерация и смысл на 4 языках, источник, кто и когда проверил.

- [ ] **Step 1: Тесты.** `after_prayer.targets == [33,33,34]`; `visibleCatalog(showDrafts: false)` не содержит ни одной последовательности с непроверенной фразой; с `true` содержит все 3; у каждой фразы есть транслитерация и смысл для 4 языков.
- [ ] **Step 2:** FAIL → реализация → PASS
- [ ] **Step 3: Commit** `feat: add draft zikr catalog`

### Task 6: База и репозиторий

**Files:** Create: `zikr_database.dart`, `zikr_repository.dart`; Test: `app/test/zikr/zikr_repository_test.dart`

**Interfaces:** Produces:

```dart
// таблицы: zikr_sessions(id, sequence_id, sequence_json, started_at, ended_at?)
//          zikr_taps(id, session_id, at_utc_ms, day, source)   custom_sequences(id, json)
class ZikrSessionRow { final int id; final ZikrSequence sequence; final int total; final DateTime? endedAt; }
class ZikrRepository {
  Future<ZikrSessionRow?> openSession();
  Future<ZikrSessionRow> startSession(ZikrSequence s, DateTime now);
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source);
  Future<bool> undoLastTap(int sessionId);          // открывает завершённую сессию снова
  Future<void> endSession(int sessionId, DateTime now); // пустая сессия удаляется
  Future<ZikrSessionRow> session(int id);
  Stream<int> watchDayTotal(String day);
  Future<Map<String,int>> dayTotals(String fromDay, String toDay);
  Future<void> saveCustom(ZikrSequence s); Future<List<ZikrSequence>> customSequences(); Future<void> deleteCustom(String id);
}
```

Сессия хранит снимок последовательности: правка своего зикра не меняет начатый счёт. `counts[]` из SPEC вычисляется через `progressFor`, отдельно не хранится.

- [ ] **Step 1: Тесты** (база в файле во временной папке). 7 тапов → `total == 7`; **закрыть базу, открыть заново** → `openSession()!.total == 7`. Тапы 23:59:58 и 00:00:01 → по одному в каждом дне; `undoLastTap` снимает со второго дня. `undoLastTap` на 0 → `false`. Завершённая сессия 100, undo → `endedAt == null`, `total == 99`. `endSession` без тапов удаляет сессию. Удаление своего зикра не ломает начатую сессию и историю.
- [ ] **Step 2:** FAIL → реализация (`dart run build_runner build`) → PASS
- [ ] **Step 3: Commit** `feat: persist zikr taps`

### Task 7: Живой счёт и вибрация

**Files:** Create: `zikr_controller.dart`, `zikr_haptics.dart`; Test: `app/test/zikr/zikr_controller_test.dart`

**Interfaces:** Consumes: Task 4, 6. Produces:

```dart
abstract class ZikrHaptics { void tap(); void stageDone(); void sequenceDone(); }
class ZikrState { final ZikrSequence? sequence; final ZikrProgress? progress; final ZikrSource source; final bool saveFailed; }
final zikrControllerProvider = NotifierProvider<ZikrController, ZikrState>;
// ZikrController: Future<void> restore(); Future<void> start(ZikrSequence); void tap(ZikrSource); Future<void> undo(); Future<void> finish(); Future<void> idle();
```

`tap` меняет число сразу, записи идут строго по очереди; `idle()` ждёт конца очереди. После `sequenceDone` следующий тап начинает новую сессию той же последовательности.

- [ ] **Step 1: Тесты** (поддельные часы и вибрация). 100 вызовов `tap` подряд без ожидания → после `idle()` в базе 100, вибрации: 97 × tap, 2 × stageDone, 1 × sequenceDone. 101-й тап → новая сессия, счёт 1. `restore()` в новом контроллере на той же базе → то же число. Репозиторий бросает ошибку на 5-м тапе → число 4, `saveFailed == true`, следующий тап снова работает. `undo` из этапа 1, счёт 0 → этап 0, счёт 32. Смена последовательности завершает прежнюю сессию, её тапы остаются в истории.
- [ ] **Step 2: Тест вибрации.** Через подменённый канал: `tap` → 40 мс; `stageDone` → 400 мс; `sequenceDone` → pattern `[0,150,120,150,120,150]`; устройство без вибромотора → без исключения.
- [ ] **Step 3:** FAIL → реализация → PASS
- [ ] **Step 4: Commit** `feat: add live zikr controller`

### Task 8: Экран счёта

**Files:** Create: `zikr_count_screen.dart`; Test: `app/test/zikr/zikr_count_screen_test.dart`

**Interfaces:** Consumes: Task 2, 3, 7. Produces: `class ZikrCountScreen extends ConsumerWidget`; ключи `Key('zikr-area')`, `Key('zikr-undo')`

Раскладка по макету: сверху название и источник; арабский текст справа налево, транслитерация, крупное число, «из N», полоски этапов, снизу «всего N» и «−1». Считает `Listener.onPointerDown` на `zikr-area` (обычный `onTap` теряет касания двумя пальцами). Область «−1» ≥ 48×48 и не входит в `zikr-area`.

- [ ] **Step 1: Тесты.** Касание → 1. 30 касаний подряд → 30. **Два пальца одновременно** → +2. «−1» → уменьшает на 1 и не прибавляет. После 33 касаний видна фраза второго этапа и «0». `saveFailed` → виден текст `saveFailed`. Экран 320×568 с `textScaler` 2.0, фраза 200 символов, обе темы → нет overflow. У числа есть семантическая метка «N из M».
- [ ] **Step 2:** FAIL → реализация → PASS
- [ ] **Step 3: Commit** `feat: add zikr count screen`

### Task 9: Выбор зикра и свой зикр

**Files:** Create: `zikr_picker_screen.dart`, `custom_zikr_form.dart`; Test: `app/test/zikr/zikr_picker_test.dart`

**Interfaces:** Consumes: Task 4–8. Produces: `class ZikrPickerScreen extends ConsumerWidget`, `class CustomZikrForm extends ConsumerStatefulWidget`

- [ ] **Step 1: Тесты.** Список = `visibleCatalog` + свои. Пустая фраза и цель `0`, `100000`, `abc` → текст ошибки у поля, ничего не сохранено. `Субханаллахи ва бихамдихи` / `100` → появляется в списке и открывает счёт «из 100». Удаление своего спрашивает подтверждение. Открытая сессия показана первой строкой с текущим числом.
- [ ] **Step 2:** FAIL → реализация → PASS
- [ ] **Step 3: Commit** `feat: add zikr picker and custom zikr`

### Task 10: История

**Files:** Create: `zikr_history_screen.dart`; Test: `app/test/zikr/zikr_history_test.dart`

**Interfaces:** Consumes: Task 6. Produces: `enum HistoryRange { day, week, month }`, `(String from, String to) rangeFor(HistoryRange r, DateTime now)`, `class ZikrHistoryScreen extends ConsumerWidget`

- [ ] **Step 1: Тесты.** `rangeFor(week, вторник 2026-11-24)` → `('2026-11-23','2026-11-29')` (неделя с понедельника); `month` → `('2026-11-01','2026-11-30')`; февраль 2028 → `…-29`. Дни без зикра показаны как 0. Итог = сумма дней.
- [ ] **Step 2:** FAIL → реализация → PASS
- [ ] **Step 3: Commit** `feat: add zikr history`

### Task 11: Главная и вкладки

**Files:** Create: `home/home_screen.dart`; Modify: `app.dart`, `main.dart`; Test: `app/test/home/home_screen_test.dart`

**Interfaces:** Consumes: всё выше. Produces: `final clockProvider = Provider<DateTime Function()>`, `class HomeScreen extends ConsumerWidget`, `class VaslTab { icon, label, builder }` и `final List<VaslTab> vaslTabs` (план 3 добавит намаз и киблу сюда)

- [ ] **Step 1: Тесты.** Вкладок ровно 3. После 5 касаний на «Зикр» Главная показывает 5. Часы переходят через полночь → Главная показывает 0 без перезапуска. Строка кольца: «кольцо не подключено». Смена темы и языка в настройках сразу меняет экран. При запуске с открытой сессией Зикр показывает её число.
- [ ] **Step 2:** FAIL → реализация → `flutter test` (все) PASS, `flutter analyze` чисто
- [ ] **Step 3: Commit** `feat: add home screen and tabs`

### Task 12: Проверка на телефоне основателя

**Files:** Create: `docs/testing/plan-1-phone-check.md`

- [ ] **Step 1: Собрать.** Run: `flutter build apk --debug --dart-define=VASL_SHOW_DRAFTS=true` — Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`. Run: `flutter build ios --no-codesign` — Expected: собирается (может понадобиться CocoaPods; установка по согласию).
- [ ] **Step 2: Проверить манифест.** Run: `flutter build apk --release` и `apkanalyzer manifest permissions <apk>` — Expected: нет `android.permission.INTERNET`.
- [ ] **Step 3: Инструкция основателю** в `docs/testing/plan-1-phone-check.md`, по одному шагу с ожидаемым видом экрана: установка; 33 касания и вибрация; закрыть приложение из списка и открыть — число то же; перезагрузить телефон — число то же; смена языка и темы; модель телефона и версия Android.
- [ ] **Step 4:** Основатель присылает результат; найденное исправляется до плана 2.
- [ ] **Step 5: Commit** `docs: add phone check for plan 1`
