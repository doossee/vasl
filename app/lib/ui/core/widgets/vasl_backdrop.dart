import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/vasl_theme.dart';
import '../theme/vasl_tokens.dart';
import 'vasl_ring_art.dart';

enum VaslBackdropStyle { horizon, waves, ring }

/// A still glow at the bottom of a screen, drawn behind its content.
class VaslBackdrop extends StatelessWidget {
  const VaslBackdrop({super.key, required this.style, required this.child});

  final VaslBackdropStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackdropPainter(
        style,
        VaslColors.of(context).accent,
        Theme.of(context).brightness,
      ),
      isComplex: style == VaslBackdropStyle.ring,
      child: child,
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.style, this.accent, this.brightness);

  final VaslBackdropStyle style;
  final Color accent;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    switch (style) {
      case VaslBackdropStyle.horizon:
        _horizon(canvas, size);
      case VaslBackdropStyle.ring:
        // Half out of the screen, so it stays behind the content.
        final side = size.width * 0.8;
        paintVaslRing(
          canvas,
          Rect.fromLTWH(
            size.width - side * 0.72,
            size.height - side * 0.86,
            side,
            side,
          ),
          accent,
          opacity: brightness == Brightness.dark
              ? VaslTint.artOnDark
              : VaslTint.artOnLight,
        );
      case VaslBackdropStyle.waves:
        _wave(canvas, size, level: 0.80, height: 0.05, phase: 0.4, strength: 1);
        _wave(
          canvas,
          size,
          level: 0.86,
          height: 0.04,
          phase: 2.6,
          strength: 0.6,
        );
        _wave(
          canvas,
          size,
          level: 0.91,
          height: 0.03,
          phase: 4.4,
          strength: 0.4,
        );
    }
    canvas.restore();
  }

  /// Fades to nothing at both sides of the screen.
  Shader _sides(Size size, double alpha) => LinearGradient(
    colors: [
      accent.withValues(alpha: 0),
      accent.withValues(alpha: alpha),
      accent.withValues(alpha: 0),
    ],
  ).createShader(Offset.zero & size);

  void _horizon(Canvas canvas, Size size) {
    final radius = size.width * 1.2;
    final top = size.height * 0.86;
    final circle = Rect.fromCircle(
      center: Offset(size.width / 2, top + radius),
      radius: radius,
    );
    canvas
      ..drawOval(
        circle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = VaslSpace.s32
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, VaslSpace.s24)
          ..shader = _sides(size, VaslTint.glow),
      )
      ..drawOval(
        circle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = VaslSize.hairline * 2
          ..shader = _sides(size, 1),
      );
  }

  void _wave(
    Canvas canvas,
    Size size, {
    required double level,
    required double height,
    required double phase,
    required double strength,
  }) {
    final line = Path();
    for (var x = 0.0; x <= size.width; x += VaslSpace.s4) {
      final y =
          size.height *
          (level + height * math.sin(phase + x / size.width * math.pi * 1.8));
      x == 0 ? line.moveTo(x, y) : line.lineTo(x, y);
    }
    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: VaslTint.veil * strength),
              accent.withValues(alpha: 0),
            ],
          ).createShader(fill.getBounds()),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = VaslSize.hairline
          ..color = accent.withValues(alpha: VaslTint.glow * strength),
      );
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.style != style ||
      old.accent != accent ||
      old.brightness != brightness;
}
