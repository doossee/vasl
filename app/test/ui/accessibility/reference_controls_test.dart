import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/services/planner_timeline_local.dart';
import 'package:vasl/domain/models/planner_activity.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/l10n/app_localizations.dart';

import '../../../testing/fakes/fake_clock.dart';
import '../../../testing/fakes/fake_habit_analytics.dart';
import '../../../testing/fakes/fake_planner_recurrence_day.dart';
import '../../../testing/fakes/fake_planner_repository.dart';
import '../../../testing/fakes/fake_prayer_journal_repository.dart';
import '../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../testing/fakes/fake_prayer_repository.dart';
import '../../../testing/fakes/fake_settings_repository.dart';
import '../../../testing/fakes/fake_zikr_repository.dart';
import '../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

class _GatedJournal extends FakePrayerJournalRepository {
  _GatedJournal({required super.clock, required super.timetable});

  Completer<void>? gate;

  @override
  Future<void> savePrayer(
    DateTime day,
    PrayerTime prayer,
    PrayerMark? mark,
  ) async {
    await gate?.future;
    await super.savePrayer(day, prayer, mark);
  }
}

PrayerTimetable _timetable(DateTime date) => PrayerTimetable(
  city: tashkent,
  date: date,
  entries: {
    PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10),
    PrayerTime.sunrise: DateTime.utc(2026, 12, 7, 2, 29),
    PrayerTime.dhuhr: DateTime.utc(2026, 12, 7, 7, 19),
    PrayerTime.asr: DateTime.utc(2026, 12, 7, 10, 12),
    PrayerTime.maghrib: DateTime.utc(2026, 12, 7, 11, 57),
    PrayerTime.isha: DateTime.utc(2026, 12, 7, 13, 12),
  },
  nextPrayer: (prayer: PrayerTime.isha, at: DateTime.utc(2026, 12, 7, 13, 12)),
);

Future<void> _pump(
  WidgetTester tester, {
  DateTime Function()? clock,
  FakePrayerJournalRepository? journal,
  FakePlannerRepository? planner,
  LocalPlannerTimeline? timeline,
  FakePrayerRepository? prayers,
  String locale = 'en',
  String theme = 'light',
  Size size = const Size(360, 800),
  double textScale = 1,
}) async {
  final now = clock ?? FakeClock(DateTime.utc(2026, 12, 7, 14)).call;
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final city = FakePrayerLocationRepository(cities: [tashkent]);
  await city.selectCity(tashkent.id);
  final timetable =
      prayers ??
      FakePrayerRepository((_, _) => _timetable(DateTime.utc(2026, 12, 7)));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(now),
        prayerLocationRepositoryProvider.overrideWithValue(city),
        prayerRepositoryProvider.overrideWithValue(timetable),
        if (journal != null)
          prayerJournalRepositoryProvider.overrideWithValue(journal),
        if (planner != null)
          plannerRepositoryProvider.overrideWithValue(planner),
        if (timeline != null)
          plannerTimelineProvider.overrideWithValue(timeline),
        habitAnalyticsProvider.overrideWithValue(
          FakeHabitAnalytics(snapshots: {}),
        ),
        plannerRecurrenceDayProvider.overrideWithValue(
          FakePlannerRecurrenceDay(),
        ),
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
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byKey(const Key('open-habits'))));

void main() {
  final strings = {
    'en': (
      'Habits',
      'Fajr alarm',
      'Previous day',
      'Next day',
      'Pause tracking',
      'Fasting ledger',
    ),
    'ru': (
      'Привычки',
      'Будильник на Фаджр',
      'Предыдущий день',
      'Следующий день',
      'Приостановить учёт',
      'Дневник поста',
    ),
    'uz': (
      'Odatlar',
      'Bomdod budilnigi',
      'Oldingi kun',
      'Keyingi kun',
      'Hisobni to‘xtatish',
      'Ro‘za kundaligi',
    ),
    'uz_Cyrl': (
      'Одатлар',
      'Бомдод будильниги',
      'Олдинги кун',
      'Кейинги кун',
      'Ҳисобни тўхтатиш',
      'Рўза кундалиги',
    ),
  };

  for (final locale in strings.keys) {
    testWidgets('$locale: reference actions expose localized labels', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final journal = FakePrayerJournalRepository(
        clock: () => DateTime.utc(2026, 12, 7, 14),
        timetable: FakePrayerRepository(
          (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
        ),
      );
      await _pump(tester, journal: journal, locale: locale);
      final l10n = _l10n(tester);
      expect(l10n.habitCalendarTitle, strings[locale]!.$1);
      expect(l10n.fajrAlarmTitle, strings[locale]!.$2);
      expect(l10n.prayerJournalPreviousDay, strings[locale]!.$3);
      expect(l10n.prayerJournalNextDay, strings[locale]!.$4);
      expect(l10n.prayerJournalPause, strings[locale]!.$5);
      expect(l10n.fastingTitle, strings[locale]!.$6);

      expect(find.bySemanticsLabel(strings[locale]!.$1), findsOneWidget);
      await _press(tester, find.byKey(const Key('tab-2')));
      expect(find.bySemanticsLabel(strings[locale]!.$2), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.prayerPreviousDate), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.prayerNextDate), findsOneWidget);

      await _press(tester, find.byKey(const Key('prayer-journal')));
      expect(find.bySemanticsLabel(strings[locale]!.$3), findsOneWidget);
      expect(find.bySemanticsLabel(strings[locale]!.$4), findsOneWidget);
      expect(find.bySemanticsLabel(strings[locale]!.$5), findsOneWidget);
      expect(find.bySemanticsLabel(strings[locale]!.$6), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('Prayer actions follow visible tab order', (tester) async {
    final journal = FakePrayerJournalRepository(
      clock: () => DateTime.utc(2026, 12, 7, 14),
      timetable: FakePrayerRepository(
        (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
      ),
    );
    await _pump(tester, journal: journal);
    await _press(tester, find.byKey(const Key('tab-2')));

    final alarm = tester
        .widget<IconButton>(find.byKey(const Key('fajr-alarm')))
        .focusNode!;
    final reminders = tester
        .widget<OutlinedButton>(find.byKey(const Key('prayer-reminders')))
        .focusNode!;
    final journalEntry = tester
        .widget<OutlinedButton>(find.byKey(const Key('prayer-journal')))
        .focusNode!;

    alarm.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(reminders.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(journalEntry.hasFocus, isTrue);
  });

  testWidgets('Prayer journal date navigation and mark dialog return focus', (
    tester,
  ) async {
    final journal = _GatedJournal(
      clock: () => DateTime.utc(2026, 12, 7, 14),
      timetable: FakePrayerRepository(
        (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
      ),
    );
    await _pump(tester, journal: journal);
    await _press(tester, find.byKey(const Key('tab-2')));
    await _press(tester, find.byKey(const Key('prayer-journal')));

    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    await _press(tester, find.byKey(const Key('prayer-journal-previous-day')));
    expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
    await _press(tester, find.byKey(const Key('prayer-journal-next-day')));
    expect(find.text('Monday, December 7, 2026'), findsOneWidget);

    await _press(tester, find.byKey(const Key('prayer-journal-fajr')));
    journal.gate = Completer<void>();
    await _press(tester, find.text('Missed'));
    await tester.pump();
    journal.gate!.complete();
    await tester.pumpAndSettle();
    final rowButton = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const Key('prayer-journal-fajr')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(rowButton.focusNode!.hasFocus, isTrue);
  });

  testWidgets('planner quick-add sheet returns focus to its button', (
    tester,
  ) async {
    DateTime clock() => DateTime.utc(2026, 12, 9, 3);
    final activities = FakePlannerRepository();
    await activities.create((
      title: 'Walk',
      categoryKey: 'physical',
      duration: const Duration(minutes: 20),
      start: PlannerFixedStart(
        date: DateTime.utc(2026, 12, 8),
        minuteOfDay: 17 * 60,
      ),
    ));
    final prayers = FakePrayerRepository((date, _) {
      final civil = date ?? clock().add(const Duration(hours: 5));
      final day = civil.day;
      DateTime instant(int hour, int minute) =>
          DateTime.utc(civil.year, civil.month, day, hour - 5, minute);
      return PrayerTimetable(
        city: tashkent,
        date: DateTime.utc(civil.year, civil.month, day),
        entries: {
          PrayerTime.maghrib: instant(17, day == 9 ? 1 : 0),
          PrayerTime.isha: instant(18, 20),
          PrayerTime.fajr: instant(6, 10),
          PrayerTime.sunrise: instant(7, 30),
          PrayerTime.dhuhr: instant(12, 20),
          PrayerTime.asr: instant(15, 10),
        },
      );
    });
    await _pump(
      tester,
      clock: clock,
      prayers: prayers,
      planner: activities,
      timeline: LocalPlannerTimeline(activities, prayers, clock: clock),
    );
    await _press(tester, find.byKey(const Key('open-habits')));
    await _press(tester, find.byKey(const Key('open-planner-timeline')));

    final quickAdd = find.byKey(const ValueKey('planner-quick-add-maghrib'));
    await _press(tester, quickAdd);
    expect(find.byKey(const Key('planner-quick-title')), findsOneWidget);
    await _press(tester, find.text('Cancel'));

    final button = tester.widget<TextButton>(quickAdd);
    expect(button.focusNode!.hasFocus, isTrue);
  });

  for (final locale in strings.keys) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme reference screens fit 320x568 text 2.0', (
        tester,
      ) async {
        final journal = FakePrayerJournalRepository(
          clock: () => DateTime.utc(2026, 12, 7, 14),
          timetable: FakePrayerRepository(
            (_, _) => _timetable(DateTime.utc(2026, 12, 7)),
          ),
        );
        await _pump(
          tester,
          journal: journal,
          locale: locale,
          theme: theme,
          size: const Size(320, 568),
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        await _press(tester, find.byKey(const Key('tab-2')));
        expect(find.byKey(const Key('fajr-alarm')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
