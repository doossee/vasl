import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'vasl_tokens.dart';

const String arabicFontFamily = 'Amiri';

class VaslColors extends ThemeExtension<VaslColors> {
  const VaslColors({
    required this.background,
    required this.text,
    required this.muted,
    required this.hairline,
    required this.accent,
    required this.error,
  });

  static const dark = VaslColors(
    background: Color(0xFF0B0B0B),
    text: Color(0xFFF1EFE8),
    muted: Color(0xFF888780),
    hairline: Color(0xFF2C2C2A),
    accent: Color(0xFF5DCAA5),
    error: Color(0xFFF09595),
  );

  static const light = VaslColors(
    background: Color(0xFFF7F5F0),
    text: Color(0xFF2C2C2A),
    muted: Color(0xFF5F5E5A),
    hairline: Color(0xFFD3D1C7),
    accent: Color(0xFF0F6E56),
    error: Color(0xFFA32D2D),
  );

  final Color background, text, muted, hairline, accent, error;

  static VaslColors of(BuildContext context) =>
      Theme.of(context).extension<VaslColors>()!;

  @override
  VaslColors copyWith({
    Color? background,
    Color? text,
    Color? muted,
    Color? hairline,
    Color? accent,
    Color? error,
  }) {
    return VaslColors(
      background: background ?? this.background,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      hairline: hairline ?? this.hairline,
      accent: accent ?? this.accent,
      error: error ?? this.error,
    );
  }

  @override
  VaslColors lerp(VaslColors? other, double t) {
    if (other == null) {
      return this;
    }
    return VaslColors(
      background: Color.lerp(background, other.background, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The accent as light on metal; `background` reads on every part of it.
List<Color> accentShades(VaslColors colors) {
  final darker = colors.background.computeLuminance() < 0.5
      ? colors.background
      : colors.text;
  final lighter = darker == colors.background ? colors.text : colors.accent;
  return [
    Color.lerp(colors.accent, lighter, VaslTint.sheen)!,
    colors.accent,
    Color.lerp(colors.accent, darker, VaslTint.shade)!,
  ];
}

LinearGradient accentGradient(
  VaslColors colors, {
  AlignmentGeometry begin = AlignmentDirectional.centerStart,
  AlignmentGeometry end = AlignmentDirectional.centerEnd,
}) => LinearGradient(begin: begin, end: end, colors: accentShades(colors));

TextStyle arabicStyle(BuildContext context) {
  return TextStyle(
    fontFamily: arabicFontFamily,
    fontSize: 28,
    height: 50 / 28,
    fontWeight: FontWeight.w400,
    color: VaslColors.of(context).text,
    leadingDistribution: TextLeadingDistribution.even,
    locale: const Locale('ar'),
  );
}

ThemeData vaslTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark
      ? VaslColors.dark
      : VaslColors.light;
  final text = _textTheme(colors);
  final hairline = BorderSide(color: colors.hairline, width: VaslSize.hairline);
  final button = ButtonStyle(
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    minimumSize: const WidgetStatePropertyAll(
      Size(VaslSize.target, VaslSize.target),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: VaslSpace.s24),
    ),
    textStyle: WidgetStatePropertyAll(text.labelLarge),
  );
  final surface = Color.alphaBlend(
    colors.text.withValues(alpha: VaslTint.card),
    colors.background,
  );
  OutlineInputBorder field(Color color, [double width = VaslSize.hairline]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(VaslRadius.small),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.background,
      secondary: colors.accent,
      onSecondary: colors.background,
      error: colors.error,
      onError: colors.background,
      surface: colors.background,
      onSurface: colors.text,
      onSurfaceVariant: colors.muted,
      outline: colors.muted,
      outlineVariant: colors.hairline,
    ),
    scaffoldBackgroundColor: colors.background,
    textTheme: text,
    iconTheme: IconThemeData(color: colors.text, size: VaslSize.icon),
    extensions: [colors],
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.background,
      foregroundColor: colors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(color: colors.text, size: VaslSize.icon),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.background,
      elevation: 0,
    ),
    cardTheme: CardThemeData(color: colors.background, elevation: 0),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.background,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VaslRadius.large),
        side: hairline,
      ),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyLarge,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.background,
      modalBackgroundColor: colors.background,
      elevation: 0,
      modalElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(VaslRadius.large),
        ),
        side: hairline,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colors.hairline,
      thickness: VaslSize.hairline,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: VaslSpace.screenEdge,
      ),
      titleTextStyle: text.bodyLarge,
      subtitleTextStyle: text.bodySmall,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.all(VaslSpace.s16),
      hintStyle: text.bodyLarge?.copyWith(color: colors.muted),
      errorMaxLines: 3,
      border: field(colors.muted),
      enabledBorder: field(colors.muted),
      focusedBorder: field(colors.accent, VaslSize.hairline * 2),
      errorBorder: field(colors.error),
      focusedErrorBorder: field(colors.error, VaslSize.hairline * 2),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VaslRadius.small),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: button.copyWith(
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: VaslSpace.s24,
            vertical: VaslSpace.s16,
          ),
        ),
        backgroundBuilder: (context, states, child) => DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: states.contains(WidgetState.disabled)
                ? null
                : accentGradient(colors),
            shadows: [
              if (!states.contains(WidgetState.disabled))
                BoxShadow(
                  color: colors.accent.withValues(alpha: VaslTint.glow),
                  blurRadius: VaslSpace.s16,
                ),
            ],
          ),
          child: child,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button.copyWith(
        side: const WidgetStatePropertyAll(BorderSide.none),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.muted
              : colors.text,
        ),
        iconColor: WidgetStatePropertyAll(colors.accent),
        // A gradient edge around a tinted fill.
        backgroundBuilder: (context, states, child) {
          final disabled = states.contains(WidgetState.disabled);
          return DecoratedBox(
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: disabled ? colors.hairline : null,
              gradient: disabled ? null : accentGradient(colors),
            ),
            child: Padding(
              padding: const EdgeInsets.all(VaslSize.hairline),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        colors.accent.withValues(
                          alpha: disabled ? 0 : VaslTint.selected,
                        ),
                        colors.background,
                      ),
                      surface,
                    ],
                  ),
                ),
                child: child,
              ),
            ),
          );
        },
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: button),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button.copyWith(elevation: const WidgetStatePropertyAll(0)),
    ),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
    ),
  );
}

TextTheme _textTheme(VaslColors colors) {
  TextStyle style(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color, {
    bool tabular = false,
  }) {
    return TextStyle(
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: 0,
      fontWeight: weight,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  final numeral = style(48, 52, FontWeight.w300, colors.text, tabular: true);
  final title = style(20, 28, FontWeight.w500, colors.text);
  final body = style(16, 24, FontWeight.w400, colors.text);
  final bodyStrong = style(16, 24, FontWeight.w500, colors.text);
  final caption = style(14, 20, FontWeight.w400, colors.muted);

  return TextTheme(
    displayLarge: style(96, 100, FontWeight.w300, colors.text, tabular: true),
    displayMedium: numeral,
    displaySmall: numeral,
    headlineLarge: title,
    headlineMedium: title,
    headlineSmall: title,
    titleLarge: title,
    titleMedium: bodyStrong,
    titleSmall: style(14, 20, FontWeight.w500, colors.muted),
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: bodyStrong,
    labelMedium: caption,
    labelSmall: caption,
  );
}
