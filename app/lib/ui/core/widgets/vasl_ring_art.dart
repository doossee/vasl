import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/vasl_theme.dart';
import '../theme/vasl_tokens.dart';

/// The ring itself, drawn: matte black in both themes, with its glowing mark.
class VaslRingArt extends StatelessWidget {
  const VaslRingArt({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _RingArtPainter(VaslColors.of(context).accent),
      ),
    );
  }
}

class _RingArtPainter extends CustomPainter {
  const _RingArtPainter(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) =>
      paintVaslRing(canvas, Offset.zero & size, accent);

  @override
  bool shouldRepaint(_RingArtPainter old) => old.accent != accent;
}

/// Paints the ring into [bounds]; [opacity] fades it into a background.
void paintVaslRing(
  Canvas canvas,
  Rect bounds,
  Color accent, {
  double opacity = 1,
}) {
  canvas
    ..saveLayer(
      bounds.inflate(bounds.width / 2),
      Paint()..color = VaslColors.dark.background.withValues(alpha: opacity),
    )
    ..translate(bounds.left, bounds.top)
    ..scale(bounds.width / 100)
    ..translate(50, 50)
    ..rotate(-0.42);

  // In a 100 × 100 box around the center: the near rim, and the far rim
  // shifted by the width of the band.
  const depth = Offset(17, 9);
  Rect rim(double t, double scale) => Rect.fromCenter(
    center: const Offset(-8.5, -4.5) + depth * t,
    width: 66 * scale,
    height: 74 * scale,
  );
  const inner = 0.86;

  var body = Path();
  for (var i = 0; i <= 12; i++) {
    body = Path.combine(
      PathOperation.union,
      body,
      Path()..addOval(rim(i / 12, 1)),
    );
  }
  final nearRim = Path()..addOval(rim(0, 1));
  final nearHole = Path()..addOval(rim(0, inner));
  final opening = Path.combine(
    PathOperation.intersect,
    nearHole,
    Path()..addOval(rim(1, inner)),
  );
  final side = Path.combine(PathOperation.difference, body, nearRim);
  final innerWall = Path.combine(PathOperation.difference, nearHole, opening);
  final face = Path.combine(PathOperation.difference, nearRim, nearHole);

  // The palette's dark greys are the ring's matte black.
  Color grey(double t) =>
      Color.lerp(VaslColors.dark.background, VaslColors.dark.text, t)!;
  Paint fill(Rect area, List<Color> colors, Alignment from, Alignment to) =>
      Paint()
        ..shader = LinearGradient(
          begin: from,
          end: to,
          colors: colors,
        ).createShader(area);
  final area = body.getBounds();

  canvas
    ..drawPath(
      body,
      Paint()
        ..color = accent.withValues(alpha: VaslTint.veil)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8),
    )
    ..drawPath(
      side,
      fill(
        area,
        [grey(0.34), grey(0.06), grey(0.02), grey(0.22)],
        Alignment.topRight,
        Alignment.bottomLeft,
      ),
    )
    ..drawPath(
      innerWall,
      fill(
        area,
        [grey(0.02), grey(0.08), grey(0.3)],
        Alignment.topLeft,
        Alignment.bottomRight,
      ),
    )
    ..drawPath(
      face,
      fill(
        area,
        [grey(0.4), grey(0.12), grey(0.05), grey(0.26)],
        Alignment.topLeft,
        Alignment.bottomRight,
      ),
    )
    ..drawOval(
      rim(0, 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = grey(0.5),
    );

  // The mark glows on the inside of the band.
  final mark = RRect.fromRectAndRadius(
    Rect.fromCenter(center: const Offset(0, 0), width: 15, height: 7),
    const Radius.circular(3.5),
  );
  Paint markPaint(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = VaslColors.dark.accent;
  canvas
    ..save()
    ..translate(-31.5, -4)
    ..rotate(-math.pi / 2 + 0.08)
    ..drawRRect(
      mark,
      markPaint(3)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
    )
    ..drawRRect(mark, markPaint(1.1))
    ..restore()
    ..restore();
}
