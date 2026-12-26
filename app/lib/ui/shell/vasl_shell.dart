import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/dependencies.dart';
import '../../domain/models/prayer_city.dart';
import '../../domain/models/prayer_widget_snapshot.dart';
import '../../l10n/app_localizations.dart';
import '../prayer/view_models/prayer_location_view_model.dart';
import '../prayer/widgets/prayer_city_suggestion_dialog.dart';
import 'shell_tab_controller.dart';
import 'tabs.dart';
import 'vasl_tab_bar.dart';

class VaslShell extends ConsumerStatefulWidget {
  const VaslShell({super.key});

  @override
  ConsumerState<VaslShell> createState() => _VaslShellState();
}

class _VaslShellState extends ConsumerState<VaslShell> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<PrayerWidgetDestination>? _widgetLaunches;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkLocation);
    final launches = ref.read(prayerWidgetLaunchesProvider);
    _widgetLaunches = launches.watch().listen(_openDestination);
    unawaited(
      launches.takeInitial().then((destination) {
        if (destination != null && mounted) _openDestination(destination);
      }),
    );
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
    unawaited(_widgetLaunches?.cancel());
    _lifecycle.dispose();
    super.dispose();
  }

  void _checkLocation() {
    unawaited(ref.read(prayerLocationViewModelProvider.notifier).check());
  }

  void _openDestination(PrayerWidgetDestination destination) {
    if (!mounted) return;
    final index = vaslTabIndex(destination);
    if (index < 0) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    ref.read(selectedShellTabProvider.notifier).select(index);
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
    final selectedIndex = ref.watch(selectedShellTabProvider);
    return Scaffold(
      body: vaslTabs[selectedIndex].builder(context),
      bottomNavigationBar: VaslTabBar(
        items: [
          for (final tab in vaslTabs)
            (icon: Icon(tab.icon), label: tab.label(l10n)),
        ],
        selectedIndex: selectedIndex,
        onSelected: (index) =>
            ref.read(selectedShellTabProvider.notifier).select(index),
      ),
    );
  }
}
