import 'package:flutter/widgets.dart';

abstract final class VaslSpace {
  static const double s4 = 4, s8 = 8, s12 = 12, s16 = 16, s24 = 24, s32 = 32;
  static const double s48 = 48, s64 = 64;
  static const double screenEdge = s24;
  static const double sectionGap = s32;
}

abstract final class VaslRadius {
  static const double small = 8, large = 16;
}

abstract final class VaslSize {
  static const double target = 48, hairline = 1, icon = 24, iconInline = 20;
}

/// How strongly a palette color tints the background.
abstract final class VaslTint {
  static const double card = 0.05, selected = 0.1, glow = 0.4, veil = 0.16;
  static const double sheen = 0.2, shade = 0.3;

  /// Drawings behind text; the ring is black, so it shows more on light.
  static const double artOnDark = 0.28, artOnLight = 0.12;
}

abstract final class VaslMotion {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Curve curve = Curves.easeOut;
}
