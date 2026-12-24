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
}

Finder _trend(PrayerTime prayer) =>
    find.byKey(Key('prayer-trend-${prayer.name}'));

Finder _trendText(PrayerTime prayer, String text) =>
    find.descendant(of: _trend(prayer), matching: find.text(text));

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _seedWeek(_Journal journal) async {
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
  await journal.savePrayer(
    DateTime.utc(2026, 12, 6),
    PrayerTime.fajr,
    PrayerMark.missed,
  );
  await journal.savePrayer(
    DateTime.utc(2026, 12, 6),
    PrayerTime.dhuhr,
    PrayerMark.late,
  );
  await journal.savePrayer(
    DateTime.utc(2026, 12, 6),
    PrayerTime.asr,
    PrayerMark.onTime,
  );
  await journal.savePrayer(
    DateTime.utc(2026, 12, 6),
    PrayerTime.maghrib,
    PrayerMark.onTime,
  );
  await journal.savePrayer(_today, PrayerTime.fajr, PrayerMark.missed);
  for (final prayer in obligatoryPrayers.where((p) => p != PrayerTime.fajr)) {
    await journal.savePrayer(_today, prayer, PrayerMark.onTime);
  }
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
  testWidgets('shows per-prayer trends and excludes exempt days', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(_afterIsha);
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable);
      await _seedWeek(journal);
      await _openJournal(tester, journal, clock, timetable);

      expect(find.text('Prayer trends'), findsOneWidget);
      expect(find.text('Exempt days are not counted.'), findsOneWidget);
      expect(_trendText(PrayerTime.fajr, '1 of 5'), findsOneWidget);
      expect(_trendText(PrayerTime.dhuhr, '3 of 5'), findsOneWidget);
      expect(_trendText(PrayerTime.asr, '3 of 5'), findsOneWidget);
      expect(_trendText(PrayerTime.maghrib, '3 of 5'), findsOneWidget);
      expect(_trendText(PrayerTime.isha, '2 of 5'), findsOneWidget);

      final fajr = tester
          .getSemantics(_trend(PrayerTime.fajr))
          .getSemanticsData();
      expect(fajr.label, 'Fajr');
      expect(fajr.value, '1 of 5');

      expect(find.text('Fasting balance'), findsOneWidget);
      expect(find.text('No fasts to make up'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('correcting a prayer updates its trend', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(_afterIsha);
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable);
      await _seedWeek(journal);
      await _openJournal(tester, journal, clock, timetable);

      expect(_trendText(PrayerTime.fajr, '1 of 5'), findsOneWidget);
      await _press(tester, find.byKey(const Key('prayer-journal-fajr')));
      await _press(tester, find.text('Late'));

      expect(_trendText(PrayerTime.fajr, '2 of 5'), findsOneWidget);
      expect(_trendText(PrayerTime.fajr, '1 of 5'), findsNothing);
      final fajr = tester
          .getSemantics(_trend(PrayerTime.fajr))
          .getSemanticsData();
      expect(fajr.value, '2 of 5');
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('shows no tracked days when every day is exempt', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(_afterIsha);
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable);
      await journal.saveExemption(
        DateTime.utc(2026, 12, 1),
        lastExemptDay: _today,
      );
      await _openJournal(tester, journal, clock, timetable);

      expect(find.text('No tracked days'), findsNWidgets(5));
      for (final prayer in obligatoryPrayers) {
        expect(_trendText(prayer, 'No tracked days'), findsOneWidget);
      }
      final isha = tester
          .getSemantics(_trend(PrayerTime.isha))
          .getSemanticsData();
      expect(isha.label, 'Isha');
      expect(isha.value, 'No tracked days');
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('shows the fasting balance and refreshes it after a make-up', (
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
    await journal.saveMissedFast(DateTime.utc(2026, 3, 6));
    await journal.saveMissedFast(DateTime.utc(2026, 3, 7));
    await _openJournal(tester, journal, clock, timetable);

    expect(find.text('Fasting balance'), findsOneWidget);
    expect(find.text('2 fasts to make up'), findsOneWidget);

    await _press(tester, find.byKey(const Key('prayer-fasting')));
    await _press(tester, find.byKey(const Key('fasting-make-up-2026-03-06')));
    await _press(tester, find.byKey(const Key('fasting-save')));
    expect(find.text('1 fast to make up'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Fasting balance'), findsOneWidget);
    expect(find.text('1 fast to make up'), findsOneWidget);
  });

  testWidgets('localizes trends and fits 320 x 568 dp at 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (locale, title, note, dhuhr, balanceTitle, balance) in [
      (
        'en',
        'Prayer trends',
        'Exempt days are not counted.',
        '3 of 5',
        'Fasting balance',
        '1 fast to make up',
      ),
      (
        'ru',
        'Динамика намазов',
        'Освобождённые дни не учитываются.',
        '3 из 5',
        'Баланс поста',
        '1 пост нужно восполнить',
      ),
      (
        'uz',
        'Namozlar tendensiyasi',
        'Hisobdan chiqarilgan kunlar sanalmaydi.',
        '5 dan 3',
        'Qazo ro‘zalar balansi',
        '1 kun qazo ro‘za bor',
      ),
      (
        'uz_Cyrl',
        'Намозлар тенденцияси',
        'Ҳисобдан чиқарилган кунлар саналмайди.',
        '5 дан 3',
        'Қазо рўзалар баланси',
        '1 кун қазо рўза бор',
      ),
    ]) {
      for (final theme in ['light', 'dark']) {
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await _seedWeek(journal);
        await journal.saveMissedFast(DateTime.utc(2026, 3, 6));
        await _openJournal(
          tester,
          journal,
          clock,
          timetable,
          locale: locale,
          theme: theme,
        );

        expect(find.text(title), findsOneWidget, reason: '$locale $theme');
        expect(find.text(note), findsOneWidget, reason: '$locale $theme');
        expect(
          _trendText(PrayerTime.dhuhr, dhuhr),
          findsOneWidget,
          reason: '$locale $theme',
        );
        expect(
          find.text(balanceTitle),
          findsOneWidget,
          reason: '$locale $theme',
        );
        expect(find.text(balance), findsOneWidget, reason: '$locale $theme');
        expect(tester.takeException(), isNull, reason: '$locale $theme');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    }
  });
}
