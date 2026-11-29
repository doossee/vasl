import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_tokens.dart';
import '../view_models/settings_view_model.dart';

const _phoneLanguage = 'system';

const _languageNames = {
  'uz': 'O‘zbekcha',
  'uz_Cyrl': 'Ўзбекча',
  'ru': 'Русский',
  'en': 'English',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final chosenLocale = settings.locale;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabSettings)),
      body: ListView(
        padding: const EdgeInsets.only(
          top: VaslSpace.s16,
          bottom: VaslSpace.sectionGap,
        ),
        children: [
          _SectionTitle(l10n.theme),
          RadioGroup<ThemeMode>(
            groupValue: settings.themeMode,
            onChanged: (mode) {
              if (mode != null) {
                unawaited(notifier.setThemeMode(mode));
              }
            },
            child: Column(
              children: [
                for (final mode in ThemeMode.values)
                  _Choice<ThemeMode>(
                    value: mode,
                    label: switch (mode) {
                      ThemeMode.system => l10n.themeSystem,
                      ThemeMode.light => l10n.themeLight,
                      ThemeMode.dark => l10n.themeDark,
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: VaslSpace.sectionGap),
          _SectionTitle(l10n.language),
          RadioGroup<String>(
            groupValue: chosenLocale == null
                ? _phoneLanguage
                : localeTag(chosenLocale),
            onChanged: (tag) {
              if (tag != null) {
                unawaited(
                  notifier.setLocale(
                    vaslLocales
                        .where((locale) => localeTag(locale) == tag)
                        .firstOrNull,
                  ),
                );
              }
            },
            child: Column(
              children: [
                _Choice<String>(
                  value: _phoneLanguage,
                  label: l10n.languageSystem,
                ),
                for (final locale in vaslLocales)
                  _Choice<String>(
                    value: localeTag(locale),
                    label: _languageNames[localeTag(locale)]!,
                    locale: locale,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: VaslSpace.screenEdge,
        right: VaslSpace.screenEdge,
        bottom: VaslSpace.s8,
      ),
      child: Semantics(
        header: true,
        child: Text(label, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({required this.value, required this.label, this.locale});

  final T value;
  final String label;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      value: value,
      title: Text(label, locale: locale),
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }
}
