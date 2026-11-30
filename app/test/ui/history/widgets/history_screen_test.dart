import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/domain/models/calendar.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/l10n/app_localizations.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';
import 'package:vasl/ui/history/widgets/history_screen.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

const _sequence = ZikrSequence(
  id: 'custom',
  name: {'*': 'Custom'},
  stages: [
    ZikrStage(
      phrase: ZikrPhrase(
        id: 'custom',
        translit: {'*': 'Custom'},
        meaning: {},
        reviewed: true,
      ),
      target: 1000,
    ),
  ],
);

Future<void> _add(ZikrRepository repository, DateTime day, int count) async {
  final round = await repository.startSession(_sequence, day);
  for (var i = 0; i < count; i++) {
    await repository.addTap(round.id, day, ZikrSource.screen);
  }
  await repository.endSession(round.id, day);
}

Future<void> _pump(
  WidgetTester tester,
  ZikrRepository repository,
  DateTime now,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 3000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        zikrRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(FakeClock(now).call),
      ],
      child: MaterialApp(
        theme: vaslTheme(Brightness.dark),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HistoryScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, HistoryRange range) async {
  await tester.tap(find.byKey(Key('range-${range.name}')));
  await tester.pumpAndSettle();
}

/// Day keys of the listed rows, in order.
List<String> _days(WidgetTester tester) => [
  for (final row in tester.widgetList<HistoryRow>(find.byType(HistoryRow)))
    dayKey(row.day.date),
];

List<int> _counts(WidgetTester tester) => [
  for (final row in tester.widgetList<HistoryRow>(find.byType(HistoryRow)))
    row.day.count,
];

void main() {
  testWidgets('a gap in the week: 33, 0, 100, the rest 0, total 133', (
    tester,
  ) async {
    final repository = FakeZikrRepository();
    await _add(repository, DateTime(2026, 11, 23, 12), 33);
    await _add(repository, DateTime(2026, 11, 25, 12), 100);

    await _pump(tester, repository, DateTime(2026, 11, 25, 13));

    expect(_counts(tester), [33, 0, 100, 0, 0, 0, 0]);
    expect(find.text('total 133'), findsOneWidget);
  });

  testWidgets('Week on Tuesday 2026-11-24 is 23 to 29 November', (
    tester,
  ) async {
    await _pump(tester, FakeZikrRepository(), DateTime(2026, 11, 24, 12));
    await _pick(tester, HistoryRange.week);

    expect(_days(tester).first, '2026-11-23');
    expect(_days(tester).last, '2026-11-29');
    expect(find.text('total 0'), findsOneWidget);
  });

  testWidgets('Month on 2026-11-24 is 1 to 30 November', (tester) async {
    await _pump(tester, FakeZikrRepository(), DateTime(2026, 11, 24, 12));
    await _pick(tester, HistoryRange.month);

    expect(_days(tester), hasLength(30));
    expect(_days(tester).first, '2026-11-01');
    expect(_days(tester).last, '2026-11-30');
  });

  testWidgets('Month in February 2028 ends on the 29th', (tester) async {
    await _pump(tester, FakeZikrRepository(), DateTime(2028, 2, 10, 12));
    await _pick(tester, HistoryRange.month);

    expect(_days(tester).last, '2028-02-29');
  });

  testWidgets('Day lists only today', (tester) async {
    final repository = FakeZikrRepository();
    await _add(repository, DateTime(2026, 11, 23, 12), 33);
    await _add(repository, DateTime(2026, 11, 24, 12), 7);

    await _pump(tester, repository, DateTime(2026, 11, 24, 13));
    await _pick(tester, HistoryRange.day);

    expect(_days(tester), ['2026-11-24']);
    expect(find.text('total 7'), findsOneWidget);
  });
}
