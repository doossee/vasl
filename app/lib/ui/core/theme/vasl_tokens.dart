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

abstract final class VaslMotion {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Curve curve = Curves.easeOut;
}
