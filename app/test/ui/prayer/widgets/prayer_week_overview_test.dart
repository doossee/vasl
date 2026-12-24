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
final _afterIsha = DateTime.utc(2026, 12, 7, 14);

const _fajr = PrayerTime.fajr;
const _dhuhr = PrayerTime.dhuhr;
const _asr = PrayerTime.asr;
const _maghrib = PrayerTime.maghrib;

class _Timetable extends FakePrayerRepository {
  _Timetable()
    : super((date, _) {
        final day = date ?? _today;
        return PrayerTimetable(
          city: tashkent,
          date: day,
          entries: {
            _fajr: DateTime.utc(2026, 12, 7, 1, 10),
            PrayerTime.sunrise: DateTime.utc(2026, 12, 7, 2, 29),
            _dhuhr: DateTime.utc(2026, 12, 7, 7, 19),
            _asr: DateTime.utc(2026, 12, 7, 10, 12),
            _maghrib: DateTime.utc(2026, 12, 7, 11, 57),
            PrayerTime.isha: DateTime.utc(2026, 12, 7, 13, 15),
          },
        );
      });
}

class _Journal extends FakePrayerJournalRepository {
  _Journal({required super.clock, required super.timetable});

  bool failWeek = false;

  @override
  Future<PrayerJournalWeek> loadWeek(DateTime lastDay) async {
    if (failWeek) throw StateError('week unavailable');
    return super.loadWeek(lastDay);
  }
}

Finder _day(int index) => find.byKey(Key('prayer-week-day-$index'));

Finder _dayText(int index, String text) =>
    find.descendant(of: _day(index), matching: find.text(text));

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _seedPastWeek(_Journal journal) async {
  for (final prayer in obligatoryPrayers) {
    await journal.savePrayer(
      DateTime.utc(2026, 12, 3),
      prayer,
      PrayerMark.onTime,
    );
  }
  await journal.saveExemption(
    DateTime.utc(2026, 12, 4),
    lastExemptDay: DateTime.utc(2026, 12, 5),
  );
  await journal.savePrayer(DateTime.utc(2026, 12, 6), _fajr, PrayerMark.missed);
  await journal.savePrayer(DateTime.utc(2026, 12, 6), _dhuhr, PrayerMark.late);
  await journal.savePrayer(DateTime.utc(2026, 12, 6), _asr, PrayerMark.onTime);
  await journal.savePrayer(
    DateTime.utc(2026, 12, 6),
    _maghrib,
    PrayerMark.onTime,
  );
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
  await _press(tester, find.byKey(const Key('prayer-journal')));
}

void main() {
  testWidgets(
    'shows seven days ending on the selected day with counts and states',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await _seedPastWeek(journal);
        await journal.savePrayer(_today, _fajr, PrayerMark.onTime);
        await _openJournal(tester, journal, clock, timetable);

        for (var index = 0; index < 7; index++) {
          expect(_day(index), findsOneWidget);
        }
        expect(_dayText(0, '0 of 5'), findsOneWidget);
        expect(_dayText(3, 'Exempt'), findsOneWidget);
        expect(_dayText(5, '3 of 5'), findsOneWidget);
        expect(_dayText(6, '1 of 5'), findsOneWidget);
        expect(find.text('Day streak: 0 days'), findsOneWidget);

        final sunday = tester.getSemantics(_day(5)).getSemanticsData();
        expect(sunday.label, 'Sunday, December 6, 2026');
        expect(
          sunday.value,
          '3 of 5 completed, 1 missed, 1 not recorded, 0 not yet due',
        );
        final exempt = tester.getSemantics(_day(3)).getSemanticsData();
        expect(exempt.value, 'Exempt');
        expect(exempt.hasAction(SemanticsAction.tap), isFalse);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('distinguishes prayers not yet due from unrecorded ones today', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(DateTime.utc(2026, 12, 7, 0, 30));
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable);
      await _seedPastWeek(journal);
      await _openJournal(tester, journal, clock, timetable);

      expect(_dayText(6, 'Not yet due'), findsOneWidget);
      expect(find.text('Day streak: 0 days'), findsOneWidget);
      final today = tester.getSemantics(_day(6)).getSemanticsData();
      expect(today.label, 'Monday, December 7, 2026');
      expect(
        today.value,
        '0 of 5 completed, 0 missed, 0 not recorded, 5 not yet due',
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('the day streak counts completed days and skips exempt days', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _seedPastWeek(journal);
    for (final prayer in obligatoryPrayers) {
      await journal.savePrayer(_today, prayer, PrayerMark.onTime);
    }
    await _openJournal(tester, journal, clock, timetable);

    expect(find.text('Day streak: 1 day'), findsOneWidget);

    await _press(tester, find.byKey(const Key('prayer-journal-fajr')));
    await _press(tester, find.text('Missed'));

    expect(find.text('Day streak: 0 days'), findsOneWidget);
    expect((await journal.loadWeek(_today)).streak, 0);
  });

  testWidgets('a recorded prayer updates the overview for that day', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openJournal(tester, journal, clock, timetable);

    expect(_dayText(6, '0 of 5'), findsOneWidget);
    await _press(tester, find.byKey(const Key('prayer-journal-fajr')));
    await _press(tester, find.text('On time'));

    expect(_dayText(6, '1 of 5'), findsOneWidget);
    expect(_dayText(6, '0 of 5'), findsNothing);
    expect((await journal.loadWeek(_today)).days.last.marks, {
      _fajr: PrayerMark.onTime,
    });
  });

  testWidgets('shows a retryable overview error without hiding the journal', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable)
      ..failWeek = true;
    await _openJournal(tester, journal, clock, timetable);

    expect(find.text('Could not load the seven-day overview.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('prayer-journal-fajr')),
        matching: find.text('Not recorded'),
      ),
      findsOneWidget,
    );

    journal.failWeek = false;
    await _press(tester, find.byKey(const Key('prayer-week-retry')));

    expect(find.text('Could not load the seven-day overview.'), findsNothing);
    expect(_dayText(6, '0 of 5'), findsOneWidget);
  });

  testWidgets('localizes the overview and fits 320 × 568 dp at 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (locale, title, streak) in [
      ('en', 'Seven-day overview', 'Day streak: 0 days'),
      ('ru', 'Обзор за семь дней', 'Серия дней: 0 дней'),
      ('uz', 'Yetti kunlik ko‘rinish', 'Kunlar ketma-ketligi: 0 kun'),
      ('uz_Cyrl', 'Етти кунлик кўриниш', 'Кунлар кетма-кетлиги: 0 кун'),
    ]) {
      for (final theme in ['light', 'dark']) {
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await _seedPastWeek(journal);
        await _openJournal(
          tester,
          journal,
          clock,
          timetable,
          locale: locale,
          theme: theme,
        );

        expect(find.text(title), findsOneWidget, reason: '$locale $theme');
        expect(find.text(streak), findsOneWidget, reason: '$locale $theme');
        expect(_day(6), findsOneWidget, reason: '$locale $theme');
        expect(tester.takeException(), isNull, reason: '$locale $theme');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    }
  });
}
