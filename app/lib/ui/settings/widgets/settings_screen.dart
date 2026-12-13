import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../core/widgets/vasl_card.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';
import '../../prayer/widgets/prayer_city_picker_screen.dart';
import '../view_models/settings_view_model.dart';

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
    final city = ref.watch(prayerCityProvider);
    final phoneLocale = resolveLocale(
      null,
      View.of(context).platformDispatcher.locales,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.screenEdge,
        title: Text(l10n.tabSettings),
      ),
      body: VaslBackdrop(
        style: VaslBackdropStyle.ring,
        child: ListView(
          padding: const EdgeInsets.only(
            top: VaslSpace.s16,
            bottom: VaslSpace.sectionGap,
          ),
          children: [
            ListTile(
              key: const Key('prayer-city-setting'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: VaslSpace.screenEdge,
              ),
              title: Text(l10n.prayerCityTitle),
              subtitle: switch (city) {
                AsyncData(:final value) => Text(
                  value?.name ?? l10n.prayerCityChoose,
                ),
                AsyncError() => Text(l10n.prayerCityLoadError),
                _ => null,
              },
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => const PrayerCityPickerScreen(),
                ),
              ),
            ),
            const SizedBox(height: VaslSpace.s24),
            _Title(l10n.theme),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VaslSpace.screenEdge,
              ),
              child: Row(
                children: [
                  for (final mode in ThemeMode.values) ...[
                    if (mode != ThemeMode.values.first)
                      const SizedBox(width: VaslSpace.s12),
                    Expanded(
                      child: _ThemeTile(
                        key: Key('theme-${mode.name}'),
                        mode: mode,
                        selected: settings.themeMode == mode,
                        label: switch (mode) {
                          ThemeMode.system => l10n.themeSystem,
                          ThemeMode.light => l10n.themeLight,
                          ThemeMode.dark => l10n.themeDark,
                        },
                        onTap: () => unawaited(notifier.setThemeMode(mode)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: VaslSpace.sectionGap),
            _Section(
              title: l10n.language,
              children: [
                _Choice(
                  key: const Key('language-system'),
                  selected: settings.locale == null,
                  title: Text(l10n.languageSystem),
                  subtitle: Text(
                    _languageNames[localeTag(phoneLocale)]!,
                    locale: phoneLocale,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () => unawaited(notifier.setLocale(null)),
                ),
                for (final locale in vaslLocales)
                  _Choice(
                    key: Key('language-${localeTag(locale)}'),
                    selected: settings.locale == locale,
                    title: Text(
                      _languageNames[localeTag(locale)]!,
                      locale: locale,
                    ),
                    onTap: () => unawaited(notifier.setLocale(locale)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: VaslSpace.screenEdge,
        right: VaslSpace.screenEdge,
        bottom: VaslSpace.s12,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    super.key,
    required this.mode,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(VaslRadius.large),
        onTap: onTap,
        child: Column(
          children: [
            Stack(
              children: [
                _ThemePreview(mode, selected: selected),
                if (selected)
                  PositionedDirectional(
                    end: VaslSpace.s8,
                    top: VaslSpace.s8,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        gradient: accentGradient(colors),
                        shape: const CircleBorder(),
                      ),
                      child: Icon(
                        Icons.check_outlined,
                        size: VaslSize.iconInline,
                        color: colors.background,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: VaslSpace.s8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: selected ? colors.accent : colors.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(title),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: VaslSpace.screenEdge),
          child: VaslCard(
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0)
                    const Divider(
                      height: VaslSize.hairline,
                      indent: VaslSpace.s16,
                      endIndent: VaslSpace.s16,
                    ),
                  child,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.selected,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final bool selected;
  final Widget title;
  final Widget? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: VaslSpace.s16),
      selected: selected,
      selectedColor: colors.text,
      selectedTileColor: colors.accent.withValues(alpha: VaslTint.selected),
      title: title,
      subtitle: subtitle,
      trailing: ExcludeSemantics(
        child: AnimatedSwitcher(
          duration: reduceMotion ? Duration.zero : VaslMotion.short,
          switchInCurve: VaslMotion.curve,
          child: Icon(
            key: ValueKey(selected),
            selected
                ? Icons.check_circle_outlined
                : Icons.radio_button_unchecked_outlined,
            color: selected ? colors.accent : colors.muted,
            size: VaslSize.icon,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview(this.mode, {required this.selected});

  final ThemeMode mode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palettes = switch (mode) {
      ThemeMode.system => const [VaslColors.light, VaslColors.dark],
      ThemeMode.light => const [VaslColors.light],
      ThemeMode.dark => const [VaslColors.dark],
    };

    final colors = VaslColors.of(context);

    return ExcludeSemantics(
      child: Container(
        height: VaslSpace.s64 + VaslSpace.s32,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(VaslRadius.large),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(
            color: selected ? colors.accent : colors.hairline,
            width: selected ? VaslSize.hairline * 2 : VaslSize.hairline,
          ),
          borderRadius: BorderRadius.circular(VaslRadius.large),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final palette in palettes)
              Expanded(child: _PreviewPage(palette)),
          ],
        ),
      ),
    );
  }
}

class _PreviewPage extends StatelessWidget {
  const _PreviewPage(this.colors);

  final VaslColors colors;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VaslSpace.s12,
          vertical: VaslSpace.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PreviewLine(colors.text),
            const SizedBox(height: VaslSpace.s4),
            _PreviewLine(colors.muted),
            const Spacer(),
            Center(
              child: Container(
                width: VaslSpace.s8,
                height: VaslSpace.s4,
                decoration: ShapeDecoration(
                  shape: OvalBorder(
                    side: BorderSide(
                      color: colors.accent,
                      width: VaslSize.hairline,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewLine extends StatelessWidget {
  const _PreviewLine(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: VaslSpace.s4,
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    );
  }
}
