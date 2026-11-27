import 'package:flutter/widgets.dart';
import 'package:vasl/l10n/app_localizations.dart';
import 'package:vasl/ui/core/theme/vasl_colors.dart';

class VaslApp extends StatelessWidget {
  const VaslApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: VaslColors.lightBackground,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      textStyle: const TextStyle(color: VaslColors.lightText),
      builder: (context, _) {
        return ColoredBox(
          color: VaslColors.lightBackground,
          child: Center(child: Text(AppLocalizations.of(context).appName)),
        );
      },
    );
  }
}
