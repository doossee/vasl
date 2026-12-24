import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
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

final _today = DateTime.utc(2026, 12, 7);
const _fajr = PrayerTime.fajr;
const _dhuhr = PrayerTime.dhuhr;
const _isha = PrayerTime.isha;
const _five = Duration(minutes: 5);
const _ten = Duration(minutes: 10);
const _fifteen = Duration(minutes: 15);
const _thirty = Duration(minutes: 30);

class _Repository extends FakePrayerRepository {
  _Repository()
    : super((date, _) {
        final day = date ?? _today;
        return PrayerTimetable(
          city: tashkent,
          date: day,
          entries: {
            PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10),
            PrayerTime.dhuhr: DateTime.utc(2026, 12, 7, 7, 19),
            PrayerTime.asr: DateTime.utc(2026, 12, 7, 10, 12),
            PrayerTime.maghrib: DateTime.utc(2026, 12, 7, 11, 57),
            PrayerTime.isha: DateTime.utc(2026, 12, 7, 13, 15),
          },
        );
      });
}

class _Reminders extends FakePrayerReminders {
  _Reminders()
    : super(
        currentStatus: (
          supported: true,
          notificationsAllowed: true,
          exactAlarmsAllowed: true,
          batteryRestricted: false,
        ),
      );

  final saves = <(PrayerTime, PrayerReminderMode, Duration)>[];
  Completer<void>? holdSave;
  bool failBeforePersistence = false;

  Future<void> seed(Map<PrayerTime, PrayerReminderPreference> values) async {
    for (final entry in values.entries) {
      await super.savePreference(entry.key, entry.value);
    }
  }

  Future<(PrayerReminderMode, Duration)> stored(PrayerTime prayer) async {
    final preference = await super.loadPreference(prayer);
    return (preference.mode, preference.leadTime);
  }

  @override
  Future<void> savePreference(
    PrayerTime prayer,
    PrayerReminderPreference preference,
  ) async {
    saves.add((prayer, preference.mode, preference.leadTime));
    await holdSave?.future;
    if (failBeforePersistence) throw StateError('Preference write failed');
    await super.savePreference(prayer, preference);
  }
}

Finder _modeRow(PrayerTime prayer) =>
    find.byKey(Key('prayer-reminder-${prayer.name}'));

Finder _timingRow(PrayerTime prayer) =>
    find.byKey(Key('prayer-reminder-timing-${prayer.name}'));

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

Future<void> _openReminders(
  WidgetTester tester,
  _Reminders reminders, {
  String locale = 'en',
  String theme = 'light',
}) async {
  final clock = FakeClock(DateTime.utc(2026, 12, 7, 14));
  final city = FakePrayerLocationRepository(cities: [tashkent]);
  await city.selectCity(tashkent.id);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock.call),
        prayerRepositoryProvider.overrideWithValue(_Repository()),
        prayerRemindersProvider.overrideWithValue(reminders),
        prayerLocationRepositoryProvider.overrideWithValue(city),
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
  await container.read(appSettingsProvider.notifier).loaded;
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('tab-2')));
  await tester.pumpAndSettle();
  await _tapReminderControl(tester, find.byKey(const Key('prayer-reminders')));
}

Future<void> _chooseTiming(
  WidgetTester tester,
  PrayerTime prayer,
  String option,
) async {
  await _tapReminderControl(tester, _timingRow(prayer));
  await tester.tap(
    find.descendant(of: find.byType(SimpleDialog), matching: find.text(option)),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('lead time subtracts from the prayer time', () {
    const preference = PrayerReminderPreference(
      mode: PrayerReminderMode.vibration,
      leadTime: _ten,
    );
    expect(
      preference.triggerFor(DateTime.utc(2026, 12, 7, 0, 30)),
      DateTime.utc(2026, 12, 7, 0, 20),
    );
  });

  testWidgets(
    'shows timing and sound per prayer and saves timing while keeping sound',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final reminders = _Reminders();
        await reminders.seed({
          _fajr: const PrayerReminderPreference(
            mode: PrayerReminderMode.vibration,
            leadTime: _ten,
          ),
          _dhuhr: const PrayerReminderPreference(
            mode: PrayerReminderMode.shortAdhan,
            leadTime: _five,
          ),
        });
        reminders.saves.clear();
        await _openReminders(tester, reminders);

        expect(
          find.descendant(
            of: _timingRow(_fajr),
            matching: find.text('Timing: 10 minutes before'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _modeRow(_fajr),
            matching: find.text('Vibration'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _timingRow(_dhuhr),
            matching: find.text('Timing: 5 minutes before'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _timingRow(_isha),
            matching: find.text('Timing: On time'),
          ),
          findsOneWidget,
        );

        final fajrTiming = tester
            .getSemantics(_timingRow(_fajr))
            .getSemanticsData();
        expect(fajrTiming.label, 'Fajr reminder timing');
        expect(fajrTiming.value, '10 minutes before');
        expect(fajrTiming.hasAction(SemanticsAction.tap), isTrue);

        await _tapReminderControl(tester, _timingRow(_isha));
        for (final option in [
          'On time',
          '5 minutes before',
          '10 minutes before',
          '15 minutes before',
          '30 minutes before',
        ]) {
          expect(
            find.descendant(
              of: find.byType(SimpleDialog),
              matching: find.text(option),
            ),
            findsOneWidget,
          );
        }
        await tester.tap(
          find.descendant(
            of: find.byType(SimpleDialog),
            matching: find.text('15 minutes before'),
          ),
        );
        await tester.pumpAndSettle();

        expect(reminders.saves, [(_isha, PrayerReminderMode.off, _fifteen)]);
        expect(await reminders.stored(_isha), (
          PrayerReminderMode.off,
          _fifteen,
        ));
        expect(
          find.descendant(
            of: _timingRow(_isha),
            matching: find.text('Timing: 15 minutes before'),
          ),
          findsOneWidget,
        );

        await _tapReminderControl(tester, _modeRow(_isha));
        await tester.tap(
          find.descendant(
            of: find.byType(SimpleDialog),
            matching: find.text('Vibration'),
          ),
        );
        await tester.pumpAndSettle();

        expect(reminders.saves.last, (
          _isha,
          PrayerReminderMode.vibration,
          _fifteen,
        ));
        expect(await reminders.stored(_isha), (
          PrayerReminderMode.vibration,
          _fifteen,
        ));
        expect(
          find.descendant(
            of: _modeRow(_isha),
            matching: find.text('Vibration'),
          ),
          findsOneWidget,
        );

        await tester.pageBack();
        await tester.pumpAndSettle();
        await _tapReminderControl(
          tester,
          find.byKey(const Key('prayer-reminders')),
        );
        expect(
          find.descendant(
            of: _timingRow(_isha),
            matching: find.text('Timing: 15 minutes before'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _modeRow(_isha),
            matching: find.text('Vibration'),
          ),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'changing timing preserves the mode and leaves other prayers unchanged',
    (tester) async {
      final reminders = _Reminders();
      await reminders.seed({
        _fajr: const PrayerReminderPreference(
          mode: PrayerReminderMode.vibration,
          leadTime: _ten,
        ),
        _dhuhr: const PrayerReminderPreference(
          mode: PrayerReminderMode.shortAdhan,
          leadTime: _five,
        ),
      });
      reminders.saves.clear();
      await _openReminders(tester, reminders);

      await _chooseTiming(tester, _fajr, '30 minutes before');
      expect(reminders.saves, [(_fajr, PrayerReminderMode.vibration, _thirty)]);
      expect(await reminders.stored(_fajr), (
        PrayerReminderMode.vibration,
        _thirty,
      ));
      expect(await reminders.stored(_dhuhr), (
        PrayerReminderMode.shortAdhan,
        _five,
      ));

      await _chooseTiming(tester, _fajr, 'On time');
      expect(reminders.saves.last, (
        _fajr,
        PrayerReminderMode.vibration,
        Duration.zero,
      ));
      expect(await reminders.stored(_fajr), (
        PrayerReminderMode.vibration,
        Duration.zero,
      ));
      expect(
        find.descendant(
          of: _timingRow(_fajr),
          matching: find.text('Timing: On time'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('a failed timing save keeps the stored timing and offers retry', (
    tester,
  ) async {
    final reminders = _Reminders();
    await reminders.seed({
      _fajr: const PrayerReminderPreference(
        mode: PrayerReminderMode.vibration,
        leadTime: _ten,
      ),
    });
    reminders.saves.clear();
    await _openReminders(tester, reminders);
    reminders.failBeforePersistence = true;

    await _chooseTiming(tester, _fajr, '30 minutes before');
    expect(reminders.saves, [(_fajr, PrayerReminderMode.vibration, _thirty)]);
    expect(await reminders.stored(_fajr), (PrayerReminderMode.vibration, _ten));
    expect(
      find.descendant(
        of: _timingRow(_fajr),
        matching: find.text('Timing: 10 minutes before'),
      ),
      findsOneWidget,
    );
    expect(find.text('Could not save the reminder.'), findsOneWidget);

    reminders.failBeforePersistence = false;
    await _tapReminderControl(
      tester,
      find.byKey(const Key('prayer-reminder-retry-save')),
    );
    expect(reminders.saves, [
      (_fajr, PrayerReminderMode.vibration, _thirty),
      (_fajr, PrayerReminderMode.vibration, _thirty),
    ]);
    expect(await reminders.stored(_fajr), (
      PrayerReminderMode.vibration,
      _thirty,
    ));
    expect(
      find.descendant(
        of: _timingRow(_fajr),
        matching: find.text('Timing: 30 minutes before'),
      ),
      findsOneWidget,
    );
    expect(find.text('Could not save the reminder.'), findsNothing);
  });

  testWidgets('blocks another timing edit while a save is pending', (
    tester,
  ) async {
    final reminders = _Reminders()..holdSave = Completer<void>();
    await reminders.seed({
      _fajr: const PrayerReminderPreference(
        mode: PrayerReminderMode.vibration,
        leadTime: _ten,
      ),
    });
    reminders.saves.clear();
    await _openReminders(tester, reminders);

    await _tapReminderControl(tester, _timingRow(_fajr));
    await tester.tap(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('30 minutes before'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Saving reminder\u2026'), findsOneWidget);
    final timingButton = find.descendant(
      of: _timingRow(_fajr),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(timingButton).onPressed, isNull);
    await tester.tap(_timingRow(_fajr), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(SimpleDialog), findsNothing);
    expect(reminders.saves, [(_fajr, PrayerReminderMode.vibration, _thirty)]);

    reminders.holdSave!.complete();
    await tester.pumpAndSettle();
    expect(await reminders.stored(_fajr), (
      PrayerReminderMode.vibration,
      _thirty,
    ));
    expect(find.text('Saving reminder\u2026'), findsNothing);
  });

  testWidgets('localizes reminder timing and fits 320 x 568 dp at 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (locale, ten, thirty, onTime) in [
      (
        'en',
        'Timing: 10 minutes before',
        '30 minutes before',
        'Timing: On time',
      ),
      ('ru', 'Время: за 10 мин', 'за 30 мин', 'Время: Вовремя'),
      ('uz', 'Vaqti: 10 daqiqa oldin', '30 daqiqa oldin', 'Vaqti: O‘z vaqtida'),
      (
        'uz_Cyrl',
        'Вақти: 10 дақиқа олдин',
        '30 дақиқа олдин',
        'Вақти: Ўз вақтида',
      ),
    ]) {
      for (final theme in ['light', 'dark']) {
        final reminders = _Reminders();
        await reminders.seed({
          _fajr: const PrayerReminderPreference(
            mode: PrayerReminderMode.vibration,
            leadTime: _ten,
          ),
        });
        await _openReminders(tester, reminders, locale: locale, theme: theme);

        await tester.scrollUntilVisible(_timingRow(_fajr), 120);
        expect(
          find.descendant(of: _timingRow(_fajr), matching: find.text(ten)),
          findsOneWidget,
          reason: '$locale $theme',
        );
        await tester.scrollUntilVisible(_timingRow(_dhuhr), 120);
        expect(
          find.descendant(of: _timingRow(_dhuhr), matching: find.text(onTime)),
          findsOneWidget,
          reason: '$locale $theme',
        );
        await _tapReminderControl(tester, _timingRow(_fajr));
        expect(
          find.descendant(
            of: find.byType(SimpleDialog),
            matching: find.text(thirty),
          ),
          findsOneWidget,
          reason: '$locale $theme',
        );
        expect(tester.takeException(), isNull, reason: '$locale $theme');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    }
  });
}
