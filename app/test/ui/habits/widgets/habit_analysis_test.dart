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

final _fixtureKey = (DateTime.utc(2026, 12, 4), AnalyticsPeriod.week);
const _firstWeek = {'spiritual': Duration(minutes: 14)};
const _areas = ['Physical', 'Social', 'Financial', 'Educational', 'Spiritual'];
const _empty = 'No completed activity in these five areas.';
const _error = 'Could not load analysis.';
final _entry = find.byKey(const Key('open-habit-analysis'));
final _chart = find.byKey(const Key('habit-analysis-chart'));

HabitAnalyticsSnapshot _snapshot(
  Map<String, Duration> durations, {
  AnalyticsPeriod period = AnalyticsPeriod.week,
  DateTime? through,
  ActivityTotals? previous,
  Map<String, Duration>? changes,
}) {
  final end = (through ?? _fixtureKey.$1).add(const Duration(days: 1));
  final total = durations.values.fold(
    Duration.zero,
    (sum, value) => sum + value,
  );

  return (
    habitRange: (start: DateTime.utc(2026, 10, 6), end: end),
    streakRange: (start: DateTime.utc(2026, 9, 6), end: end),
    habits: [],
    completionPercent: null,
    current: (
      range: (start: end.subtract(Duration(days: period.days)), end: end),
      completedCount: durations.length,
      duration: total,
      dailyAverage: total ~/ period.days,
      durationByCategory: durations,
    ),
    previous: previous,
    categoryChanges: changes,
  );
}

class _PendingAnalysis extends FakeHabitAnalytics {
  _PendingAnalysis() : super(snapshots: {_fixtureKey: _snapshot({})});

  final result = Completer<HabitAnalyticsSnapshot>();
  int _loads = 0;

  @override
  Future<HabitAnalyticsSnapshot> load(
    DateTime lastClosedDate,
    AnalyticsPeriod period,
  ) => _loads++ == 0 ? super.load(lastClosedDate, period) : result.future;
}

class _PendingMonth extends FakeHabitAnalytics {
  _PendingMonth()
    : super(
        snapshots: {
          _fixtureKey: _snapshot(_firstWeek),
          (_fixtureKey.$1, AnalyticsPeriod.quarter): _snapshot(
            _firstWeek,
            period: AnalyticsPeriod.quarter,
          ),
        },
      );

  final month = Completer<HabitAnalyticsSnapshot>();

  @override
  Future<HabitAnalyticsSnapshot> load(
    DateTime lastClosedDate,
    AnalyticsPeriod period,
  ) => period == AnalyticsPeriod.month
      ? month.future
      : super.load(lastClosedDate, period);
}

Future<void> _pumpHabits(
  WidgetTester tester,
  FakeHabitAnalytics analytics, {
  String locale = 'en',
  String theme = 'light',
  bool confirmedCity = false,
  DateTime? now,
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
              : now ?? DateTime(2026, 12, 5, 12),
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
  await tester.tap(find.byKey(const Key('open-habits')));
  await tester.pumpAndSettle();
}

Future<void> _openAnalysis(WidgetTester tester) async {
  expect(_entry, findsOneWidget);
  await tester.tap(_entry);
  await tester.pumpAndSettle();
}

void _expectEnglishValues(List<String> values) {
  for (final (index, label) in _areas.indexed) {
    expect(find.text(label), findsOneWidget);
    expect(
      find.bySemanticsLabel('$label, ${values[index]} min'),
      findsOneWidget,
    );
  }
}

void main() {
  testWidgets('shows five axes and readable values for the first closed week', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpHabits(
      tester,
      FakeHabitAnalytics(snapshots: {_fixtureKey: _snapshot(_firstWeek)}),
      confirmedCity: true,
    );
    await _openAnalysis(tester);

    expect(find.text('Analysis'), findsOneWidget);
    expect(find.text('Nov 28, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(find.text('Completed activities: 1'), findsOneWidget);
    expect(find.text('Total duration: 14 min'), findsOneWidget);
    expect(find.text('Daily average: 2 min'), findsOneWidget);
    expect(find.text('No records in the previous period.'), findsOneWidget);
    expect(find.text('Previous period'), findsNothing);
    expect(find.textContaining('Change:'), findsNothing);
    expect(_chart, findsOneWidget);
    expect(tester.getSize(_chart).width, greaterThan(0));
    expect(find.text('14 min'), findsOneWidget);
    expect(find.text('0 min'), findsNWidgets(4));
    _expectEnglishValues(['0', '0', '0', '0', '14']);
    expect(find.text(_empty), findsNothing);
    expect(find.text('Other time'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('switches to 30 days and retries the selected 90 days', (
    tester,
  ) async {
    final analytics = FakeHabitAnalytics(
      snapshots: {
        _fixtureKey: _snapshot(_firstWeek),
        (_fixtureKey.$1, AnalyticsPeriod.month): _snapshot(
          _firstWeek,
          period: AnalyticsPeriod.month,
        ),
      },
    );
    await _pumpHabits(tester, analytics);
    await _openAnalysis(tester);

    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(find.text('Nov 5, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(find.text('Nov 28, 2026 – Dec 4, 2026'), findsNothing);
    expect(find.text('Daily average: 0.47 min'), findsOneWidget);

    await tester.tap(find.text('90 days'));
    await tester.pumpAndSettle();
    expect(find.text(_error), findsOneWidget);
    expect(find.text('Nov 5, 2026 – Dec 4, 2026'), findsNothing);

    analytics.snapshots[(_fixtureKey.$1, AnalyticsPeriod.quarter)] = _snapshot(
      {},
      period: AnalyticsPeriod.quarter,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Sep 6, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(find.text(_empty), findsOneWidget);
  });

  testWidgets('an older response cannot replace the selected period', (
    tester,
  ) async {
    final analytics = _PendingMonth();
    await _pumpHabits(tester, analytics);
    await _openAnalysis(tester);

    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(find.text('Loading analysis…'), findsOneWidget);
    expect(find.text('Nov 28, 2026 – Dec 4, 2026'), findsNothing);

    await tester.tap(find.text('90 days'));
    await tester.pumpAndSettle();
    analytics.month.complete(_snapshot({}, period: AnalyticsPeriod.month));
    await tester.pumpAndSettle();
    expect(find.text('Sep 6, 2026 – Dec 4, 2026'), findsOneWidget);
    expect(find.text('Nov 5, 2026 – Dec 4, 2026'), findsNothing);
  });

  for (final hasCompletions in [true, false]) {
    testWidgets(
      'compares the previous week with completions: $hasCompletions',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final through = DateTime.utc(2026, 12, 11);
        final delta = hasCompletions ? 7 : 21;
        await _pumpHabits(
          tester,
          FakeHabitAnalytics(
            snapshots: {
              (through, AnalyticsPeriod.week): _snapshot(
                {'spiritual': const Duration(minutes: 21)},
                through: through,
                previous: _snapshot(hasCompletions ? _firstWeek : {}).current,
                changes: {'spiritual': Duration(minutes: delta)},
              ),
            },
          ),
          now: DateTime(2026, 12, 12, 12),
        );
        await _openAnalysis(tester);
        expect(find.text('Dec 5, 2026 – Dec 11, 2026'), findsOneWidget);
        expect(find.text('Daily average: 3 min'), findsOneWidget);
        expect(find.text('Nov 28, 2026 – Dec 4, 2026'), findsOneWidget);
        expect(
          find.text('Total duration: ${hasCompletions ? 14 : 0} min'),
          findsOneWidget,
        );
        expect(find.text('No records in the previous period.'), findsNothing);
        await tester.scrollUntilVisible(find.text('Spiritual'), 128);
        final value = 'Previous: ${hasCompletions ? 14 : 0} min';
        expect(find.text(value), findsWidgets);
        expect(find.text('Change: +$delta min'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            'Spiritual, Current: 21 min\n$value\nChange: +$delta min',
          ),
          findsOneWidget,
        );
        semantics.dispose();
      },
    );
  }

  testWidgets('groups planner keys and exposes other time below the chart', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpHabits(
      tester,
      FakeHabitAnalytics(
        snapshots: {
          _fixtureKey: _snapshot({
            'learning': const Duration(minutes: 20),
            'health': const Duration(minutes: 10),
            'other-activity': const Duration(minutes: 7),
          }),
        },
      ),
    );
    await _openAnalysis(tester);

    _expectEnglishValues(['10', '0', '0', '20', '0']);
    expect(find.text('Other time'), findsOneWidget);
    expect(find.bySemanticsLabel('Other time, 7 min'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('reopening analysis loads corrections and shows a zero week', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final analytics = FakeHabitAnalytics(
      snapshots: {_fixtureKey: _snapshot(_firstWeek)},
    );
    await _pumpHabits(tester, analytics);
    await _openAnalysis(tester);
    expect(find.text('14 min'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    analytics.snapshots[_fixtureKey] = _snapshot({});
    await _openAnalysis(tester);

    expect(find.text(_empty), findsOneWidget);
    expect(find.text('0 min'), findsNWidgets(5));
    _expectEnglishValues(['0', '0', '0', '0', '0']);
    expect(find.text(_error), findsNothing);
    semantics.dispose();
  });

  testWidgets('announces loading and renders analysis when the week arrives', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final analytics = _PendingAnalysis();
    await _pumpHabits(tester, analytics);
    await _openAnalysis(tester);

    expect(find.bySemanticsLabel('Loading analysis…'), findsOneWidget);
    expect(_chart, findsNothing);
    analytics.result.complete(_snapshot(_firstWeek));
    await tester.pumpAndSettle();
    expect(find.text('14 min'), findsOneWidget);
    expect(find.text('Loading analysis…'), findsNothing);
    semantics.dispose();
  });

  testWidgets('retries a failed request and replaces the error with values', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final analytics = FakeHabitAnalytics(snapshots: {});
    await _pumpHabits(tester, analytics);
    await _openAnalysis(tester);
    expect(find.bySemanticsLabel(_error), findsOneWidget);
    expect(_chart, findsNothing);

    analytics.snapshots[_fixtureKey] = _snapshot(_firstWeek);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    _expectEnglishValues(['0', '0', '0', '0', '14']);
    expect(find.text(_error), findsNothing);
    semantics.dispose();
  });

  testWidgets('retains time smaller than one minute', (tester) async {
    await _pumpHabits(
      tester,
      FakeHabitAnalytics(
        snapshots: {
          _fixtureKey: _snapshot({'social': const Duration(seconds: 30)}),
        },
      ),
    );
    await _openAnalysis(tester);

    expect(find.text('0.5 min'), findsOneWidget);
    expect(find.text(_empty), findsNothing);
  });

  for (final (locale, theme, title, spiritual, value, month) in [
    ('en', 'dark', 'Analysis', 'Spiritual', '14 min', '30 days'),
    ('ru', 'light', 'Анализ', 'Духовная', '14 мин', '30 дней'),
    ('uz', 'light', 'Tahlil', 'Ma’naviy', '14 daq', '30 kun'),
    ('uz_Cyrl', 'dark', 'Таҳлил', 'Маънавий', '14 дақ', '30 кун'),
  ]) {
    testWidgets('$locale shows the chart and readable values at 2× text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _pumpHabits(
        tester,
        FakeHabitAnalytics(snapshots: {_fixtureKey: _snapshot(_firstWeek)}),
        locale: locale,
        theme: theme,
      );
      expect(find.byTooltip(title), findsOneWidget);
      await _openAnalysis(tester);
      expect(find.text(title), findsOneWidget);
      expect(find.text(month), findsOneWidget);
      expect(_chart, findsOneWidget);

      final scrollable = find.byType(Scrollable);
      final row = find.bySemanticsLabel('$spiritual, $value');
      await tester.scrollUntilVisible(
        find.text(spiritual),
        128,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(row, findsOneWidget);
      expect(find.text(value), findsOneWidget);
      expect(
        tester.getRect(scrollable).contains(tester.getCenter(row)),
        isTrue,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }
}
