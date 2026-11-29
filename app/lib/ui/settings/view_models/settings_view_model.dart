import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/dependencies.dart';
import '../../../data/repositories/settings_repository.dart';

const _uzbekLatin = Locale('uz');
const _uzbekCyrillic = Locale.fromSubtags(
  languageCode: 'uz',
  scriptCode: 'Cyrl',
);
const _russian = Locale('ru');
const _english = Locale('en');

const vaslLocales = [_uzbekLatin, _uzbekCyrillic, _russian, _english];

class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;
  final Locale? locale;

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(themeMode, locale);

  @override
  String toString() => 'AppSettings(themeMode: $themeMode, locale: $locale)';
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  late Future<void> _loaded;
  bool _changed = false;

  Future<void> get loaded => _loaded;

  @override
  AppSettings build() {
    _loaded = _load(ref.watch(settingsRepositoryProvider));
    return const AppSettings();
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _apply(AppSettings(themeMode: mode, locale: state.locale));

  Future<void> setLocale(Locale? locale) =>
      _apply(AppSettings(themeMode: state.themeMode, locale: locale));

  Future<void> _load(SettingsRepository repository) async {
    try {
      final stored = await repository.load();
      if (!ref.mounted || _changed) {
        return;
      }
      state = AppSettings(
        themeMode:
            ThemeMode.values.asNameMap()[stored.themeMode] ?? ThemeMode.system,
        locale: vaslLocales
            .where((locale) => localeTag(locale) == stored.localeTag)
            .firstOrNull,
      );
    } catch (error, stack) {
      _report(error, stack, 'while loading the settings');
    }
  }

  Future<void> _apply(AppSettings next) async {
    _changed = true;
    state = next;
    final locale = next.locale;
    try {
      await ref
          .read(settingsRepositoryProvider)
          .save(
            StoredSettings(
              themeMode: next.themeMode.name,
              localeTag: locale == null ? null : localeTag(locale),
            ),
          );
    } catch (error, stack) {
      _report(error, stack, 'while saving the settings');
    }
  }

  void _report(Object error, StackTrace stack, String context) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'vasl settings',
        context: ErrorDescription(context),
      ),
    );
  }
}

Locale resolveLocale(Locale? chosen, List<Locale> device) {
  for (final locale in [?chosen, ...device]) {
    final supported = switch (locale.languageCode) {
      'uz' => locale.scriptCode == 'Cyrl' ? _uzbekCyrillic : _uzbekLatin,
      'ru' => _russian,
      'en' => _english,
      _ => null,
    };
    if (supported != null) {
      return supported;
    }
  }
  return _english;
}

String localeTag(Locale l) => l.languageCode == 'uz' && l.scriptCode == 'Cyrl'
    ? 'uz_Cyrl'
    : l.languageCode;
