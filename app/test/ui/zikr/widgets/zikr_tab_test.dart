import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/l10n/app_localizations.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';
import 'package:vasl/ui/zikr/view_models/zikr_controller.dart';
import 'package:vasl/ui/zikr/widgets/zikr_count_screen.dart';
import 'package:vasl/ui/zikr/widgets/zikr_picker_screen.dart';
import 'package:vasl/ui/zikr/widgets/zikr_row.dart';
import 'package:vasl/ui/zikr/widgets/zikr_tab.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_haptics.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

Future<void> _pumpTab(
  WidgetTester tester, {
  FakeZikrRepository? repository,
  Locale locale = const Locale('en'),
}) async {
  final container = ProviderContainer(
    overrides: [
      zikrRepositoryProvider.overrideWithValue(
        repository ?? FakeZikrRepository(),
      ),
      hapticsProvider.overrideWithValue(FakeHaptics()),
      clockProvider.overrideWithValue(
        FakeClock(DateTime(2026, 11, 30, 12)).call,
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(zikrControllerProvider.notifier).restore();

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: vaslTheme(Brightness.dark),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ZikrTab(sequences: zikrCatalog),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _touch(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.byKey(const Key('zikr-area')));
  }
  await tester.pumpAndSettle();
}

const _custom = ZikrSequence(
  id: 'custom',
  name: {'*': 'Custom phrase'},
  stages: [
    ZikrStage(
      phrase: ZikrPhrase(
        id: 'custom',
        translit: {'*': 'Custom phrase'},
        meaning: {},
        reviewed: true,
      ),
      target: 100,
    ),
  ],
);

void main() {
  testWidgets('with no open round the list is shown', (tester) async {
    await _pumpTab(tester);

    expect(find.byType(ZikrPickerScreen), findsOneWidget);
    expect(find.byType(ZikrRow), findsNWidgets(3));
    expect(find.text('After prayer'), findsOneWidget);
  });

  testWidgets('rows show the name in the current language', (tester) async {
    await _pumpTab(tester, locale: const Locale('uz'));

    expect(find.text('Namozdan keyin'), findsOneWidget);
  });

  testWidgets('choosing a zikr opens its count at 0', (tester) async {
    await _pumpTab(tester);

    await tester.tap(find.text('After prayer'));
    await tester.pumpAndSettle();

    expect(find.byType(ZikrCountScreen), findsOneWidget);
    expect(find.text('of 33'), findsOneWidget);
    expect(find.text('total 0'), findsOneWidget);
  });

  testWidgets('an open round at 21 is shown at 21', (tester) async {
    final repository = FakeZikrRepository();
    final now = DateTime(2026, 11, 30, 11);
    final round = await repository.startSession(_custom, now);
    for (var i = 0; i < 21; i++) {
      await repository.addTap(round.id, now, ZikrSource.screen);
    }

    await _pumpTab(tester, repository: repository);

    expect(find.byType(ZikrCountScreen), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
  });

  testWidgets('the list shows the open round first and returns to it', (
    tester,
  ) async {
    await _pumpTab(tester);
    await tester.tap(find.text(zikrCatalog.last.nameFor('en')));
    await tester.pumpAndSettle();
    await _touch(tester, 50);

    await tester.tap(find.byKey(const Key('zikr-list')));
    await tester.pumpAndSettle();

    expect(find.byType(ZikrRow), findsNWidgets(3));
    final first = find.byType(ZikrRow).first;
    expect(
      find.descendant(
        of: first,
        matching: find.text(zikrCatalog.last.nameFor('en')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('50')),
      findsOneWidget,
    );

    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.text('total 50'), findsOneWidget);
  });

  testWidgets('choosing another zikr starts it at 0 and keeps the taps', (
    tester,
  ) async {
    final repository = FakeZikrRepository();
    await _pumpTab(tester, repository: repository);
    await tester.tap(find.text('After prayer'));
    await tester.pumpAndSettle();
    await _touch(tester, 10);

    await tester.tap(find.byKey(const Key('zikr-list')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(zikrCatalog.last.nameFor('en')));
    await tester.pumpAndSettle();

    expect(find.text('total 0'), findsOneWidget);
    expect(await repository.dayTotals('2026-11-30', '2026-11-30'), {
      '2026-11-30': 10,
    });
  });
}
