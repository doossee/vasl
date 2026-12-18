import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/habit_analytics.dart';

import '../../../../testing/fakes/fake_habit_analytics.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

DateTime _december(int day) => DateTime.utc(2026, 12, day);

final _firstDay = DateTime.utc(2026, 10, 6);
final _lastDay = _december(4);
final _afterLastDay = _december(5);
final _fixtureKey = (_lastDay, AnalyticsPeriod.week);
final _entry = find.byKey(const Key('open-habits'));

HabitSummary _reflection({bool corrected = false}) => (
  seriesId: 1,
  title: 'Reflection',
  days: {
    for (
      var day = _firstDay;
      day.isBefore(_afterLastDay);
      day = day.add(const Duration(days: 1))
    )
      day: switch (day.day) {
        1 when day == _december(1) => HabitDayState.completed,
        3 when day == _december(3) =>
          corrected ? HabitDayState.missed : HabitDayState.completed,
        _ => HabitDayState.unscheduled,
      },
  },
  completionPercent: corrected ? 50 : 100,
  currentStreak: corrected ? 0 : 2,
  bestStreak: corrected ? 1 : 2,
);

HabitAnalyticsSnapshot _snapshot(
  List<HabitSummary> habits, {
  double? overallPercent,
}) => (
  habitRange: (start: _firstDay, end: _afterLastDay),
  streakRange: (start: DateTime.utc(2026, 9, 6), end: _afterLastDay),
  habits: habits,
  completionPercent: overallPercent ?? habits.firstOrNull?.completionPercent,
  current: (
    range: (start: DateTime.utc(2026, 11, 28), end: _afterLastDay),
    completedCount: 0,
    duration: Duration.zero,
    dailyAverage: Duration.zero,
    durationByCategory: const {},
  ),
  previous: null,
  categoryChanges: null,
);

class _PendingAnalytics extends FakeHabitAnalytics {
  _PendingAnalytics() : super(snapshots: {});

  final result = Completer<HabitAnalyticsSnapshot>();

  @override
  Future<HabitAnalyticsSnapshot> load(
    DateTime lastClosedDate,
    AnalyticsPeriod period,
  ) => result.future;
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeHabitAnalytics analytics, {
  String locale = 'en',
  String theme = 'light',
  bool confirmedCity = false,
}) async {
  final location = FakePrayerLocationRepository(cities: [tashkent]);
  if (confirmedCity) await location.selectCity(tashkent.id);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        habitAnalyticsProvider.overrideWithValue(analytics),
        clockProvider.overrideWithValue(
          () => confirmedCity
              ? DateTime.utc(2026, 12, 4, 20)
              : DateTime(2026, 12, 5, 12),
        ),
        prayerLocationRepositoryProvider.overrideWithValue(location),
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

Future<void> _open(WidgetTester tester) async {
  expect(_entry, findsOneWidget);
  await tester.tap(_entry);
  await tester.pumpAndSettle();
}

Finder _reflectionDays() => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      widget.properties.label != null &&
      widget.properties.label!.startsWith('Reflection, '),
);

void _expectEnglishSummary({
  required String streak,
  required String completion,
  required String active,
}) {
  for (final (label, value) in [
    ('Longest streak', streak),
    ('Completion', completion),
    ('Active habits', active),
  ]) {
    expect(find.text(label), findsOneWidget);
    expect(find.text(value), findsOneWidget);
    expect(find.bySemanticsLabel('$label, $value'), findsOneWidget);
  }
}

void main() {
  testWidgets('reads the weighted summary across all active habits', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final habit = _reflection(corrected: true);
    final reflection = (
      seriesId: habit.seriesId,
      title: habit.title,
      days: {...habit.days, _december(2): HabitDayState.completed},
      completionPercent: 200 / 3,
      currentStreak: 0,
      bestStreak: 2,
    );
    final reading = (
      seriesId: 2,
      title: 'Reading',
      days: {
        ...habit.days,
        _december(1): HabitDayState.unscheduled,
        _december(3): HabitDayState.completed,
      },
      completionPercent: 100.0,
      currentStreak: 1,
      bestStreak: 1,
    );
    await _pumpApp(
      tester,
      FakeHabitAnalytics(
        snapshots: {
          _fixtureKey: _snapshot([reading, reflection], overallPercent: 75),
        },
      ),
    );
    await _open(tester);
    _expectEnglishSummary(streak: '2 days', completion: '75%', active: '2');
    semantics.dispose();
  });

  testWidgets('shows zero percent when the only scheduled day was missed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final habit = _reflection();
    final missed = (
      seriesId: habit.seriesId,
      title: habit.title,
      days: {
        ...habit.days,
        _december(1): HabitDayState.missed,
        _december(3): HabitDayState.unscheduled,
      },
      completionPercent: 0.0,
      currentStreak: 0,
      bestStreak: 0,
    );
    await _pumpApp(
      tester,
      FakeHabitAnalytics(
        snapshots: {
          _fixtureKey: _snapshot([missed]),
        },
      ),
    );
    await _open(tester);
    _expectEnglishSummary(streak: '0 days', completion: '0%', active: '1');
    semantics.dispose();
  });

  testWidgets('shows 60 closed days and the distinct 90-day streak period', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    final habit = _reflection();
    final reading = (
      seriesId: 2,
      title: 'Reading',
      days: habit.days,
      completionPercent: habit.completionPercent,
      currentStreak: habit.currentStreak,
      bestStreak: habit.bestStreak,
    );
    await _pumpApp(
      tester,
      FakeHabitAnalytics(
        snapshots: {
          _fixtureKey: _snapshot([habit, reading]),
        },
      ),
    );
    await _open(tester);

    expect(find.text('Reflection'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('Last 60 closed days'), findsOneWidget);
    expect(find.text('90-day streak period'), findsOneWidget);
    expect(find.text('Sep 6, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(_reflectionDays(), findsNWidgets(60));
    final dates = tester.widgetList<Semantics>(_reflectionDays());
    expect(dates.first.properties.label, contains('October 6, 2026'));
    expect(dates.last.properties.label, contains('December 4, 2026'));
    expect(
      find.bySemanticsLabel('Reflection, Tuesday, December 1, 2026, Completed'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Reflection, Wednesday, December 2, 2026, Unscheduled',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Reflection, Thursday, December 3, 2026, Completed',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Reflection, Friday, December 4, 2026, Unscheduled',
      ),
      findsOneWidget,
    );
    for (final label in ['Completed', 'Missed', 'Unscheduled']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('vasl'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('uses the confirmed-city date and reloads a cleared completion', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    final analytics = FakeHabitAnalytics(
      snapshots: {
        _fixtureKey: _snapshot([_reflection()]),
      },
    );
    await _pumpApp(tester, analytics, confirmedCity: true);
    await _open(tester);
    _expectEnglishSummary(streak: '2 days', completion: '100%', active: '1');
    expect(
      find.bySemanticsLabel(
        'Reflection, Thursday, December 3, 2026, Completed',
      ),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    analytics.snapshots[_fixtureKey] = _snapshot([
      _reflection(corrected: true),
    ]);
    await _open(tester);
    _expectEnglishSummary(streak: '1 day', completion: '50%', active: '1');
    expect(
      find.bySemanticsLabel('Reflection, Thursday, December 3, 2026, Missed'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Reflection, Tuesday, December 1, 2026, Completed'),
      findsOneWidget,
    );
    expect(_reflectionDays(), findsNWidgets(60));
    semantics.dispose();
  });

  testWidgets('announces loading, then shows an empty history', (tester) async {
    final semantics = tester.ensureSemantics();
    final analytics = _PendingAnalytics();
    await _pumpApp(tester, analytics);
    expect(_entry, findsOneWidget);
    await tester.tap(_entry);
    await tester.pumpAndSettle();
    expect(find.text('Loading habits…'), findsOneWidget);
    expect(find.text('Longest streak'), findsNothing);

    // The backend omits stored series with no occurrences in the range.
    analytics.result.complete(_snapshot([]));
    await tester.pumpAndSettle();
    expect(find.text('No habit history yet.'), findsOneWidget);
    _expectEnglishSummary(
      streak: '0 days',
      completion: 'No scheduled days',
      active: '0',
    );
    expect(find.text('0%'), findsNothing);
    expect(find.text('Loading habits…'), findsNothing);
    expect(_reflectionDays(), findsNothing);
    expect(find.text('Retry'), findsNothing);
    semantics.dispose();
  });

  testWidgets('retries a failed load and renders the returned habit', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final analytics = FakeHabitAnalytics(snapshots: {});
    await _pumpApp(tester, analytics);
    await _open(tester);
    expect(find.text('Could not load habits.'), findsOneWidget);
    expect(find.text('Longest streak'), findsNothing);
    expect(find.text('No habit history yet.'), findsNothing);

    analytics.snapshots[_fixtureKey] = _snapshot([_reflection()]);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Reflection'), findsOneWidget);
    _expectEnglishSummary(streak: '2 days', completion: '100%', active: '1');
    expect(find.text('Could not load habits.'), findsNothing);
    semantics.dispose();
  });

  for (final (locale, title, completed, streak, days, completion, active) in [
    (
      'en',
      'Habits',
      'Completed',
      'Longest streak',
      '2 days',
      'Completion',
      'Active habits',
    ),
    (
      'ru',
      'Привычки',
      'Выполнено',
      'Лучшая серия',
      '2 дня',
      'Выполнение',
      'Активные привычки',
    ),
    (
      'uz',
      'Odatlar',
      'Bajarilgan',
      'Eng uzun ketma-ketlik',
      '2 kun',
      'Bajarilish',
      'Faol odatlar',
    ),
    (
      'uz_Cyrl',
      'Одатлар',
      'Бажарилган',
      'Энг узун кетма-кетлик',
      '2 кун',
      'Бажарилиш',
      'Фаол одатлар',
    ),
  ]) {
    testWidgets('$locale summary, legend and day labels fit at large text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpApp(
        tester,
        FakeHabitAnalytics(
          snapshots: {
            _fixtureKey: _snapshot([_reflection()]),
          },
        ),
        locale: locale,
        theme: locale == 'en' || locale == 'uz_Cyrl' ? 'dark' : 'light',
      );
      await _open(tester);
      expect(find.text(title), findsOneWidget);
      final vertical = find.byType(Scrollable).first;
      for (final label in [streak, completion, active]) {
        final metric = find.text(label);
        await tester.scrollUntilVisible(metric, 128, scrollable: vertical);
        await tester.pumpAndSettle();
        final viewport = tester.getRect(vertical);
        final center = tester.getCenter(metric);
        expect(
          viewport.contains(center),
          isTrue,
          reason: '$label at $center is visible in $viewport',
        );
        if (label == streak) {
          expect(find.bySemanticsLabel('$streak, $days'), findsOneWidget);
        }
      }
      await tester.scrollUntilVisible(
        find.text(completed),
        128,
        scrollable: vertical,
      );
      expect(find.text(completed), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Reflection'),
        128,
        scrollable: vertical,
      );
      final cells = tester.widgetList<Semantics>(_reflectionDays());
      expect(
        cells.where((cell) => cell.properties.label!.endsWith(completed)),
        hasLength(2),
      );
      if (locale == 'uz_Cyrl') {
        final completedDay = cells.firstWhere(
          (cell) => cell.properties.label!.endsWith(completed),
        );
        expect(
          completedDay.properties.label,
          matches(RegExp(r'^Reflection, [\d./-]+, Бажарилган$')),
        );
      }
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }
}
