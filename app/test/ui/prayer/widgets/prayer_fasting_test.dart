import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_journal_repository.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

final _today = DateTime.utc(2026, 12, 7);
final _afterIsha = DateTime.utc(2026, 12, 7, 14);

class _Timetable extends FakePrayerRepository {
  _Timetable()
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

class _Journal extends FakePrayerJournalRepository {
  _Journal({required super.clock, required super.timetable});

  final missedSaves = <(DateTime, String?)>[];
  final makeUpSaves = <(DateTime, DateTime?)>[];
  Completer<void>? holdSave;
  bool failLoad = false;
  bool failSave = false;

  @override
  Future<FastingLedger> loadFastingLedger() async {
    if (failLoad) throw StateError('ledger unavailable');
    return super.loadFastingLedger();
  }

  @override
  Future<void> saveMissedFast(DateTime missedDay, {String? reason}) async {
    await holdSave?.future;
    if (failSave) throw StateError('fasting write failed');
    missedSaves.add((missedDay, reason));
    await super.saveMissedFast(missedDay, reason: reason);
  }

  @override
  Future<void> setMakeUpDay(DateTime missedDay, DateTime? makeUpDay) async {
    await holdSave?.future;
    if (failSave) throw StateError('fasting write failed');
    makeUpSaves.add((missedDay, makeUpDay));
    await super.setMakeUpDay(missedDay, makeUpDay);
  }
}

Finder _entry(String day) => find.byKey(Key('fasting-entry-$day'));

Finder _entryText(String day, String text) =>
    find.descendant(of: _entry(day), matching: find.text(text));

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openFasting(
  WidgetTester tester,
  _Journal journal,
  FakeClock clock,
  _Timetable timetable, {
  String locale = 'en',
  String theme = 'light',
}) async {
  final city = FakePrayerLocationRepository(cities: [tashkent]);
  await city.selectCity(tashkent.id);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock.call),
        prayerRepositoryProvider.overrideWithValue(timetable),
        prayerJournalRepositoryProvider.overrideWithValue(journal),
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
  await _press(tester, find.byKey(const Key('prayer-journal')));
  await _press(tester, find.byKey(const Key('prayer-fasting')));
}

Future<void> _restart(
  WidgetTester tester,
  _Journal journal,
  FakeClock clock,
  _Timetable timetable,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await _openFasting(tester, journal, clock, timetable);
}

void main() {
  testWidgets('shows the empty ledger and adds a missed fast with a reason', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openFasting(tester, journal, clock, timetable);

    expect(find.text('Fasting ledger'), findsOneWidget);
    expect(find.text('No fasts to make up'), findsOneWidget);
    expect(find.text('No missed fasts recorded.'), findsOneWidget);
    expect(_entry('2026-12-06'), findsNothing);

    await _press(tester, find.byKey(const Key('fasting-add')));
    expect(find.text('Missed date: Sunday, December 6, 2026'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('fasting-reason')), 'Travel');
    await _press(tester, find.byKey(const Key('fasting-save')));

    expect(journal.missedSaves, [(DateTime.utc(2026, 12, 6), 'Travel')]);
    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(find.text('No missed fasts recorded.'), findsNothing);
    expect(_entry('2026-12-06'), findsOneWidget);
    expect(
      _entryText('2026-12-06', 'Sunday, December 6, 2026'),
      findsOneWidget,
    );
    expect(_entryText('2026-12-06', 'Travel'), findsOneWidget);
    expect(_entryText('2026-12-06', 'Not made up yet'), findsOneWidget);
    expect(find.byKey(const Key('fasting-make-up-2026-12-06')), findsOneWidget);

    await _restart(tester, journal, clock, timetable);
    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(_entry('2026-12-06'), findsOneWidget);
    expect(_entryText('2026-12-06', 'Travel'), findsOneWidget);
  });

  testWidgets('backdates a missed fast with the date picker and no reason', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openFasting(tester, journal, clock, timetable);

    await _press(tester, find.byKey(const Key('fasting-add')));
    await _press(tester, find.byKey(const Key('fasting-missed-date')));
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Missed date: Tuesday, December 1, 2026'), findsOneWidget);
    await _press(tester, find.byKey(const Key('fasting-save')));

    expect(journal.missedSaves, [(DateTime.utc(2026, 12, 1), null)]);
    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(_entry('2026-12-01'), findsOneWidget);
  });

  testWidgets('records a make-up and clears the outstanding balance', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await journal.saveMissedFast(DateTime.utc(2026, 3, 5));
    await _openFasting(tester, journal, clock, timetable);

    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(_entryText('2026-03-05', 'Thursday, March 5, 2026'), findsOneWidget);
    expect(_entryText('2026-03-05', 'Not made up yet'), findsOneWidget);

    await _press(tester, find.byKey(const Key('fasting-make-up-2026-03-05')));
    expect(find.text('Make-up date: Monday, December 7, 2026'), findsOneWidget);
    await _press(tester, find.byKey(const Key('fasting-save')));

    expect(journal.makeUpSaves, [(DateTime.utc(2026, 3, 5), _today)]);
    expect(find.text('No fasts to make up'), findsOneWidget);
    expect(
      _entryText('2026-03-05', 'Made up on Monday, December 7, 2026'),
      findsOneWidget,
    );
    expect(_entryText('2026-03-05', 'Not made up yet'), findsNothing);
    expect(find.byKey(const Key('fasting-undo-2026-03-05')), findsOneWidget);
    expect(find.byKey(const Key('fasting-make-up-2026-03-05')), findsNothing);

    await _restart(tester, journal, clock, timetable);
    expect(find.text('No fasts to make up'), findsOneWidget);
    expect(
      _entryText('2026-03-05', 'Made up on Monday, December 7, 2026'),
      findsOneWidget,
    );
  });

  testWidgets('undoing a make-up restores the outstanding day exactly once', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await journal.saveMissedFast(DateTime.utc(2026, 3, 5));
    await journal.setMakeUpDay(
      DateTime.utc(2026, 3, 5),
      DateTime.utc(2026, 3, 22),
    );
    journal.makeUpSaves.clear();
    await _openFasting(tester, journal, clock, timetable);

    expect(find.text('No fasts to make up'), findsOneWidget);
    expect(
      _entryText('2026-03-05', 'Made up on Sunday, March 22, 2026'),
      findsOneWidget,
    );

    final undo = find.byKey(const Key('fasting-undo-2026-03-05'));
    await tester.ensureVisible(undo);
    await tester.pumpAndSettle();
    await tester.tap(undo);
    await tester.pumpAndSettle();

    expect(journal.makeUpSaves, [(DateTime.utc(2026, 3, 5), null)]);
    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(_entryText('2026-03-05', 'Not made up yet'), findsOneWidget);
    expect(undo, findsNothing);

    await _restart(tester, journal, clock, timetable);
    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(_entryText('2026-03-05', 'Not made up yet'), findsOneWidget);
    expect(find.byKey(const Key('fasting-make-up-2026-03-05')), findsOneWidget);
  });

  testWidgets('shows a retryable load error and recovers', (tester) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable)
      ..failLoad = true;
    await _openFasting(tester, journal, clock, timetable);

    expect(find.text('Could not load the fasting ledger.'), findsOneWidget);

    journal.failLoad = false;
    await _press(tester, find.byKey(const Key('fasting-retry-load')));

    expect(find.text('Could not load the fasting ledger.'), findsNothing);
    expect(find.text('No fasts to make up'), findsOneWidget);
    expect(find.text('No missed fasts recorded.'), findsOneWidget);
  });

  testWidgets('blocks duplicate saves and retries a failed save', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await journal.saveMissedFast(DateTime.utc(2026, 3, 5));
    journal
      ..holdSave = Completer<void>()
      ..failSave = true;
    await _openFasting(tester, journal, clock, timetable);

    await _press(tester, find.byKey(const Key('fasting-make-up-2026-03-05')));
    await tester.ensureVisible(find.byKey(const Key('fasting-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fasting-save')));
    await tester.pump();
    await tester.pump();

    expect(find.text('Saving the fasting record.'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('fasting-make-up-2026-03-05')),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(
      find.byKey(const Key('fasting-make-up-2026-03-05')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(journal.makeUpSaves, isEmpty);

    journal.holdSave!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Could not save the fasting record.'), findsOneWidget);
    expect(find.text('1 fast to make up'), findsOneWidget);
    expect(journal.makeUpSaves, isEmpty);

    journal.failSave = false;
    await _press(tester, find.byKey(const Key('fasting-retry-save')));

    expect(journal.makeUpSaves, [(DateTime.utc(2026, 3, 5), _today)]);
    expect(find.text('Could not save the fasting record.'), findsNothing);
    expect(find.text('No fasts to make up'), findsOneWidget);
  });

  testWidgets('localizes the ledger and fits 320 x 568 dp at 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (locale, title, add, balance, outstanding, record, undo) in [
      (
        'en',
        'Fasting ledger',
        'Add missed fast',
        '1 fast to make up',
        'Not made up yet',
        'Record make-up',
        'Undo make-up',
      ),
      (
        'ru',
        'Дневник поста',
        'Добавить пропущенный пост',
        '1 пост нужно восполнить',
        'Ещё не восполнен',
        'Отметить восполнение',
        'Отменить восполнение',
      ),
      (
        'uz',
        'Ro‘za kundaligi',
        'O‘tkazib yuborilgan ro‘zani qo‘shish',
        '1 kun qazo ro‘za bor',
        'Hali qazo qilinmagan',
        'Qazosini belgilash',
        'Qazosini bekor qilish',
      ),
      (
        'uz_Cyrl',
        'Рўза кундалиги',
        'Ўтказиб юборилган рўзани қўшиш',
        '1 кун қазо рўза бор',
        'Ҳали қазо қилинмаган',
        'Қазосини белгилаш',
        'Қазосини бекор қилиш',
      ),
    ]) {
      for (final theme in ['light', 'dark']) {
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await journal.saveMissedFast(
          DateTime.utc(2026, 12, 6),
          reason: 'Travel',
        );
        await journal.saveMissedFast(DateTime.utc(2026, 3, 5));
        await journal.setMakeUpDay(
          DateTime.utc(2026, 3, 5),
          DateTime.utc(2026, 3, 22),
        );
        await _openFasting(
          tester,
          journal,
          clock,
          timetable,
          locale: locale,
          theme: theme,
        );

        expect(find.text(title), findsOneWidget, reason: '$locale $theme');
        expect(find.text(add), findsOneWidget, reason: '$locale $theme');
        expect(find.text(balance), findsOneWidget, reason: '$locale $theme');
        expect(
          _entryText('2026-12-06', outstanding),
          findsOneWidget,
          reason: '$locale $theme',
        );
        expect(
          _entryText('2026-12-06', record),
          findsOneWidget,
          reason: '$locale $theme',
        );
        expect(
          _entryText('2026-03-05', undo),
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
