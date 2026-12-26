import 'package:material_ui/material_ui.dart';

import '../../domain/models/prayer_widget_snapshot.dart';
import '../../l10n/app_localizations.dart';
import '../home/widgets/home_screen.dart';
import '../prayer/widgets/prayer_timetable_screen.dart';
import '../qibla/widgets/qibla_screen.dart';
import '../settings/widgets/settings_screen.dart';
import '../zikr/widgets/zikr_tab.dart';

class VaslTab {
  const VaslTab({
    required this.icon,
    required this.label,
    required this.builder,
    this.destination,
  });

  final IconData icon;
  final String Function(AppLocalizations) label;
  final WidgetBuilder builder;
  final PrayerWidgetDestination? destination;
}

int vaslTabIndex(PrayerWidgetDestination destination) =>
    vaslTabs.indexWhere((tab) => tab.destination == destination);

final List<VaslTab> vaslTabs = [
  VaslTab(
    icon: Icons.home_outlined,
    label: (l10n) => l10n.tabHome,
    builder: (_) => const HomeScreen(),
  ),
  VaslTab(
    icon: Icons.adjust_outlined,
    label: (l10n) => l10n.tabZikr,
    builder: (_) => const ZikrTab(),
  ),
  VaslTab(
    icon: Icons.schedule_outlined,
    label: (l10n) => l10n.tabPrayer,
    builder: (_) => const PrayerTimetableScreen(),
    destination: PrayerWidgetDestination.timetable,
  ),
  VaslTab(
    icon: Icons.explore_outlined,
    label: (l10n) => l10n.tabQibla,
    builder: (_) => const QiblaScreen(),
  ),
  VaslTab(
    icon: Icons.settings_outlined,
    label: (l10n) => l10n.tabSettings,
    builder: (_) => const SettingsScreen(),
  ),
];
