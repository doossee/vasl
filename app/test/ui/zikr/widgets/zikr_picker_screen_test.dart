import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/l10n/app_localizations.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';
import 'package:vasl/ui/zikr/view_models/zikr_controller.dart';
import 'package:vasl/ui/zikr/widgets/custom_zikr_form.dart';
import 'package:vasl/ui/zikr/widgets/zikr_count_screen.dart';
import 'package:vasl/ui/zikr/widgets/zikr_row.dart';
import 'package:vasl/ui/zikr/widgets/zikr_tab.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_haptics.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

const _phrase = 'Субханаллахи ва бихамдихи';

ZikrSequence _custom(String name, {String? arabic}) => ZikrSequence(
  id: 'custom_1',
  name: {'*': name},
  stages: [
    ZikrStage(
      phrase: ZikrPhrase(
        id: 'custom_1',
        arabic: arabic,
        translit: {'*': name},
        meaning: const {},
        reviewed: true,
      ),
      target: 100,
    ),
  ],
);

class _FailingRepository extends FakeZikrRepository {
  @override
  Future<void> saveCustom(ZikrSequence s) async => throw StateError('full');
}

Future<FakeZikrRepository> _pumpTab(
  WidgetTester tester, {
  FakeZikrRepository? repository,
  Brightness brightness = Brightness.dark,
  List<ZikrSequence> sequences = zikrCatalog,
}) async {
  final repo = repository ?? FakeZikrRepository();
  final container = ProviderContainer(
    overrides: [
      zikrRepositoryProvider.overrideWithValue(repo),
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
        theme: vaslTheme(brightness),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ZikrTab(sequences: sequences),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _openForm(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.byKey(const Key('zikr-new')), 100);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('zikr-new')));
  await tester.pumpAndSettle();
}

Future<void> _save(
  WidgetTester tester,
  String phrase,
  String target, {
  String? arabic,
}) async {
  await tester.enterText(find.byKey(const Key('custom-phrase')), phrase);
  if (arabic != null) {
    await tester.enterText(find.byKey(const Key('custom-arabic')), arabic);
  }
  await tester.enterText(find.byKey(const Key('custom-target')), target);
  await tester.tap(find.byKey(const Key('custom-save')));
  await tester.pumpAndSettle();
}

Future<void> _openList(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('zikr-list')));
  await tester.pumpAndSettle();
}

void main() {
  group('Requirement: Custom zikr', () {
    testWidgets('a valid one opens "of 100" and is in the list', (
      tester,
    ) async {
      final repository = await _pumpTab(tester);
      await _openForm(tester);

      await _save(tester, _phrase, '100');

      expect(find.byType(ZikrCountScreen), findsOneWidget);
      expect(find.text('of 100'), findsOneWidget);
      expect(await repository.customSequences(), hasLength(1));

      await _openList(tester);
      expect(find.text(_phrase), findsOneWidget);
    });

    testWidgets('two zikrs saved at the same instant are both kept', (
      tester,
    ) async {
      final repository = await _pumpTab(tester);
      await _openForm(tester);
      await _save(tester, 'One', '10');
      await _openList(tester);
      await _openForm(tester);
      await _save(tester, 'Two', '20');

      expect(await repository.customSequences(), hasLength(2));
    });

    for (final phrase in ['', '   ']) {
      testWidgets('phrase "$phrase" shows an error and saves nothing', (
        tester,
      ) async {
        final repository = await _pumpTab(tester);
        await _openForm(tester);

        await _save(tester, phrase, '100');

        expect(find.text('Enter a phrase'), findsOneWidget);
        expect(find.byType(CustomZikrForm), findsOneWidget);
        expect(await repository.customSequences(), isEmpty);
      });
    }

    for (final target in ['0', '100000', 'abc', '']) {
      testWidgets('target "$target" shows an error and saves nothing', (
        tester,
      ) async {
        final repository = await _pumpTab(tester);
        await _openForm(tester);

        await _save(tester, _phrase, target);

        expect(find.text('A number from 1 to 99999'), findsOneWidget);
        expect(await repository.customSequences(), isEmpty);
      });
    }

    for (final phrase in ['سُبْحَانَ اللّٰهِ', 'a' * 200]) {
      testWidgets('a ${phrase.length}-character phrase with target " 99999 " '
          'is saved', (tester) async {
        final repository = await _pumpTab(tester);
        await _openForm(tester);

        await _save(tester, phrase, ' 99999 ');

        final saved = (await repository.customSequences()).single;
        expect(saved.nameFor('en'), phrase);
        expect(saved.targets, [99999]);
        expect(saved.stages.single.phrase.reviewed, isTrue);
      });
    }

    testWidgets('a failed save keeps the form and shows a message', (
      tester,
    ) async {
      await _pumpTab(tester, repository: _FailingRepository());
      await _openForm(tester);

      await _save(tester, _phrase, '100');

      expect(find.byType(CustomZikrForm), findsOneWidget);
      expect(find.textContaining('Check free space'), findsOneWidget);
      expect(find.text(_phrase), findsOneWidget);
    });

    testWidgets('storage that cannot open shows a message and Save stays '
        'usable', (tester) async {
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          zikrRepositoryProvider.overrideWith(
            (ref) => throw ArgumentError('no database'),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: vaslTheme(Brightness.dark),
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CustomZikrForm(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _save(tester, _phrase, '100');

      expect(find.textContaining('Check free space'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('custom-save')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('it can be created when nothing is listed', (tester) async {
      await _pumpTab(tester, sequences: const []);

      expect(find.byType(ZikrRow), findsNothing);
      await _openForm(tester);
      await _save(tester, _phrase, '100');

      expect(find.text('of 100'), findsOneWidget);
    });

    testWidgets('ready-made Arabic phrases show in the list rows', (
      tester,
    ) async {
      await _pumpTab(tester);

      final afterPrayer = find.byKey(const Key('zikr-after_prayer'));
      for (final stage in zikrCatalog.first.stages) {
        expect(
          find.descendant(
            of: afterPrayer,
            matching: find.text(stage.phrase.arabic!),
          ),
          findsOneWidget,
        );
      }
      final tahlil = find.byKey(const Key('zikr-la_ilaha_illallah'));
      expect(
        find.descendant(
          of: tahlil,
          matching: find.text(zikrCatalog[1].stages.single.phrase.arabic!),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the Arabic field is saved and shown in list and count', (
      tester,
    ) async {
      const arabic = 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ';
      final repository = await _pumpTab(tester);
      await _openForm(tester);

      await _save(tester, 'Subhanallahi wa bihamdihi', '100', arabic: arabic);

      expect(find.byType(ZikrCountScreen), findsOneWidget);
      expect(find.text(arabic), findsOneWidget);
      final saved = (await repository.customSequences()).single;
      expect(saved.stages.single.phrase.arabic, arabic);

      await _openList(tester);
      await tester.scrollUntilVisible(
        find.text('Subhanallahi wa bihamdihi'),
        100,
      );
      expect(find.text(arabic), findsOneWidget);
    });

    testWidgets('the Arabic field is optional and trimmed', (tester) async {
      final repository = await _pumpTab(tester);
      await _openForm(tester);

      await _save(tester, 'No Arabic', '10', arabic: '   ');

      expect(
        (await repository.customSequences()).single.stages.single.phrase.arabic,
        isNull,
      );

      await _openList(tester);
      await _openForm(tester);
      await _save(tester, 'With Arabic', '10', arabic: '  سُبْحَانَ اللّٰهِ  ');
      expect(
        (await repository.customSequences()).last.stages.single.phrase.arabic,
        'سُبْحَانَ اللّٰهِ',
      );
    });
  });

  group('Requirement: Deleting a custom zikr', () {
    Future<FakeZikrRepository> pumpWithOne(WidgetTester tester) async {
      final repository = FakeZikrRepository();
      await repository.saveCustom(_custom('Mine'));
      return _pumpTab(tester, repository: repository);
    }

    testWidgets('ready-made zikrs cannot be deleted', (tester) async {
      await _pumpTab(tester);

      expect(find.byIcon(Icons.delete_outlined), findsNothing);
    });

    testWidgets('Cancel keeps it', (tester) async {
      final repository = await pumpWithOne(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('zikr-delete-custom_1')),
        100,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('zikr-delete-custom_1')));
      await tester.pumpAndSettle();
      expect(find.text('Delete “Mine”?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Mine'), findsOneWidget);
      expect(await repository.customSequences(), hasLength(1));
    });

    testWidgets('Delete removes it', (tester) async {
      final repository = await pumpWithOne(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('zikr-delete-custom_1')),
        100,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('zikr-delete-custom_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Mine'), findsNothing);
      expect(await repository.customSequences(), isEmpty);
    });

    testWidgets('a round in progress at 40 still shows 40', (tester) async {
      final repository = FakeZikrRepository();
      final now = DateTime(2026, 11, 30, 11);
      await repository.saveCustom(_custom('Mine'));
      final round = await repository.startSession(_custom('Mine'), now);
      for (var i = 0; i < 40; i++) {
        await repository.addTap(round.id, now, ZikrSource.screen);
      }
      await _pumpTab(tester, repository: repository);
      await _openList(tester);

      await tester.tap(find.byKey(const Key('zikr-delete-custom_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('zikr-delete-custom_1')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ZikrRow).first,
          matching: find.text('40'),
        ),
        findsOneWidget,
      );
      expect(await repository.dayTotals('2026-11-30', '2026-11-30'), {
        '2026-11-30': 40,
      });
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}: 320×568 at text scale 2.0 with a '
        '200-character name does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(640, 1136);
      addTearDown(tester.view.reset);
      final repository = FakeZikrRepository();
      final name = 'word ' * 40;
      await repository.saveCustom(
        _custom(name, arabic: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ'),
      );

      await _pumpTab(
        tester,
        repository: repository,
        brightness: brightness,
        sequences: const [],
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('zikr-delete-custom_1')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await _openForm(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
