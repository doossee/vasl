import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/ui/settings/widgets/settings_screen.dart';
import 'package:vasl/ui/shell/vasl_tab_bar.dart';

import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

Future<void> _pumpSettings(
  WidgetTester tester, {
  StoredSettings stored = const StoredSettings(),
  Size size = const Size(360, 800),
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(stored),
        ),
        zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
      ],
      child: const VaslApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('tab-2')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('offers the three themes, the phone language and the four '
      'languages', (tester) async {
    await _pumpSettings(tester);

    final rows = {
      'theme-system': 'System',
      'theme-light': 'Light',
      'theme-dark': 'Dark',
      'language-system': 'Phone language',
      'language-uz': 'O‘zbekcha',
      'language-uz_Cyrl': 'Ўзбекча',
      'language-ru': 'Русский',
      'language-en': 'English',
    };
    for (final MapEntry(key: key, value: label) in rows.entries) {
      expect(
        find.descendant(of: find.byKey(Key(key)), matching: find.text(label)),
        findsOneWidget,
        reason: key,
      );
    }
  });

  testWidgets('choosing Light switches the app to the light palette at once', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _pumpSettings(tester);

    await tester.tap(find.byKey(const Key('theme-light')));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.light,
    );
  });

  testWidgets('choosing a language changes the screen at once', (tester) async {
    await _pumpSettings(tester);

    await tester.tap(find.byKey(const Key('language-ru')));
    await tester.pump();

    expect(find.widgetWithText(AppBar, 'Настройки'), findsOneWidget);
    expect(find.widgetWithText(VaslTabBar, 'Настройки'), findsOneWidget);
  });

  for (final tag in ['uz', 'uz_Cyrl', 'ru', 'en']) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$tag, $theme: 320×568 at text scale 2.0 does not overflow', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _pumpSettings(
          tester,
          stored: StoredSettings(themeMode: theme, localeTag: tag),
          size: const Size(320, 568),
        );

        await tester.scrollUntilVisible(
          find.byKey(const Key('language-en')),
          100,
        );

        expect(tester.takeException(), isNull);
      });
    }
  }
}
