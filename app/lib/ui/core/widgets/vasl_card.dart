import 'package:material_ui/material_ui.dart';

import '../theme/vasl_theme.dart';
import '../theme/vasl_tokens.dart';

/// A quiet surface; the highlighted one is tinted and marked with the accent.
class VaslCard extends StatelessWidget {
  const VaslCard({
    super.key,
    required this.child,
    this.highlighted = false,
    this.shape,
  });

  final Widget child;
  final bool highlighted;
  final OutlinedBorder? shape;

  @override
  Widget build(BuildContext context) {
    final colors = VaslColors.of(context);
    final tint = highlighted
        ? colors.accent.withValues(alpha: VaslTint.selected)
        : colors.text.withValues(alpha: VaslTint.card);

    return Material(
      color: Color.alphaBlend(tint, colors.background),
      clipBehavior: Clip.antiAlias,
      shape:
          (shape ??
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VaslRadius.large),
                  ))
              .copyWith(
                side: BorderSide(
                  color: colors.hairline,
                  width: VaslSize.hairline,
                ),
              ),
      child: Stack(
        children: [
          // The tint fades towards the bottom end.
          Positioned.fill(
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    colors.background.withValues(alpha: 0),
                    colors.background.withValues(alpha: VaslTint.glow),
                  ],
                ),
              ),
            ),
          ),
          child,
          if (highlighted)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: VaslSpace.s4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: accentGradient(
                    colors,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The ring's mark, glowing.
class VaslMark extends StatelessWidget {
  const VaslMark({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = VaslColors.of(context).accent;

    return Container(
      width: VaslSpace.s24,
      height: VaslSpace.s12,
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: accent, width: VaslSize.hairline * 1.5),
        ),
        shadows: [
          BoxShadow(
            color: accent.withValues(alpha: VaslTint.veil),
            blurRadius: VaslSpace.s12,
          ),
        ],
      ),
    );
  }
}
