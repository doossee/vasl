import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_widget_snapshot.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../core/widgets/vasl_card.dart';
import '../../core/widgets/vasl_ring_art.dart';
import '../../habits/widgets/habit_calendar_screen.dart';
import '../../history/widgets/history_screen.dart';
import '../../prayer/view_models/prayer_timetable_view_model.dart';
import '../../prayer/widgets/prayer_time_labels.dart';
import '../../reading/widgets/reading_journal_screen.dart';
import '../../shell/shell_tab_controller.dart';
import '../../shell/tabs.dart';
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
            icon: Icon(
              Icons.menu_book_outlined,
              semanticLabel: l10n.readingJournalTitle,
            ),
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
            icon: Icon(
              Icons.calendar_today_outlined,
              semanticLabel: l10n.habitCalendarTitle,
            ),
          ),
          IconButton(
            key: const Key('open-history'),
            tooltip: l10n.history,
            icon: Icon(Icons.bar_chart_outlined, semanticLabel: l10n.history),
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
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - VaslSpace.screenEdge * 2,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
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
                      const SizedBox(height: VaslSpace.sectionGap),
                      MergeSemantics(
                        child: Column(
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
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: VaslSpace.sectionGap),
                    child: _NextPrayerCard(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NextPrayerCard extends ConsumerWidget {
  const _NextPrayerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);
    final state = ref.watch(prayerTimetableProvider);
    final data = state.asData?.value;
    final next = data?.timetable.nextPrayer;
    final prayerNameText = next == null ? null : prayerName(l10n, next.prayer);
    final timeText = next == null
        ? null
        : MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(
              tz.TZDateTime.from(
                next.at,
                prayerTimeZone(data!.timetable.city.timeZoneId),
              ),
            ),
            alwaysUse24HourFormat: true,
          );

    final message = switch (state) {
      AsyncLoading() => l10n.homeNextPrayerLoading,
      AsyncError() => l10n.prayerTimetableLoadError,
      _ when data == null => l10n.prayerTimetableNoCity,
      _ when next == null => l10n.prayerTimetableUnavailable,
      _ => null,
    };
    final summary = message ?? '${l10n.prayerNext}: $prayerNameText $timeText';
    void openPrayer() {
      ref.read(prayerTimetableProvider.notifier).showToday();
      ref
          .read(selectedShellTabProvider.notifier)
          .select(vaslTabIndex(PrayerWidgetDestination.timetable));
    }

    return VaslCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VaslSpace.s16,
          vertical: VaslSpace.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              key: const Key('home-next-prayer'),
              container: true,
              button: true,
              label: summary,
              onTap: openPrayer,
              excludeSemantics: true,
              child: InkWell(
                onTap: openPrayer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: VaslSpace.s4),
                  child: Row(
                    children: [
                      Expanded(
                        child: message != null
                            ? Text(
                                message,
                                style: text.bodyLarge?.copyWith(
                                  color: state.hasError
                                      ? colors.error
                                      : colors.muted,
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.prayerNext,
                                    style: text.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: VaslSpace.s4),
                                  Wrap(
                                    spacing: VaslSpace.s12,
                                    runSpacing: VaslSpace.s4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        prayerNameText!,
                                        style: text.titleLarge,
                                      ),
                                      Text(timeText!, style: text.titleLarge),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(width: VaslSpace.s8),
                      Icon(Icons.chevron_right, color: colors.muted),
                    ],
                  ),
                ),
              ),
            ),
            if (state.hasError)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  key: const Key('home-next-prayer-retry'),
                  onPressed: () =>
                      ref.read(prayerTimetableProvider.notifier).refresh(),
                  child: Text(l10n.prayerTimetableRetry),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
