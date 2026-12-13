import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/prayer_city.dart';
import '../../l10n/app_localizations.dart';
import '../prayer/view_models/prayer_location_view_model.dart';
import '../prayer/widgets/prayer_city_suggestion_dialog.dart';
import 'tabs.dart';
import 'vasl_tab_bar.dart';

class VaslShell extends ConsumerStatefulWidget {
  const VaslShell({super.key});

  @override
  ConsumerState<VaslShell> createState() => _VaslShellState();
}

class _VaslShellState extends ConsumerState<VaslShell> {
  int _index = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkLocation);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (mounted &&
          (lifecycle == null || lifecycle == AppLifecycleState.resumed)) {
        _checkLocation();
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _checkLocation() {
    unawaited(ref.read(prayerLocationViewModelProvider.notifier).check());
  }

  Future<void> _showSuggestion(PrayerCity city) async {
    await showDialog<void>(
      context: context,
      builder: (_) => PrayerCitySuggestionDialog(city: city),
    );
    if (mounted) {
      ref.read(prayerLocationViewModelProvider.notifier).dismissSuggestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(
      prayerLocationViewModelProvider.select(
        (state) => state?.value?.suggestedCity,
      ),
      (_, city) {
        if (city != null) unawaited(_showSuggestion(city));
      },
    );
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
