import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/zikr.dart';
import '../../../domain/models/zikr_progress.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_backdrop.dart';
import '../../core/widgets/vasl_card.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/zikr_controller.dart';

class ZikrCountScreen extends ConsumerWidget {
  const ZikrCountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(zikrControllerProvider);
    final progress = state.progress;
    if (state.sequence == null || progress == null) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final colors = VaslColors.of(context);
    final controller = ref.read(zikrControllerProvider.notifier);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyLarge?.copyWith(color: colors.muted);
    void count() => controller.tap(ZikrSource.screen);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                container: true,
                onTap: count,
                child: Listener(
                  key: const Key('zikr-area'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => count(),
                  child: VaslBackdrop(
                    style: VaslBackdropStyle.horizon,
                    child: _CountArea(state),
                  ),
                ),
              ),
            ),
            const Divider(height: VaslSize.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VaslSpace.screenEdge,
                vertical: VaslSpace.s8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.totalCount(progress.total), style: muted),
                  ),
                  const SizedBox(width: VaslSpace.s16),
                  OutlinedButton(
                    key: const Key('zikr-undo'),
                    onPressed: progress.total == 0
                        ? null
                        : () => unawaited(controller.undo()),
                    child: Text(l10n.undo),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountArea extends StatelessWidget {
  const _CountArea(this.state);

  final ZikrState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = VaslColors.of(context);
    final muted = text.bodyLarge?.copyWith(color: colors.muted);
    final error = text.bodyLarge?.copyWith(color: colors.error);
    final tag = localeTag(Localizations.localeOf(context));
    final sequence = state.sequence!;
    final progress = state.progress!;
    final phrase = sequence.stages[progress.stageIndex].phrase;
    final arabic = phrase.arabic;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(VaslSpace.screenEdge),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(sequence.nameFor(tag), style: muted)),
                    const SizedBox(width: VaslSpace.s16),
                    if (state.source == ZikrSource.screen)
                      _Source(l10n.sourceScreen),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: VaslSpace.sectionGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (progress.isComplete) ...[
                        const Center(child: _DoneMark()),
                        const SizedBox(height: VaslSpace.s24),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.zikrDone,
                            style: text.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ] else ...[
                        if (arabic != null) ...[
                          Text(
                            arabic,
                            style: arabicStyle(context),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: VaslSpace.s8),
                        ],
                        Text(
                          phrase.translitFor(tag),
                          style: text.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: VaslSpace.sectionGap),
                      Semantics(
                        container: true,
                        excludeSemantics: true,
                        label: l10n.countOfTarget(
                          progress.countInStage,
                          progress.stageTarget,
                        ),
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${progress.countInStage}',
                                style: text.displayLarge,
                              ),
                            ),
                            Text(
                              l10n.ofTarget(progress.stageTarget),
                              style: muted,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VaslSpace.s24),
                      _StageBars(sequence.targets, progress),
                      if (state.saveFailed) ...[
                        const SizedBox(height: VaslSpace.s24),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.saveFailed,
                            style: error,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A glowing ring with a check: the sequence is complete.
class _DoneMark extends StatelessWidget {
  const _DoneMark();

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);

    return Container(
      width: VaslSpace.s64 + VaslSpace.s32,
      height: VaslSpace.s64 + VaslSpace.s32,
      decoration: ShapeDecoration(
        color: colors.background,
        shape: CircleBorder(
          side: BorderSide(color: colors.accent, width: VaslSpace.s4),
        ),
        shadows: [
          BoxShadow(
            color: colors.accent.withValues(alpha: VaslTint.glow),
            blurRadius: VaslSpace.s32,
          ),
        ],
      ),
      child: Icon(
        Icons.check_outlined,
        size: VaslSize.target,
        color: colors.accent,
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const VaslMark(),
        const SizedBox(width: VaslSpace.s8),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _StageBars extends StatelessWidget {
  const _StageBars(this.targets, this.progress);

  final List<int> targets;
  final ZikrProgress progress;

  double _fill(int index, int target) {
    if (index < progress.stageIndex) return 1;
    if (index > progress.stageIndex) return 0;
    return progress.countInStage / target;
  }

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);

    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (index, target) in targets.indexed) ...[
            if (index > 0) const SizedBox(width: VaslSpace.s8),
            Expanded(
              child: Container(
                height: VaslSpace.s4,
                alignment: AlignmentDirectional.centerStart,
                decoration: ShapeDecoration(
                  color: colors.hairline,
                  shape: const StadiumBorder(),
                ),
                child: FractionallySizedBox(
                  widthFactor: _fill(index, target),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      gradient: accentGradient(colors),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
