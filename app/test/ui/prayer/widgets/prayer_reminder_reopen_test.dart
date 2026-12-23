import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/config/prayer_reminder_lifecycle.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/ui/prayer/widgets/prayer_reminders_screen.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_reminders.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

const _fajr = PrayerTime.fajr;
const _dhuhr = PrayerTime.dhuhr;
const _tenMinutes = Duration(minutes: 10);
const _fiveMinutes = Duration(minutes: 5);
const _off = PrayerReminderMode.off;
const _vibration = PrayerReminderMode.vibration;
const _shortAdhan = PrayerReminderMode.shortAdhan;

class _Reminders extends FakePrayerReminders {
  _Reminders()
    : super(
        currentStatus: (
          supported: true,
          notificationsAllowed: true,
          exactAlarmsAllowed: false,
          batteryRestricted: true,
        ),
      );

  final saves = <(PrayerTime, PrayerReminderMode, Duration)>[];
  Completer<void>? holdSave;
  bool failBeforePersistence = false;
  bool failReconciliation = false;
  bool failFajrRead = false;
  int fajrReads = 0;

  Future<void> seed() async {
    await super.savePreference(
      _fajr,
      const PrayerReminderPreference(mode: _vibration, leadTime: _tenMinutes),
    );
    await super.savePreference(
      _dhuhr,
      const PrayerReminderPreference(mode: _shortAdhan, leadTime: _fiveMinutes),
    );
  }

  Future<(PrayerReminderMode, Duration)> stored(PrayerTime prayer) async {
    final preference = await super.loadPreference(prayer);
    return (preference.mode, preference.leadTime);
  }

  @override
  Future<PrayerReminderPreference> loadPreference(PrayerTime prayer) async {
    if (prayer == _fajr) {
      fajrReads++;
      if (failFajrRead) throw StateError('Fajr preference unavailable');
    }
    return super.loadPreference(prayer);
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

  @override
  Future<void> reconcile() async {
    if (failReconciliation) throw StateError('Reconciliation failed');
    await super.reconcile();
  }
}

Future<void> _openPrayer(WidgetTester tester, _Reminders reminders) async {
  final date = DateTime.utc(2026, 12, 7);
  final city = FakePrayerLocationRepository(cities: [tashkent]);
  await city.selectCity(tashkent.id);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(FakeClock(date).call),
        prayerLocationRepositoryProvider.overrideWithValue(city),
        prayerRepositoryProvider.overrideWithValue(
          FakePrayerRepository(
            (day, _) => PrayerTimetable(
              city: tashkent,
              date: day ?? date,
              entries: {_fajr: DateTime.utc(2026, 12, 7, 0, 30)},
            ),
          ),
        ),
        prayerRemindersProvider.overrideWithValue(reminders),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(const StoredSettings(localeTag: 'en')),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
      ],
      child: PrayerReminderLifecycle(
        reconcile: reminders.reconcile,
        child: const VaslApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('tab-2')));
  await tester.pumpAndSettle();
  await _openReminders(tester);
}

Finder _row(PrayerTime prayer) =>
    find.byKey(Key('prayer-reminder-${prayer.name}'));

Finder _mode(PrayerTime prayer, String label) =>
    find.descendant(of: _row(prayer), matching: find.text(label));

Future<void> _openReminders(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('prayer-reminders')));
  await tester.pumpAndSettle();
}

Future<void> _chooseFajrOff(WidgetTester tester) async {
  await tester.scrollUntilVisible(_row(_fajr), 120);
  await tester.tap(_row(_fajr));
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: find.byType(SimpleDialog), matching: find.text('Off')),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'reopening reminders during a held save blocks another edit and shows the saved mode',
    (tester) async {
      final pending = Completer<void>();
      final reminders = _Reminders()..holdSave = pending;
      await reminders.seed();
      await _openPrayer(tester, reminders);

      await _chooseFajrOff(tester);
      expect(find.text('Saving reminder…'), findsOneWidget);
      expect(reminders.saves, [(_fajr, _off, _tenMinutes)]);
      expect(await reminders.stored(_fajr), (_vibration, _tenMinutes));

      final screen = find.byType(PrayerRemindersScreen);
      final originalRoute = tester.element(screen);
      await tester.pageBack();
      await tester.pumpAndSettle();
      // Give Riverpod a frame without a listener before opening a new route.
      await tester.pump();
      expect(screen, findsNothing);
      expect(originalRoute.mounted, isFalse);
      await _openReminders(tester);
      expect(identical(tester.element(screen), originalRoute), isFalse);
      expect(pending.isCompleted, isFalse);

      await tester.scrollUntilVisible(_row(_dhuhr), 120);
      await tester.tap(_row(_dhuhr));
      await tester.pumpAndSettle();
      expect(
        find.byType(SimpleDialog),
        findsNothing,
        reason: 'A reopened screen must not permit a competing mode edit.',
      );
      expect(find.text('Saving reminder…'), findsOneWidget);
      expect(reminders.saves, [(_fajr, _off, _tenMinutes)]);
      expect(await reminders.stored(_fajr), (_vibration, _tenMinutes));

      pending.complete();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(_row(_fajr), 120);
      expect(_mode(_fajr, 'Off'), findsOneWidget);
      expect(_mode(_fajr, 'Vibration'), findsNothing);
      expect(find.text('Saving reminder…'), findsNothing);
      expect(await reminders.stored(_fajr), (_off, _tenMinutes));
      expect(await reminders.stored(_dhuhr), (_shortAdhan, _fiveMinutes));
      await tester.scrollUntilVisible(_row(_dhuhr), 120);
      await tester.tap(_row(_dhuhr));
      await tester.pumpAndSettle();
      expect(find.byType(SimpleDialog), findsOneWidget);
    },
  );

  for (final (description, persisted, label) in const [
    ('a write failure keeps the stored mode', _vibration, 'Vibration'),
    (
      'a failed reread leaves the mode unconfirmed',
      _off,
      'Saved mode not confirmed',
    ),
  ]) {
    testWidgets('$description and permits a retry', (tester) async {
      final reminders = _Reminders();
      await reminders.seed();
      await _openPrayer(tester, reminders);
      final previousReads = reminders.fajrReads;
      final failsBeforePersistence = persisted == _vibration;
      reminders
        ..failBeforePersistence = failsBeforePersistence
        ..failReconciliation = !failsBeforePersistence
        ..failFajrRead = !failsBeforePersistence;

      await _chooseFajrOff(tester);
      expect(reminders.saves, [(_fajr, _off, _tenMinutes)]);
      expect(reminders.fajrReads, previousReads + 1);
      expect(await reminders.stored(_fajr), (persisted, _tenMinutes));
      expect(_mode(_fajr, label), findsOneWidget);
      expect(_mode(_fajr, 'Off'), findsNothing);
      expect(find.text('Could not save the reminder.'), findsOneWidget);

      reminders
        ..failBeforePersistence = false
        ..failReconciliation = false
        ..failFajrRead = false;
      final retry = find.byKey(const Key('prayer-reminder-retry-save'));
      await tester.scrollUntilVisible(retry, 120);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(reminders.saves, [
        (_fajr, _off, _tenMinutes),
        (_fajr, _off, _tenMinutes),
      ]);
      expect(await reminders.stored(_fajr), (_off, _tenMinutes));
      expect(_mode(_fajr, 'Off'), findsOneWidget);
      expect(find.text('Could not save the reminder.'), findsNothing);
      expect(retry, findsNothing);
    });
  }

  testWidgets(
    'returning from device settings reconciles through the app lifecycle',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final reminders = _Reminders();
      await reminders.seed();
      await _openPrayer(tester, reminders);
      expect(reminders.reconciliations, 3); // Two saves and app startup.
      expect(find.text('Exact alarms not allowed'), findsOneWidget);
      await tester.tap(find.text('Open exact alarm settings'));
      await tester.pumpAndSettle();
      expect(reminders.lastRecovery, PrayerReminderRecovery.exactAlarms);
      expect(reminders.reconciliations, 3);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      reminders.currentStatus = (
        supported: true,
        notificationsAllowed: true,
        exactAlarmsAllowed: true,
        batteryRestricted: true,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Exact alarms allowed'), findsOneWidget);
      expect(find.text('Exact alarms not allowed'), findsNothing);
      expect(reminders.reconciliations, 4);
    },
  );
}
