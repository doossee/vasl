import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_reminders.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

final _today = DateTime.utc(2026, 12, 6);
final _tomorrow = DateTime.utc(2026, 12, 7);
final _fajr = DateTime.utc(2026, 12, 7, 1, 10);
final _sunset = DateTime.utc(2026, 12, 6, 11, 57);
final _midnight = DateTime.utc(2026, 12, 6, 19);

class _Repository extends FakePrayerRepository {
  _Repository(FakeClock clock)
    : super((date, settings) {
        final chosen =
            date ?? (clock.now.isBefore(_midnight) ? _today : _tomorrow);
        final hijriDay = chosen == _today && clock.now.isBefore(_sunset)
            ? 25
            : 26;
        return PrayerTimetable(
          city: tashkent,
          date: chosen,
          entries: {
            PrayerTime.fajr: chosen == _today
                ? DateTime.utc(2026, 12, 6, 1, 9)
                : _fajr,
            if (chosen == _today) ...{
              PrayerTime.sunrise: DateTime.utc(2026, 12, 6, 2, 29),
              PrayerTime.dhuhr: DateTime.utc(2026, 12, 6, 7, 19),
              PrayerTime.asr: DateTime.utc(2026, 12, 6, 10, 12),
              PrayerTime.maghrib: _sunset.add(
                Duration(minutes: settings.offsets[PrayerTime.maghrib] ?? 0),
              ),
              PrayerTime.isha: DateTime.utc(2026, 12, 6, 13, 15),
            },
          },
          hijriDate: (
            year: 1448,
            month: 6,
            day: hijriDay + settings.hijriCorrection,
          ),
          nextPrayer: (prayer: PrayerTime.fajr, at: _fajr),
        );
      });

  bool missing = false;
  bool failLoad = false;
  bool failSave = false;
  bool failAfterSave = false;
  int loadCalls = 0;

  @override
  Future<PrayerTimetable?> load({DateTime? date}) async {
    loadCalls++;
    if (failLoad) throw StateError('Failed to load timetable');
    return missing ? null : super.load(date: date);
  }

  @override
  Future<void> saveSettings(PrayerCalculationSettings settings) async {
    if (failSave) throw StateError('Failed to save settings');
    await super.saveSettings(settings);
    if (failAfterSave) throw StateError('Failed after saving settings');
  }
}

class _CityRepository extends FakePrayerLocationRepository {
  _CityRepository() : super(cities: [tashkent]);

  bool failLoad = true;

  @override
  Future<PrayerCity?> loadSelectedCity() async {
    if (failLoad) throw StateError('Failed to load the selected city');
    return super.loadSelectedCity();
  }
}

Future<void> _openPrayer(
  WidgetTester tester,
  FakeClock clock,
  _Repository repository, {
  String locale = 'en',
  String theme = 'light',
  FakePrayerLocationRepository? location,
  FakePrayerReminders? reminders,
}) async {
  final cityRepository =
      location ?? FakePrayerLocationRepository(cities: [tashkent]);
  if (!repository.missing) await cityRepository.selectCity(tashkent.id);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock.call),
        prayerRepositoryProvider.overrideWithValue(repository),
        if (reminders != null)
          prayerRemindersProvider.overrideWithValue(reminders),
        prayerLocationRepositoryProvider.overrideWithValue(cityRepository),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(
            StoredSettings(localeTag: locale, themeMode: theme),
          ),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
      ],
      child: const VaslApp(),
    ),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(VaslApp)),
  );
  // Wait for stored locale/theme settings before asserting localized content.
  await container.read(appSettingsProvider.notifier).loaded;
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('tab-2')));
  await tester.pumpAndSettle();
}

Future<void> _chooseCorrection(WidgetTester tester, String choice) async {
  final correction = find.byKey(const Key('prayer-hijri-correction'));
  await tester.scrollUntilVisible(correction, 100);
  await tester.pumpAndSettle();
  await tester.tap(correction);
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

const _androidReminderStatus = (
  supported: true,
  notificationsAllowed: true,
  exactAlarmsAllowed: false,
  batteryRestricted: true,
);

class _Reminders extends FakePrayerReminders {
  _Reminders() : super(currentStatus: _androidReminderStatus);

  final saves = <(PrayerTime, PrayerReminderMode, Duration)>[];
  final settings = <PrayerReminderRecovery>[];
  Completer<void>? holdSave;
  Completer<void>? holdSettings;
  bool failSaveAfterPersistence = false;
  bool failPreferences = false;
  bool failStatus = false;
  bool failSettings = false;
  int loads = 0;

  @override
  Future<PrayerReminderPreference> loadPreference(PrayerTime prayer) {
    loads++;
    if (failPreferences) throw StateError('preference unavailable');
    return super.loadPreference(prayer);
  }

  @override
  Future<PrayerReminderStatus> status() async {
    if (failStatus) throw StateError('status unavailable');
    return super.status();
  }

  @override
  Future<void> savePreference(
    PrayerTime prayer,
    PrayerReminderPreference preference,
  ) async {
    saves.add((prayer, preference.mode, preference.leadTime));
    await holdSave?.future;
    await super.savePreference(prayer, preference);
    if (failSaveAfterPersistence) throw StateError('reconciliation failed');
  }

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    settings.add(recovery);
    await holdSettings?.future;
    if (failSettings) throw StateError('settings unavailable');
    await super.openSettings(recovery);
  }
}

Finder _modeRow(PrayerTime prayer) =>
    find.byKey(Key('prayer-reminder-${prayer.name}'));

Future<void> _tapReminderControl(WidgetTester tester, Finder control) async {
  await tester.scrollUntilVisible(control, 120);
  final nestedButton = find.descendant(
    of: control,
    matching: find.byType(OutlinedButton),
  );
  final target = nestedButton.evaluate().isEmpty ? control : nestedButton;
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder _selectedOptionSemantics(Finder option) => find.ancestor(
  of: option,
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.selected != null,
  ),
);

Future<void> _openReminders(
  WidgetTester tester,
  _Reminders reminders, {
  bool missing = false,
  String locale = 'en',
  String theme = 'light',
}) async {
  final clock = FakeClock(DateTime.utc(2026, 12, 7));
  await _openPrayer(
    tester,
    clock,
    _Repository(clock)..missing = missing,
    reminders: reminders,
    locale: locale,
    theme: theme,
  );
  final entry = find.byKey(const Key('prayer-reminders'));
  expect(
    entry,
    findsOneWidget,
    reason: 'Prayer timetable must offer a reminders entry.',
  );
  await _tapReminderControl(tester, entry);
}

Future<void> _resumeReminderScreen(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  await tester.pump();
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}

void _reminderTests() {
  const fajr = PrayerTime.fajr;
  const dhuhr = PrayerTime.dhuhr;
  const modeOff = PrayerReminderMode.off;
  const modeVibration = PrayerReminderMode.vibration;
  const ten = Duration(minutes: 10);
  const five = Duration(minutes: 5);

  testWidgets(
    'reminders default to off and only offer the five obligatory prayers',
    (tester) async {
      final reminders = _Reminders();
      await _openReminders(tester, reminders);
      expect(_modeRow(PrayerTime.sunrise), findsNothing);
      for (final prayer in PrayerTime.values.where(
        (prayer) => prayer != PrayerTime.sunrise,
      )) {
        final saved = await reminders.loadPreference(prayer);
        expect((saved.mode, saved.leadTime), (modeOff, Duration.zero));
        final row = _modeRow(prayer);
        await tester.scrollUntilVisible(row, 120);
        expect(
          find.descendant(of: row, matching: find.text('Off')),
          findsOneWidget,
        );
        await tester.tap(row);
        await tester.pumpAndSettle();
        for (final option in [
          'Off',
          'Vibration',
          'Short adhan',
          'Full adhan',
        ]) {
          expect(
            find.descendant(
              of: find.byType(SimpleDialog),
              matching: find.text(option),
            ),
            findsOneWidget,
          );
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      expect(reminders.saves, isEmpty);
    },
  );

  testWidgets(
    'on December 7 turning Fajr off preserves its lead and leaves Dhuhr unchanged after reload',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final reminders = _Reminders();
        await reminders.savePreference(
          fajr,
          const PrayerReminderPreference(mode: modeVibration, leadTime: ten),
        );
        await reminders.savePreference(
          dhuhr,
          const PrayerReminderPreference(
            mode: PrayerReminderMode.shortAdhan,
            leadTime: five,
          ),
        );
        reminders.saves.clear();
        await _openReminders(tester, reminders);
        await _tapReminderControl(tester, _modeRow(fajr));
        final selectedVibration = find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text('Vibration'),
        );
        final selectedSemantics = _selectedOptionSemantics(selectedVibration);
        expect(selectedSemantics, findsOneWidget);
        expect(
          tester
              .getSemantics(selectedSemantics)
              .flagsCollection
              .isSelected
              .toBoolOrNull(),
          isTrue,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(SimpleDialog),
            matching: find.text('Off'),
          ),
        );
        await tester.pumpAndSettle();
        expect(reminders.saves, [(fajr, modeOff, ten)]);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await _tapReminderControl(
          tester,
          find.byKey(const Key('prayer-reminders')),
        );
        await tester.scrollUntilVisible(_modeRow(fajr), 120);
        expect(
          find.descendant(of: _modeRow(fajr), matching: find.text('Off')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(_modeRow(dhuhr), 120);
        expect(
          find.descendant(
            of: _modeRow(dhuhr),
            matching: find.text('Short adhan'),
          ),
          findsOneWidget,
        );
        final saved = await reminders.loadPreference(dhuhr);
        expect(
          (saved.mode, saved.leadTime),
          (PrayerReminderMode.shortAdhan, five),
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'reminder permissions and battery restrictions recover separately on resume',
    (tester) async {
      final reminders = _Reminders();
      await _openReminders(tester, reminders);
      expect(find.text('Notifications allowed'), findsOneWidget);
      expect(find.text('Exact alarms not allowed'), findsOneWidget);
      expect(find.text('Battery restrictions active'), findsOneWidget);
      expect(find.text('Reminder delivery is disabled.'), findsOneWidget);
      await _tapReminderControl(tester, find.text('Open exact alarm settings'));
      expect(reminders.settings, [PrayerReminderRecovery.exactAlarms]);

      reminders.currentStatus = (
        supported: true,
        notificationsAllowed: true,
        exactAlarmsAllowed: true,
        batteryRestricted: true,
      );
      await _resumeReminderScreen(tester);
      expect(find.text('Exact alarms allowed'), findsOneWidget);
      expect(find.text('Reminder delivery is disabled.'), findsNothing);
      await _tapReminderControl(tester, find.text('Open battery settings'));
      expect(reminders.settings.last, PrayerReminderRecovery.battery);

      reminders.currentStatus = (
        supported: true,
        notificationsAllowed: false,
        exactAlarmsAllowed: true,
        batteryRestricted: false,
      );
      await _resumeReminderScreen(tester);
      await _tapReminderControl(
        tester,
        find.text('Open notification settings'),
      );
      expect(reminders.settings.last, PrayerReminderRecovery.notifications);
    },
  );

  testWidgets(
    'a pending reminder row exposes the selected mode and one live progress message',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final reminders = _Reminders()..holdSave = Completer<void>();
        await _openReminders(tester, reminders);
        final row = _modeRow(fajr);
        await _tapReminderControl(tester, row);
        await tester.tap(find.text('Vibration'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        const saving = 'Saving reminder…';
        final progress = find.text(saving);
        expect(progress, findsOneWidget);
        // The visible text is unique; inspect that text's semantics node for its
        // live-region flag rather than assuming it is a separate labeled node.
        expect(
          tester.getSemantics(progress).flagsCollection.isLiveRegion,
          isTrue,
        );
        final pending = tester.getSemantics(row).getSemanticsData();
        expect(pending.label, 'Fajr');
        expect(pending.value, 'Off');
        expect(pending.hint, isNot(contains(saving)));
        expect(pending.hasAction(SemanticsAction.tap), isFalse);

        reminders.holdSave!.complete();
        await tester.pumpAndSettle();
        expect(progress, findsNothing);
        expect(tester.getSemantics(row).value, 'Vibration');
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'an in-progress reminder save blocks duplicates and a post-persistence failure can be retried',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final reminders = _Reminders()
          ..holdSave = Completer<void>()
          ..failSaveAfterPersistence = true;
        await _openReminders(tester, reminders);
        await _tapReminderControl(tester, _modeRow(fajr));
        await tester.tap(find.text('Vibration'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Saving reminder…'), findsOneWidget);
        await tester.tap(_modeRow(fajr));
        await tester.pump();
        expect(find.byType(SimpleDialog), findsNothing);
        expect(reminders.saves, [(fajr, modeVibration, Duration.zero)]);

        final loadsBeforeFailure = reminders.loads;
        reminders.holdSave!.complete();
        await tester.pumpAndSettle();
        expect(reminders.loads, greaterThan(loadsBeforeFailure));
        expect(find.text('Could not save the reminder.'), findsOneWidget);
        expect(
          find.descendant(of: _modeRow(fajr), matching: find.text('Vibration')),
          findsOneWidget,
        );

        final retry = find.byKey(const Key('prayer-reminder-retry-save'));
        await tester.scrollUntilVisible(retry, 120);
        final retryButton = find.descendant(
          of: retry,
          matching: find.byType(OutlinedButton),
        );
        expect(retryButton, findsOneWidget);
        final retrySemantics = tester
            .getSemantics(retryButton)
            .getSemanticsData();
        expect(
          retrySemantics.label,
          allOf(contains('Retry'), contains('Fajr')),
        );
        expect(retrySemantics.hasAction(SemanticsAction.tap), isTrue);

        reminders.failSaveAfterPersistence = false;
        await _tapReminderControl(tester, retry);
        expect(
          reminders.saves,
          List.filled(2, (fajr, modeVibration, Duration.zero)),
        );
        expect(find.text('Could not save the reminder.'), findsNothing);
        expect(find.text('Saving reminder…'), findsNothing);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'reminder loading and settings errors show independent recovery actions',
    (tester) async {
      final reminders = _Reminders()
        ..failPreferences = true
        ..failStatus = true;
      await _openReminders(tester, reminders);
      expect(find.text('Could not load reminder preferences.'), findsOneWidget);
      expect(find.text('Could not check reminder delivery.'), findsOneWidget);
      expect(_modeRow(fajr), findsNothing);
      reminders.failPreferences = false;
      await _tapReminderControl(
        tester,
        find.byKey(const Key('prayer-reminder-retry-preferences')),
      );
      await tester.scrollUntilVisible(_modeRow(fajr), 120);
      expect(_modeRow(fajr), findsOneWidget);

      reminders.failStatus = false;
      reminders.failSettings = true;
      await tester.drag(find.byType(ListView), const Offset(0, 700));
      await tester.pumpAndSettle();
      await _tapReminderControl(
        tester,
        find.byKey(const Key('prayer-reminder-retry-status')),
      );
      await _tapReminderControl(tester, find.text('Open exact alarm settings'));
      expect(find.text('Could not open device settings.'), findsOneWidget);
      reminders.failSettings = false;
      final pending = Completer<void>();
      reminders.holdSettings = pending;
      final action = find.text('Open exact alarm settings');
      await tester.tap(action);
      await tester.pump();
      await tester.tap(action, warnIfMissed: false);
      await tester.pump();
      expect(
        reminders.settings,
        List.filled(2, PrayerReminderRecovery.exactAlarms),
      );
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('Could not open device settings.'), findsNothing);
    },
  );

  testWidgets(
    'timetable availability failure is localized and retryable while preferences remain editable',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final clock = FakeClock(DateTime.utc(2026, 12, 7));
        final repository = _Repository(clock)..failLoad = true;
        final reminders = _Reminders();
        await _openPrayer(
          tester,
          clock,
          repository,
          reminders: reminders,
          locale: 'ru',
        );
        await _tapReminderControl(
          tester,
          find.byKey(const Key('prayer-reminders')),
        );

        final error = find.text('Не удалось загрузить расписание намазов.');
        final missing = find.text('Время намазов пока недоступно.');
        final retry = find.byKey(const Key('prayer-reminder-retry-timetable'));
        expect(error, findsOneWidget);
        expect(missing, findsNothing);
        expect(
          find.descendant(of: retry, matching: find.text('Повторить')),
          findsOneWidget,
        );
        final retryButton = find.descendant(
          of: retry,
          matching: find.byType(OutlinedButton),
        );
        expect(retryButton, findsOneWidget);
        expect(
          tester
              .getSemantics(retryButton)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );

        await _tapReminderControl(tester, _modeRow(fajr));
        await tester.tap(find.text('Вибрация'));
        await tester.pumpAndSettle();
        expect(reminders.saves, [(fajr, modeVibration, Duration.zero)]);

        await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
        await tester.pumpAndSettle();
        expect(error, findsOneWidget);
        await tester.ensureVisible(retryButton);
        await tester.pumpAndSettle();
        expect(retryButton, findsOneWidget);
        final loadsBeforeRetry = repository.loadCalls;
        repository.failLoad = false;
        await tester.tap(retryButton);
        await tester.pumpAndSettle();
        expect(repository.loadCalls, loadsBeforeRetry + 1);
        expect(error, findsNothing);
        expect(missing, findsNothing);
        expect(retry, findsNothing);
        final row = _modeRow(fajr);
        await tester.scrollUntilVisible(row, 120);
        expect(
          find.descendant(of: row, matching: find.text('Вибрация')),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'no timetable and unsupported reminder delivery are distinct from saved Off modes',
    (tester) async {
      final reminders = _Reminders()
        ..currentStatus = (
          supported: false,
          notificationsAllowed: false,
          exactAlarmsAllowed: false,
          batteryRestricted: false,
        );
      await _openReminders(tester, reminders, missing: true);
      expect(find.text('Prayer times are not available yet.'), findsOneWidget);
      expect(find.text('Could not load the prayer timetable.'), findsNothing);
      expect(
        find.byKey(const Key('prayer-reminder-retry-timetable')),
        findsNothing,
      );
      expect(
        find.text('Reminder delivery is not supported on this device.'),
        findsOneWidget,
      );
      expect(find.text('Open exact alarm settings'), findsNothing);
      expect(find.text('Open battery settings'), findsNothing);
      await _tapReminderControl(tester, _modeRow(fajr));
      await tester.tap(find.text('Vibration'));
      await tester.pumpAndSettle();
      expect(reminders.saves, [(fajr, modeVibration, Duration.zero)]);
    },
  );

  testWidgets('iOS does not offer Android reminder recovery', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final reminders = _Reminders();
    await _openReminders(tester, reminders);
    expect(find.text('Exact alarms not allowed'), findsNothing);
    expect(find.text('Battery restrictions active'), findsNothing);
    expect(find.text('Open exact alarm settings'), findsNothing);
    expect(find.text('Open battery settings'), findsNothing);
    expect(find.text('Notifications allowed'), findsOneWidget);
  });

  for (final (locale, mode, vibration, status, action) in const [
    (
      'en',
      'Off',
      'Vibration',
      'Exact alarms not allowed',
      'Open exact alarm settings',
    ),
    (
      'ru',
      'Выкл.',
      'Вибрация',
      'Точные будильники запрещены',
      'Открыть настройки точных будильников',
    ),
    (
      'uz',
      'O‘chiq',
      'Tebranish',
      'Aniq signallarga ruxsat berilmagan',
      'Aniq signal sozlamalarini ochish',
    ),
    (
      'uz_Cyrl',
      'Ўчиқ',
      'Тебраниш',
      'Аниқ сигналларга рухсат берилмаган',
      'Аниқ сигнал созламаларини очиш',
    ),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets(
        'reminder semantics in $locale $theme at 320×568 and scale 2',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(320, 568);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final semantics = tester.ensureSemantics();
          try {
            await _openReminders(
              tester,
              _Reminders(),
              locale: locale,
              theme: theme,
            );
            await tester.scrollUntilVisible(find.text(status), 120);
            expect(
              find.bySemanticsLabel(RegExp(RegExp.escape(status))),
              findsWidgets,
            );
            await tester.scrollUntilVisible(find.text(action), 120);
            expect(
              tester
                  .getSemantics(find.text(action))
                  .getSemanticsData()
                  .hasAction(SemanticsAction.tap),
              isTrue,
            );
            final row = _modeRow(fajr);
            await tester.scrollUntilVisible(row, 120);
            final node = tester.getSemantics(row);
            expect('${node.label} ${node.value}', contains(mode));
            final prayer = switch (locale) {
              'ru' => 'Фаджр',
              'uz' => 'Bomdod',
              'uz_Cyrl' => 'Бомдод',
              _ => 'Fajr',
            };
            expect(node.label, contains(prayer));
            expect(
              node.getSemanticsData().hasAction(SemanticsAction.tap),
              isTrue,
            );
            await _tapReminderControl(tester, row);
            for (final option in [mode, vibration]) {
              final label = find.descendant(
                of: find.byType(SimpleDialog),
                matching: find.text(option),
              );
              await tester.ensureVisible(label);
              await tester.pumpAndSettle();
              expect(label, findsOneWidget);
              final optionNode = tester.getSemantics(label);
              expect(optionNode.label, contains(option));
              expect(
                optionNode.getSemanticsData().hasAction(SemanticsAction.tap),
                isTrue,
              );
              final selectedSemantics = _selectedOptionSemantics(label);
              expect(selectedSemantics, findsOneWidget);
              expect(
                tester
                    .getSemantics(selectedSemantics)
                    .flagsCollection
                    .isSelected
                    .toBoolOrNull(),
                option == mode ? isTrue : isNot(isTrue),
              );
            }
            expect(tester.takeException(), isNull);
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  }
}

void main() {
  group('prayer reminders', _reminderTests);

  testWidgets('shows the daily rows and rolls today across city midnight', (
    tester,
  ) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
    await _openPrayer(tester, clock, _Repository(clock));

    expect(find.text('Tashkent'), findsOneWidget);
    expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
    expect(find.text('Hijri 26/6/1448'), findsOneWidget);
    expect(find.byKey(const Key('prayer-countdown')), findsOneWidget);
    expect(find.text('11:54:00'), findsOneWidget);
    expect(find.text('Fajr'), findsNWidgets(2));
    for (final time in ['06:09', '07:29', '12:19', '15:12', '16:57', '18:15']) {
      expect(find.text(time), findsOneWidget);
    }

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('11:53:59'), findsOneWidget);

    clock.now = _midnight;
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    expect(find.text('Hijri 26/6/1448'), findsOneWidget);
    expect(find.text('06:10:00'), findsOneWidget);
  });

  testWidgets('browses a date and returns to today', (tester) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
    await _openPrayer(tester, clock, _Repository(clock));
    await tester.tap(find.byKey(const Key('prayer-next-date')));
    await tester.pumpAndSettle();

    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    // Five daily times and three additional times are unavailable.
    expect(find.text('Unavailable'), findsNWidgets(8));
    expect(find.byKey(const Key('prayer-countdown')), findsNothing);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
    expect(find.text('11:54:00'), findsOneWidget);
  });

  testWidgets('uses unadjusted sunset and saves only the Hijri correction', (
    tester,
  ) async {
    final clock = FakeClock(_sunset.subtract(const Duration(seconds: 1)));
    final repository = _Repository(clock);
    await repository.saveSettings(
      PrayerCalculationSettings(
        method: PrayerMethod.karachi,
        offsets: {PrayerTime.maghrib: 2},
      ),
    );
    await _openPrayer(tester, clock, repository);
    expect(find.text('Hijri 25/6/1448'), findsOneWidget);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Hijri 26/6/1448'), findsOneWidget);

    await _chooseCorrection(tester, '+1 day');
    expect(find.text('Hijri 27/6/1448', skipOffstage: false), findsOneWidget);
    final saved = await repository.loadSettings();
    expect(saved.hijriCorrection, 1);
    expect(saved.method, PrayerMethod.karachi);
    expect(saved.offsets, {PrayerTime.maghrib: 2});
  });

  testWidgets('exposes a retry after load or save failure', (tester) async {
    final clock = FakeClock(_sunset);
    final repository = _Repository(clock)..failLoad = true;
    await _openPrayer(tester, clock, repository);
    expect(find.text('Could not load the prayer timetable.'), findsOneWidget);
    repository.failLoad = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    repository.failSave = true;
    await _chooseCorrection(tester, '+1 day');
    expect(
      find.text('Could not finish updating the Hijri correction.'),
      findsOneWidget,
    );
    expect((await repository.loadSettings()).hijriCorrection, 0);
  });

  testWidgets('Retry recovers after a cached city lookup failure', (
    tester,
  ) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
    final location = _CityRepository();
    await _openPrayer(tester, clock, _Repository(clock), location: location);

    final loadError = find.text('Could not load the prayer timetable.');
    expect(loadError, findsOneWidget);
    location.failLoad = false;
    await tester.pumpAndSettle();
    expect(loadError, findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Tashkent'), findsOneWidget);
    expect(find.text('11:54:00'), findsOneWidget);
    expect(loadError, findsNothing);
  });

  testWidgets('reads back the correction when a post-save refresh fails', (
    tester,
  ) async {
    final clock = FakeClock(_sunset);
    final repository = _Repository(clock)..failAfterSave = true;
    await _openPrayer(tester, clock, repository);

    await _chooseCorrection(tester, '+1 day');
    expect((await repository.loadSettings()).hijriCorrection, 1);
    expect(find.text('Hijri 27/6/1448', skipOffstage: false), findsOneWidget);
  });

  testWidgets('opens the city picker when no city is confirmed', (
    tester,
  ) async {
    final clock = FakeClock(_sunset);
    await _openPrayer(tester, clock, _Repository(clock)..missing = true);
    expect(find.text('Choose a city to see prayer times.'), findsOneWidget);
    await tester.tap(find.text('Choose a city'));
    await tester.pumpAndSettle();
    expect(find.text('Search cities'), findsOneWidget);
  });

  for (final (locale, label) in const [
    ('en', 'Next date'),
    ('ru', 'Следующая дата'),
    ('uz', 'Keyingi sana'),
    ('uz_Cyrl', 'Кейинги сана'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme has accessible date controls at large text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final clock = FakeClock(_sunset);

        await _openPrayer(
          tester,
          clock,
          _Repository(clock),
          locale: locale,
          theme: theme,
        );

        final button = tester.getSemantics(
          find.byKey(const Key('prayer-next-date')),
        );
        expect(button.label, label);
        expect(
          button.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
