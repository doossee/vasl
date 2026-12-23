import 'dart:async';
import 'dart:ui' show SemanticsAction;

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
final _yesterday = DateTime.utc(2026, 12, 6);
final _afterIsha = DateTime.utc(2026, 12, 7, 14);

const _fajr = PrayerTime.fajr;
const _dhuhr = PrayerTime.dhuhr;

class _Timetable extends FakePrayerRepository {
  _Timetable({this.omit = const {}})
    : super((date, _) {
        final day = date ?? _today;
        return PrayerTimetable(
          city: tashkent,
          date: day,
          entries: {
            for (final entry in <(PrayerTime, DateTime)>[
              (_fajr, DateTime.utc(2026, 12, 7, 1, 10)),
              (PrayerTime.sunrise, DateTime.utc(2026, 12, 7, 2, 29)),
              (_dhuhr, DateTime.utc(2026, 12, 7, 7, 19)),
              (PrayerTime.asr, DateTime.utc(2026, 12, 7, 10, 12)),
              (PrayerTime.maghrib, DateTime.utc(2026, 12, 7, 11, 57)),
              (PrayerTime.isha, DateTime.utc(2026, 12, 7, 13, 15)),
            ])
              if (!omit.contains(entry.$1)) entry.$1: entry.$2,
          },
        );
      });

  final Set<PrayerTime> omit;
}

class _Journal extends FakePrayerJournalRepository {
  _Journal({required super.clock, required super.timetable});

  final saves = <(DateTime, PrayerTime, PrayerMark)>[];
  Completer<void>? holdSave;
  bool failLoad = false;
  bool failSave = false;
  int loadCalls = 0;

  @override
  Future<PrayerJournalDay> loadDay(DateTime day) async {
    loadCalls++;
    if (failLoad) throw StateError('journal unavailable');
    return super.loadDay(day);
  }

  @override
  Future<void> savePrayer(
    DateTime day,
    PrayerTime prayer,
    PrayerMark? mark,
  ) async {
    if (mark != null) saves.add((day, prayer, mark));
    await holdSave?.future;
    if (failSave) throw StateError('journal write failed');
    await super.savePrayer(day, prayer, mark);
  }
}

Finder _row(PrayerTime prayer) =>
    find.byKey(Key('prayer-journal-${prayer.name}'));

Finder _rowText(PrayerTime prayer, String text) =>
    find.descendant(of: _row(prayer), matching: find.text(text));

Finder _dialogText(String text) =>
    find.descendant(of: find.byType(SimpleDialog), matching: find.text(text));

Finder _selectedOptionSemantics(Finder option) => find.ancestor(
  of: option,
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.selected != null,
  ),
);

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openJournal(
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
  final entry = find.byKey(const Key('prayer-journal'));
  expect(entry, findsOneWidget);
  await _press(tester, entry);
}

Future<void> _chooseMark(
  WidgetTester tester,
  PrayerTime prayer,
  String label,
) async {
  await _press(tester, _row(prayer));
  await _press(tester, _dialogText(label));
}

Future<void> _previousDay(WidgetTester tester) =>
    _press(tester, find.byKey(const Key('prayer-journal-previous-day')));

Future<void> _restartApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'records each obligatory prayer and replaces only the selected mark',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await _openJournal(tester, journal, clock, timetable);

        expect(find.text('Prayer journal'), findsOneWidget);
        expect(find.text('Monday, December 7, 2026'), findsOneWidget);
        expect(_row(PrayerTime.sunrise), findsNothing);
        for (final prayer in obligatoryPrayers) {
          expect(_rowText(prayer, 'Not recorded'), findsOneWidget);
        }
        final fajr = tester.getSemantics(_row(_fajr)).getSemanticsData();
        expect(fajr.label, 'Fajr');
        expect(fajr.value, 'Not recorded');
        expect(fajr.hasAction(SemanticsAction.tap), isTrue);

        await _press(tester, _row(_fajr));
        expect(_dialogText('On time'), findsOneWidget);
        expect(_dialogText('Late'), findsOneWidget);
        expect(_dialogText('Missed'), findsOneWidget);
        await _press(tester, _dialogText('On time'));

        expect(journal.saves, [(_today, _fajr, PrayerMark.onTime)]);
        expect(_rowText(_fajr, 'On time'), findsOneWidget);
        expect(_rowText(_fajr, 'Not recorded'), findsNothing);
        for (final prayer in obligatoryPrayers.where((p) => p != _fajr)) {
          expect(_rowText(prayer, 'Not recorded'), findsOneWidget);
        }
        expect((await journal.loadDay(_today)).marks, {
          _fajr: PrayerMark.onTime,
        });

        await _press(tester, _row(_fajr));
        final selected = _selectedOptionSemantics(_dialogText('On time'));
        expect(selected, findsOneWidget);
        expect(
          tester
              .getSemantics(selected)
              .flagsCollection
              .isSelected
              .toBoolOrNull(),
          isTrue,
        );
        await _press(tester, _dialogText('Late'));
        expect(journal.saves.last, (_today, _fajr, PrayerMark.late));
        expect(_rowText(_fajr, 'Late'), findsOneWidget);
        expect((await journal.loadDay(_today)).marks, {_fajr: PrayerMark.late});
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'correcting yesterday Fajr survives reopening and leaves today unchanged',
    (tester) async {
      final clock = FakeClock(_afterIsha);
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable);
      await journal.savePrayer(_yesterday, _fajr, PrayerMark.missed);
      await _openJournal(tester, journal, clock, timetable);

      expect(_rowText(_fajr, 'Not recorded'), findsOneWidget);
      await _previousDay(tester);
      expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
      expect(_rowText(_fajr, 'Missed'), findsOneWidget);
      expect(find.byKey(const Key('prayer-journal-today')), findsOneWidget);

      await _chooseMark(tester, _fajr, 'Late');
      expect(journal.saves.last, (_yesterday, _fajr, PrayerMark.late));
      expect(_rowText(_fajr, 'Late'), findsOneWidget);
      expect((await journal.loadDay(_yesterday)).marks, {
        _fajr: PrayerMark.late,
      });
      expect((await journal.loadDay(_today)).marks, isEmpty);

      await _restartApp(tester);
      await _openJournal(tester, journal, clock, timetable);
      expect(find.text('Monday, December 7, 2026'), findsOneWidget);
      expect(_rowText(_fajr, 'Not recorded'), findsOneWidget);
      await _previousDay(tester);
      expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
      expect(_rowText(_fajr, 'Late'), findsOneWidget);
      expect((await journal.loadDay(_today)).marks, isEmpty);

      final next = find.byKey(const Key('prayer-journal-next-day'));
      await _press(tester, next);
      expect(find.text('Monday, December 7, 2026'), findsOneWidget);
      expect(find.byKey(const Key('prayer-journal-today')), findsNothing);
      expect(
        tester
            .widget<IconButton>(
              find.descendant(of: next, matching: find.byType(IconButton)),
            )
            .onPressed,
        isNull,
      );
      await _previousDay(tester);
      await _press(tester, find.byKey(const Key('prayer-journal-today')));
      expect(find.text('Monday, December 7, 2026'), findsOneWidget);
      expect(find.byKey(const Key('prayer-journal-today')), findsNothing);
    },
  );

  testWidgets('disables future, exempt and unavailable prayers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(DateTime.utc(2026, 12, 7, 1, 20));
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable);
      await _openJournal(tester, journal, clock, timetable);

      expect(_rowText(_fajr, 'Not recorded'), findsOneWidget);
      expect(_rowText(_dhuhr, 'Not yet due'), findsOneWidget);
      final future = tester.getSemantics(_row(_dhuhr)).getSemanticsData();
      expect(future.label, 'Dhuhr');
      expect(future.value, 'Not yet due');
      expect(future.hasAction(SemanticsAction.tap), isFalse);

      await _chooseMark(tester, _fajr, 'On time');
      expect(journal.saves, [(_today, _fajr, PrayerMark.onTime)]);
      await _press(tester, _row(_dhuhr));
      expect(find.byType(SimpleDialog), findsNothing);
      expect(journal.saves, hasLength(1));

      await journal.saveExemption(_today, lastExemptDay: _today);
      await _restartApp(tester);
      await _openJournal(tester, journal, clock, timetable);
      expect(
        find.text('Prayer tracking is paused for this day.'),
        findsOneWidget,
      );
      for (final prayer in obligatoryPrayers) {
        expect(_rowText(prayer, 'Exempt'), findsOneWidget);
      }
      await _press(tester, _row(_fajr));
      expect(find.byType(SimpleDialog), findsNothing);

      final unavailableTimetable = _Timetable(omit: {_dhuhr});
      final unavailableJournal = _Journal(
        clock: clock.call,
        timetable: unavailableTimetable,
      );
      await _restartApp(tester);
      await _openJournal(
        tester,
        unavailableJournal,
        clock,
        unavailableTimetable,
      );
      expect(_rowText(_dhuhr, 'Unavailable'), findsOneWidget);
      await _press(tester, _row(_dhuhr));
      expect(find.byType(SimpleDialog), findsNothing);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('shows loading, blocks duplicate saves and retries failures', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(_afterIsha);
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable)
        ..holdSave = Completer<void>();
      await _openJournal(tester, journal, clock, timetable);

      await _press(tester, _row(_fajr));
      await tester.tap(_dialogText('On time'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final saving = find.text('Saving prayer status…');
      expect(saving, findsOneWidget);
      expect(tester.getSemantics(saving).flagsCollection.isLiveRegion, isTrue);
      final pending = tester.getSemantics(_row(_fajr)).getSemanticsData();
      expect(pending.value, 'Not recorded');
      expect(pending.hasAction(SemanticsAction.tap), isFalse);

      await tester.tap(_row(_fajr));
      await tester.pump();
      expect(find.byType(SimpleDialog), findsNothing);
      expect(journal.saves, [(_today, _fajr, PrayerMark.onTime)]);
      journal.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(saving, findsNothing);
      expect(_rowText(_fajr, 'On time'), findsOneWidget);

      journal.holdSave = null;
      journal.failSave = true;
      await _chooseMark(tester, _dhuhr, 'Late');
      expect(find.text('Could not save the prayer status.'), findsOneWidget);
      expect(_rowText(_dhuhr, 'Not recorded'), findsOneWidget);
      expect((await journal.loadDay(_today)).marks[_dhuhr], isNull);

      final retry = find.byKey(const Key('prayer-journal-retry-save'));
      await tester.ensureVisible(retry);
      await tester.pumpAndSettle();
      final retryData = tester
          .getSemantics(
            find.descendant(of: retry, matching: find.byType(OutlinedButton)),
          )
          .getSemanticsData();
      expect(retryData.label, allOf(contains('Retry'), contains('Dhuhr')));
      expect(retryData.hasAction(SemanticsAction.tap), isTrue);

      journal.failSave = false;
      await _press(tester, retry);
      expect(journal.saves.where((save) => save.$2 == _dhuhr), [
        (_today, _dhuhr, PrayerMark.late),
        (_today, _dhuhr, PrayerMark.late),
      ]);
      expect(find.text('Could not save the prayer status.'), findsNothing);
      expect(_rowText(_dhuhr, 'Late'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('shows a retryable load error and empty unrecorded rows', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable)
      ..failLoad = true;
    await _openJournal(tester, journal, clock, timetable);

    expect(find.text('Could not load the prayer journal.'), findsOneWidget);
    expect(find.byKey(const Key('prayer-journal-fajr')), findsNothing);
    final retry = find.byKey(const Key('prayer-journal-retry-load'));
    expect(retry, findsOneWidget);
    journal.failLoad = false;
    await _press(tester, retry);
    for (final prayer in obligatoryPrayers) {
      expect(_rowText(prayer, 'Not recorded'), findsOneWidget);
    }
  });

  testWidgets('localizes and fits the journal at 2x text on a small screen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (locale, title, missed, onTime, late, previous, next, today)
        in <(String, String, String, String, String, String, String, String)>[
          (
            'en',
            'Prayer journal',
            'Missed',
            'On time',
            'Late',
            'Previous day',
            'Next day',
            'Today',
          ),
          (
            'ru',
            'Дневник намаза',
            'Пропущено',
            'Вовремя',
            'С опозданием',
            'Предыдущий день',
            'Следующий день',
            'Сегодня',
          ),
          (
            'uz',
            'Namoz kundaligi',
            'O‘tkazib yuborilgan',
            'O‘z vaqtida',
            'Kechikib',
            'Oldingi kun',
            'Keyingi kun',
            'Bugun',
          ),
          (
            'uz_Cyrl',
            'Намоз кундалиги',
            'Ўтказиб юборилган',
            'Ўз вақтида',
            'Кечикиб',
            'Олдинги кун',
            'Кейинги кун',
            'Бугун',
          ),
        ]) {
      for (final theme in ['light', 'dark']) {
        await _restartApp(tester);
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await journal.savePrayer(_today, _fajr, PrayerMark.missed);
        await _openJournal(
          tester,
          journal,
          clock,
          timetable,
          locale: locale,
          theme: theme,
        );

        expect(find.text(title), findsOneWidget);
        expect(find.bySemanticsLabel(previous), findsOneWidget);
        expect(find.bySemanticsLabel(next), findsOneWidget);
        expect(_rowText(_fajr, missed), findsOneWidget);
        await _press(tester, _row(_fajr));
        expect(_dialogText(onTime), findsOneWidget);
        expect(_dialogText(late), findsOneWidget);
        expect(_dialogText(missed), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await _previousDay(tester);
        expect(find.text(today), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
    semantics.dispose();
  });
}
