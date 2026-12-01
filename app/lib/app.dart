import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'ui/core/theme/vasl_theme.dart';
import 'ui/core/theme/vasl_tokens.dart';
import 'ui/settings/view_models/settings_view_model.dart';
import 'ui/shell/vasl_shell.dart';

final _lightTheme = vaslTheme(Brightness.light);
final _darkTheme = vaslTheme(Brightness.dark);

class VaslApp extends ConsumerWidget {
  const VaslApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: settings.themeMode,
      themeAnimationStyle: reduceMotion
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: VaslMotion.medium,
              curve: VaslMotion.curve,
            ),
      locale: settings.locale,
      localeListResolutionCallback: (device, _) =>
          resolveLocale(settings.locale, device ?? const []),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const VaslShell(),
    );
  }
}
