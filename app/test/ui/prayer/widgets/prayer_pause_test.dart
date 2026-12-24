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
            PrayerTime.sunrise: DateTime.utc(2026, 12, 7, 2, 29),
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

  final pauses = <DateTime?>[];
  final resumes = <DateTime>[];
  Completer<void>? holdPause;
  bool failPause = false;

  @override
  Future<void> saveExemption(
    DateTime firstDay, {
    DateTime? lastExemptDay,
  }) async {
    pauses.add(lastExemptDay);
    await holdPause?.future;
    if (failPause) throw StateError('pause write failed');
    await super.saveExemption(firstDay, lastExemptDay: lastExemptDay);
  }

  @override
  Future<void> resumeTracking(DateTime firstTrackedDay) async {
    resumes.add(firstTrackedDay);
    await super.resumeTracking(firstTrackedDay);
  }
}

Finder _row(PrayerTime prayer) =>
    find.byKey(Key('prayer-journal-${prayer.name}'));

Finder _day(int index) => find.byKey(Key('prayer-week-day-$index'));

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
  await _press(tester, find.byKey(const Key('prayer-journal')));
}

Future<void> _restart(
  WidgetTester tester,
  _Journal journal,
  FakeClock clock,
  _Timetable timetable,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await _openJournal(tester, journal, clock, timetable);
}

void main() {
  testWidgets('pausing today makes the day exempt with an open-sided pause', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openJournal(tester, journal, clock, timetable);

    await _press(tester, find.byKey(const Key('prayer-journal-pause')));

    expect(journal.pauses, [null]);
    expect(journal.resumes, isEmpty);
    expect((await journal.loadExemptions()).single, (
      firstDay: _today,
      lastExemptDay: null,
    ));
    expect(
      find.text('Prayer tracking is paused for this day.'),
      findsOneWidget,
    );
    expect(find.text('Paused since Monday, December 7, 2026'), findsOneWidget);
    expect(find.byKey(const Key('prayer-journal-pause')), findsNothing);
    expect(find.byKey(const Key('prayer-journal-resume')), findsOneWidget);
    for (final prayer in obligatoryPrayers) {
      expect(
        find.descendant(of: _row(prayer), matching: find.text('Exempt')),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: _day(6), matching: find.text('Exempt')),
      findsOneWidget,
    );
    expect(find.text('Day streak: 0 days'), findsOneWidget);
  });

  testWidgets('resuming from today clears the pause and restores editing', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openJournal(tester, journal, clock, timetable);
    await _press(tester, find.byKey(const Key('prayer-journal-pause')));

    await _press(tester, find.byKey(const Key('prayer-journal-resume')));
    expect(find.text('Resume from today'), findsOneWidget);
    expect(find.text('Resume from tomorrow'), findsOneWidget);
    await _press(tester, find.text('Resume from today'));

    expect(journal.resumes, [_today]);
    expect(await journal.loadExemptions(), isEmpty);
    expect(find.byKey(const Key('prayer-journal-pause')), findsOneWidget);
    expect(find.byKey(const Key('prayer-journal-resume')), findsNothing);
    expect(find.text('Prayer tracking is paused for this day.'), findsNothing);
    expect(
      find.descendant(
        of: _row(PrayerTime.fajr),
        matching: find.text('Not recorded'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('resuming from tomorrow keeps today exempt across restart', (
    tester,
  ) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openJournal(tester, journal, clock, timetable);
    await _press(tester, find.byKey(const Key('prayer-journal-pause')));

    await _press(tester, find.byKey(const Key('prayer-journal-resume')));
    await _press(tester, find.text('Resume from tomorrow'));

    final tomorrow = DateTime.utc(2026, 12, 8);
    expect(journal.resumes, [tomorrow]);
    expect(await journal.loadExemptions(), [
      (firstDay: _today, lastExemptDay: _today),
    ]);
    expect(
      find.text('Prayer tracking is paused for this day.'),
      findsOneWidget,
    );
    expect(find.text('Paused since Monday, December 7, 2026'), findsOneWidget);
    expect(find.byKey(const Key('prayer-journal-resume')), findsOneWidget);

    await _restart(tester, journal, clock, timetable);
    expect(
      find.text('Prayer tracking is paused for this day.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('prayer-journal-resume')), findsOneWidget);
    expect((await journal.loadDay(tomorrow)).isExempt, isFalse);
  });

  testWidgets('cancelling resume keeps the pause', (tester) async {
    final clock = FakeClock(_afterIsha);
    final timetable = _Timetable();
    final journal = _Journal(clock: clock.call, timetable: timetable);
    await _openJournal(tester, journal, clock, timetable);
    await _press(tester, find.byKey(const Key('prayer-journal-pause')));

    await _press(tester, find.byKey(const Key('prayer-journal-resume')));
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    expect(journal.resumes, isEmpty);
    expect(find.text('Resume from today'), findsNothing);
    expect(find.byKey(const Key('prayer-journal-resume')), findsOneWidget);
  });

  testWidgets('blocks duplicate pause saves and retries a failed pause', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final clock = FakeClock(_afterIsha);
      final timetable = _Timetable();
      final journal = _Journal(clock: clock.call, timetable: timetable)
        ..holdPause = Completer<void>()
        ..failPause = true;
      await _openJournal(tester, journal, clock, timetable);

      await tester.ensureVisible(find.byKey(const Key('prayer-journal-pause')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('prayer-journal-pause')));
      await tester.pump();

      expect(find.text('Saving the pause.'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('prayer-journal-pause')),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byKey(const Key('prayer-journal-pause')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(journal.pauses, hasLength(1));
      journal.holdPause!.complete();
      await tester.pumpAndSettle();

      expect(find.text('Could not save the pause.'), findsOneWidget);
      expect(journal.pauses, hasLength(1));

      journal.failPause = false;
      await _press(tester, find.byKey(const Key('prayer-journal-pause-retry')));

      expect(journal.pauses, hasLength(2));
      expect(find.text('Could not save the pause.'), findsNothing);
      expect(
        find.text('Prayer tracking is paused for this day.'),
        findsOneWidget,
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('localizes pause and resume and fits 320 x 568 dp at 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final (locale, pause, resume, pausedSince) in [
      ('en', 'Pause tracking', 'Resume tracking', 'Paused since'),
      ('ru', 'Приостановить учёт', 'Возобновить учёт', 'Приостановлено с'),
      (
        'uz',
        'Hisobni to‘xtatish',
        'Hisobni davom ettirish',
        'dan to‘xtatilgan',
      ),
      (
        'uz_Cyrl',
        'Ҳисобни тўхтатиш',
        'Ҳисобни давом эттириш',
        'дан тўхтатилган',
      ),
    ]) {
      for (final theme in ['light', 'dark']) {
        final clock = FakeClock(_afterIsha);
        final timetable = _Timetable();
        final journal = _Journal(clock: clock.call, timetable: timetable);
        await _openJournal(
          tester,
          journal,
          clock,
          timetable,
          locale: locale,
          theme: theme,
        );

        final pauseButton = find.byKey(const Key('prayer-journal-pause'));
        await tester.ensureVisible(pauseButton);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: pauseButton, matching: find.text(pause)),
          findsOneWidget,
          reason: '$locale $theme',
        );
        await _press(tester, pauseButton);

        final resumeButton = find.byKey(const Key('prayer-journal-resume'));
        expect(resumeButton, findsOneWidget, reason: '$locale $theme');
        expect(
          find.descendant(of: resumeButton, matching: find.text(resume)),
          findsOneWidget,
          reason: '$locale $theme',
        );
        expect(
          find.textContaining(pausedSince),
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
