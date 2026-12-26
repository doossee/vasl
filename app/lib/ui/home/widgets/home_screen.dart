import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../core/widgets/vasl_card.dart';
import '../../core/widgets/vasl_ring_art.dart';
import '../../habits/widgets/habit_calendar_screen.dart';
import '../../history/widgets/history_screen.dart';
import '../../reading/widgets/reading_journal_screen.dart';
import '../view_models/home_view_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final total = ref.watch(todayTotalProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: VaslSpace.screenEdge,
        title: Text(l10n.appName, style: text.headlineLarge),
        actions: [
          IconButton(
            key: const Key('open-reading'),
            onPressed: () => unawaited(
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ReadingJournalScreen(),
                ),
              ),
            ),
            tooltip: l10n.readingJournalTitle,
            icon: const Icon(Icons.menu_book_outlined),
          ),
          IconButton(
            key: const Key('open-habits'),
            onPressed: () => unawaited(
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HabitCalendarScreen(),
                ),
              ),
            ),
            tooltip: l10n.habitCalendarTitle,
            icon: const Icon(Icons.calendar_today_outlined),
          ),
          IconButton(
            key: const Key('open-history'),
            tooltip: l10n.history,
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () => unawaited(
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
              ),
            ),
          ),
          const SizedBox(width: VaslSpace.s12),
        ],
      ),
      body: VaslBackdrop(
        style: VaslBackdropStyle.waves,
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(VaslSpace.screenEdge),
                child: Column(
                  children: [
                    VaslCard(
                      shape: const StadiumBorder(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: VaslSpace.s24,
                          vertical: VaslSpace.s12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const VaslMark(),
                            const SizedBox(width: VaslSpace.s12),
                            Flexible(
                              child: Text(
                                l10n.ringNotConnected,
                                style: text.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: VaslSpace.sectionGap,
                        ),
                        child: MergeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('$total', style: text.displayLarge),
                              ),
                              const SizedBox(height: VaslSpace.s8),
                              Text(
                                l10n.zikrToday,
                                style: text.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: VaslSpace.s32),
                              const VaslRingArt(size: VaslSpace.s64 * 3),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
