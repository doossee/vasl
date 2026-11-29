import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

void main() {
  group('Requirement: Interface languages', () {
    test('an Uzbek phone gets Uzbek (Latin)', () {
      expect(
        resolveLocale(null, const [Locale('uz', 'UZ')]),
        const Locale('uz'),
      );
    });

    test('a Cyrillic Uzbek phone gets Uzbek (Cyrillic)', () {
      const uzCyrl = Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl');

      expect(resolveLocale(null, const [uzCyrl]), uzCyrl);
    });

    test('Russian in Uzbekistan gets Russian', () {
      expect(
        resolveLocale(null, const [Locale('ru', 'UZ')]),
        const Locale('ru'),
      );
    });

    test('an unsupported language falls back to English', () {
      expect(resolveLocale(null, const [Locale('tr')]), const Locale('en'));
    });

    test('a chosen language wins over the phone language', () {
      expect(
        resolveLocale(const Locale('en'), const [Locale('ru')]),
        const Locale('en'),
      );
    });
  });

  group('Requirement: Settings persist and apply at once', () {
    test('settings are the same after the provider is recreated on the same '
        'storage', () async {
      SharedPreferences.setMockInitialValues({});
      final first = ProviderContainer();
      final notifier = first.read(appSettingsProvider.notifier);
      await notifier.loaded;

      await notifier.setThemeMode(ThemeMode.dark);
      await notifier.setLocale(const Locale('ru'));
      first.dispose();
      final second = ProviderContainer();
      addTearDown(second.dispose);
      await second.read(appSettingsProvider.notifier).loaded;

      expect(
        second.read(appSettingsProvider),
        const AppSettings(themeMode: ThemeMode.dark, locale: Locale('ru')),
      );
    });
  });
}
