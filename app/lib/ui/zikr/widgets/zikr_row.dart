import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/zikr.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';
import '../../core/widgets/vasl_card.dart';

const _rowPadding = EdgeInsetsDirectional.only(
  start: VaslSpace.s16,
  end: VaslSpace.s12,
  top: VaslSpace.s8,
  bottom: VaslSpace.s8,
);

/// A zikr in the list; the open round is highlighted with its number.
class ZikrRow extends StatelessWidget {
  const ZikrRow({
    super.key,
    required this.sequence,
    required this.tag,
    required this.openCount,
    required this.onTap,
    required this.onDelete,
  });

  final ZikrSequence sequence;
  final String tag;

  /// The current number when this zikr is the open round.
  final int? openCount;
  final VoidCallback onTap;

  /// Null for zikrs that cannot be deleted.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = VaslColors.of(context);
    final text = Theme.of(context).textTheme;
    final count = openCount;
    final stages = sequence.stages;
    final arabics = [
      for (final stage in stages)
        if ((stage.phrase.arabic ?? '').trim().isNotEmpty)
          stage.phrase.arabic!.trim(),
    ];

    return VaslCard(
      highlighted: count != null,
      child: ListTile(
        contentPadding: _rowPadding,
        leading: count == null
            ? null
            : _Ring(
                fill: count / sequence.sum,
                child: Text(
                  '$count',
                  style: text.titleMedium?.copyWith(color: colors.accent),
                ),
              ),
        title: Text(
          sequence.nameFor(tag),
          style: text.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: VaslSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final arabic in arabics)
                Padding(
                  padding: const EdgeInsets.only(bottom: VaslSpace.s4),
                  child: Text(
                    arabic,
                    style: arabicStyle(context),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                  ),
                ),
              Text(
                stages.length == 1
                    ? '${stages.single.target}'
                    : [
                        for (final stage in stages)
                          '${stage.phrase.translitFor(tag)} ${stage.target}',
                      ].join(', '),
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        trailing: onDelete == null
            ? Icon(Icons.chevron_right_outlined, color: colors.text)
            : IconButton(
                key: Key('zikr-delete-${sequence.id}'),
                tooltip: l10n.delete,
                icon: Icon(
                  Icons.delete_outlined,
                  size: VaslSize.iconInline,
                  color: colors.muted,
                  semanticLabel: l10n.delete,
                ),
                onPressed: onDelete,
              ),
        onTap: onTap,
      ),
    );
  }
}

/// The round's progress around its number.
class _Ring extends StatelessWidget {
  const _Ring({required this.fill, required this.child});

  final double fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);

    return CustomPaint(
      painter: _RingPainter(
        fill: fill,
        track: colors.hairline,
        accent: colors.accent,
      ),
      child: SizedBox.square(
        dimension: VaslSize.target,
        child: Padding(
          padding: const EdgeInsets.all(VaslSpace.s8),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fill,
    required this.track,
    required this.accent,
  });

  static const _stroke = VaslSpace.s4;

  final double fill;
  final Color track, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawOval(circle, paint);
    if (fill > 0) {
      canvas.drawArc(
        circle,
        -math.pi / 2,
        2 * math.pi * fill,
        false,
        paint..color = accent,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fill != fill || old.track != track || old.accent != accent;
}

/// The end of the list: a new custom zikr.
class NewZikrRow extends StatelessWidget {
  const NewZikrRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);

    return VaslCard(
      child: ListTile(
        contentPadding: _rowPadding,
        title: Text(
          AppLocalizations.of(context).customZikr,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        trailing: Container(
          width: VaslSize.target,
          height: VaslSize.target,
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            gradient: accentGradient(colors),
            shadows: [
              BoxShadow(
                color: colors.accent.withValues(alpha: VaslTint.glow),
                blurRadius: VaslSpace.s12,
              ),
            ],
          ),
          child: Icon(Icons.add_outlined, color: colors.background),
        ),
        onTap: onTap,
      ),
    );
  }
}
