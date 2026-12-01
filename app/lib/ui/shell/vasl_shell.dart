import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'tabs.dart';
import 'vasl_tab_bar.dart';

class VaslShell extends StatefulWidget {
  const VaslShell({super.key});

  @override
  State<VaslShell> createState() => _VaslShellState();
}

class _VaslShellState extends State<VaslShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: vaslTabs[_index].builder(context),
      bottomNavigationBar: VaslTabBar(
        items: [
          for (final tab in vaslTabs)
            (icon: Icon(tab.icon), label: tab.label(l10n)),
        ],
        selectedIndex: _index,
        onSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}
