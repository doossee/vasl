import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/l10n/app_localizations.dart';
import 'package:vasl/main.dart' as app;
import 'package:vasl/ui/zikr/view_models/zikr_controller.dart';
import 'package:vasl/ui/zikr/widgets/zikr_count_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('restores the same zikr at seven after reopening the app', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp('vasl-restart-');
    addTearDown(() => directory.delete(recursive: true));

    const phrase = 'Субханаллахи ва бихамдихи';
    final area = find.byKey(const Key('zikr-area'));
    final countScreen = find.byType(ZikrCountScreen);

    Future<void> launch(Future<void> Function(ProviderContainer) check) async {
      final database = AppDatabase(
        driftDatabase(
          name: 'vasl',
          native: DriftNativeOptions(
            databasePath: () async =>
                directory.uri.resolve('vasl.sqlite').toFilePath(),
          ),
        ),
      );
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      try {
        await tester.pumpWidget(await app.prepareApp(container));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('tab-1')));
        await tester.pumpAndSettle();
        await check(container);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await database.close();
      }
    }

    void expectSevenTouches() {
      expect(countScreen, findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(countScreen));
      expect(
        find.descendant(of: countScreen, matching: find.text(phrase)),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: countScreen,
          matching: find.text(l10n.totalCount(7)),
        ),
        findsOneWidget,
      );
    }

    await launch((container) async {
      await tester.tap(find.byKey(const Key('zikr-new')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('custom-phrase')), phrase);
      await tester.enterText(find.byKey(const Key('custom-target')), '100');
      await tester.ensureVisible(find.byKey(const Key('custom-save')));
      await tester.tap(find.byKey(const Key('custom-save')));
      await tester.pumpAndSettle();
      expect(area, findsOneWidget);

      for (var touch = 0; touch < 7; touch++) {
        await tester.tap(area);
      }
      await container.read(zikrControllerProvider.notifier).idle();
      await tester.pumpAndSettle();
      expectSevenTouches();
    });

    await launch((_) async => expectSevenTouches());
  });
}
