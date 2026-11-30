import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/domain/models/zikr_progress.dart';
import 'package:vasl/l10n/app_localizations.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';
import 'package:vasl/ui/core/theme/vasl_tokens.dart';
import 'package:vasl/ui/zikr/view_models/zikr_controller.dart';
import 'package:vasl/ui/zikr/widgets/zikr_count_screen.dart';

import '../../../../testing/fakes/fake_zikr_controller.dart';

final _afterPrayer = zikrCatalog.firstWhere((s) => s.id == 'after_prayer');

ZikrState _stateAt(
  ZikrSequence sequence,
  int total, {
  bool saveFailed = false,
}) {
  return ZikrState(
    sequence: sequence,
    progress: progressFor(sequence.targets, total),
    saveFailed: saveFailed,
  );
}

Future<void> _pumpCount(
  WidgetTester tester, {
  ZikrState? state,
  Brightness brightness = Brightness.dark,
  Size size = const Size(360, 800),
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  final controller = FakeZikrController(
    initialState: state ?? _stateAt(_afterPrayer, 0),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [zikrControllerProvider.overrideWith(() => controller)],
      child: MaterialApp(
        theme: vaslTheme(brightness),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ZikrCountScreen(),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _touch(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.byKey(const Key('zikr-area')));
  }
  await tester.pump();
}

void main() {
  group('Requirement: Count every touch', () {
    testWidgets('one touch counts 1', (tester) async {
      await _pumpCount(tester);

      await _touch(tester, 1);

      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('thirty touches count 30', (tester) async {
      await _pumpCount(tester);

      await _touch(tester, 30);

      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('two fingers at once count 2', (tester) async {
      await _pumpCount(tester);
      final center = tester.getCenter(find.byKey(const Key('zikr-area')));

      final first = await tester.startGesture(
        center - const Offset(40, 0),
        pointer: 1,
      );
      final second = await tester.startGesture(
        center + const Offset(40, 0),
        pointer: 2,
      );
      await first.up();
      await second.up();
      await tester.pump();

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('−1 at 5 shows 4 and adds no touch', (tester) async {
      await _pumpCount(tester);
      await _touch(tester, 5);

      await tester.tap(find.byKey(const Key('zikr-undo')));
      await tester.pump();

      expect(find.text('4'), findsOneWidget);
      expect(find.text('total 4'), findsOneWidget);
    });
  });

  group('Requirement: Stages of a sequence', () {
    testWidgets('after 33 touches the second phrase and 0 of 33 are shown', (
      tester,
    ) async {
      await _pumpCount(tester);

      await _touch(tester, 33);

      final second = _afterPrayer.stages[1].phrase;
      expect(find.text(second.arabic!), findsOneWidget);
      expect(find.text(second.translitFor('en')), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('of 33'), findsOneWidget);
    });

    testWidgets(
      'at 100 it shows 34 of 34 and done; the next touch starts a new '
      'round at 1',
      (tester) async {
        await _pumpCount(tester, state: _stateAt(_afterPrayer, 99));
        expect(find.text('Zikr complete'), findsNothing);

        await _touch(tester, 1);
        expect(find.text('34'), findsOneWidget);
        expect(find.text('of 34'), findsOneWidget);
        expect(find.text('Zikr complete'), findsOneWidget);

        await _touch(tester, 1);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('of 33'), findsOneWidget);
        expect(find.text('Zikr complete'), findsNothing);
      },
    );

    testWidgets('stage bars are filled by the progress of each stage', (
      tester,
    ) async {
      await _pumpCount(tester, state: _stateAt(_afterPrayer, 50));

      final fills = find.descendant(
        of: find.byType(FractionallySizedBox),
        matching: find.byType(DecoratedBox),
      );
      final sizes = [for (var i = 0; i < 3; i++) tester.getSize(fills.at(i))];

      expect(sizes.map((size) => size.height), everyElement(VaslSpace.s4));
      expect(sizes[1].width, closeTo(sizes[0].width * 17 / 33, 0.01));
      expect(sizes[2].width, 0);
    });
  });

  group('Requirement: Source of each touch', () {
    testWidgets('screen touches show the source "screen"', (tester) async {
      await _pumpCount(tester);

      expect(find.text('screen'), findsOneWidget);
    });
  });

  group('Requirement: Save failure is visible', () {
    testWidgets('saveFailed shows the free space message', (tester) async {
      await _pumpCount(
        tester,
        state: _stateAt(_afterPrayer, 4, saveFailed: true),
      );

      expect(
        find.text("Couldn't save the count. Check free space."),
        findsOneWidget,
      );
    });
  });

  group('Requirement: Readable for everyone', () {
    final phrase = ('Subhanallahi wa bihamdihi ' * 8).substring(0, 200);
    final custom = ZikrSequence(
      id: 'custom',
      name: {'*': phrase},
      stages: [
        ZikrStage(
          phrase: ZikrPhrase(
            id: 'custom',
            translit: {'*': phrase},
            meaning: const {},
            reviewed: true,
          ),
          target: 99999,
        ),
      ],
    );

    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name}: 320×568 at text scale 2.0 with a '
          '200-character phrase does not overflow', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await _pumpCount(
          tester,
          state: _stateAt(custom, 99998, saveFailed: true),
          brightness: brightness,
          size: const Size(320, 568),
        );

        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const Key('zikr-undo')).hitTestable(),
          findsOneWidget,
        );
      });
    }

    testWidgets('the number reads "12 of 33" to a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpCount(tester, state: _stateAt(_afterPrayer, 12));

      expect(find.bySemanticsLabel('12 of 33'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('−1 is at least 48×48 and outside the counting area', (
      tester,
    ) async {
      await _pumpCount(tester);

      final undo = tester.getSize(find.byKey(const Key('zikr-undo')));
      expect(undo.width, greaterThanOrEqualTo(48));
      expect(undo.height, greaterThanOrEqualTo(48));
      expect(
        find.descendant(
          of: find.byKey(const Key('zikr-area')),
          matching: find.byKey(const Key('zikr-undo')),
        ),
        findsNothing,
      );
    });
  });
}
