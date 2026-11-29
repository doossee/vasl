import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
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
    final phoneLocale = resolveLocale(
      null,
      View.of(context).platformDispatcher.locales,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabSettings)),
      body: ListView(
        padding: const EdgeInsets.only(
          top: VaslSpace.s16,
          bottom: VaslSpace.sectionGap,
        ),
        children: [
          _Section(
            title: l10n.theme,
            children: [
              for (final mode in ThemeMode.values)
                _Choice(
                  key: Key('theme-${mode.name}'),
                  selected: settings.themeMode == mode,
                  leading: _ThemePreview(mode),
                  title: Text(switch (mode) {
                    ThemeMode.system => l10n.themeSystem,
                    ThemeMode.light => l10n.themeLight,
                    ThemeMode.dark => l10n.themeDark,
                  }),
                  onTap: () => unawaited(notifier.setThemeMode(mode)),
                ),
            ],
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
          const SizedBox(height: VaslSpace.sectionGap),
          _Section(
            title: l10n.about,
            children: [
              _LinkRow(
                key: const Key('about-licenses'),
                title: l10n.licenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appName,
                ),
              ),
            ],
          ),
        ],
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
        Padding(
          padding: const EdgeInsets.only(
            left: VaslSpace.screenEdge,
            right: VaslSpace.screenEdge,
            bottom: VaslSpace.s8,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        for (final (index, child) in children.indexed) ...[
          if (index > 0)
            const Divider(
              height: VaslSize.hairline,
              indent: VaslSpace.screenEdge,
              endIndent: VaslSpace.screenEdge,
            ),
          child,
        ],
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
    this.leading,
    this.subtitle,
  });

  final bool selected;
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ListTile(
      selected: selected,
      selectedColor: colors.text,
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: ExcludeSemantics(
        child: AnimatedOpacity(
          opacity: selected ? 1 : 0,
          duration: reduceMotion ? Duration.zero : VaslMotion.short,
          curve: VaslMotion.curve,
          child: Icon(
            Icons.check_outlined,
            color: colors.accent,
            size: VaslSize.icon,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: Icon(
        Icons.chevron_right_outlined,
        color: VaslColors.of(context).muted,
        size: VaslSize.icon,
      ),
      onTap: onTap,
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview(this.mode);

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final palettes = switch (mode) {
      ThemeMode.system => const [VaslColors.light, VaslColors.dark],
      ThemeMode.light => const [VaslColors.light],
      ThemeMode.dark => const [VaslColors.dark],
    };

    return ExcludeSemantics(
      child: Container(
        width: VaslSpace.s32,
        height: VaslSize.target,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          border: Border.all(
            color: VaslColors.of(context).hairline,
            width: VaslSize.hairline,
          ),
          borderRadius: BorderRadius.circular(VaslRadius.small),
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
          horizontal: VaslSpace.s4,
          vertical: VaslSpace.s8,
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
