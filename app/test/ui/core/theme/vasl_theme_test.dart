import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';

const _palette = {
  Brightness.dark: (
    background: Color(0xFF0B0B0B),
    text: Color(0xFFF1EFE8),
    muted: Color(0xFF888780),
    hairline: Color(0xFF2C2C2A),
    accent: Color(0xFF5DCAA5),
    error: Color(0xFFF09595),
  ),
  Brightness.light: (
    background: Color(0xFFF7F5F0),
    text: Color(0xFF2C2C2A),
    muted: Color(0xFF5F5E5A),
    hairline: Color(0xFFD3D1C7),
    accent: Color(0xFF0F6E56),
    error: Color(0xFFA32D2D),
  ),
};

typedef _Role = ({double size, double height, FontWeight weight, bool muted});

const _counter = (
  size: 96.0,
  height: 100.0,
  weight: FontWeight.w300,
  muted: false,
);
const _numeral = (
  size: 48.0,
  height: 52.0,
  weight: FontWeight.w300,
  muted: false,
);
const _title = (
  size: 20.0,
  height: 28.0,
  weight: FontWeight.w500,
  muted: false,
);
const _body = (size: 16.0, height: 24.0, weight: FontWeight.w400, muted: false);
const _bodyStrong = (
  size: 16.0,
  height: 24.0,
  weight: FontWeight.w500,
  muted: false,
);
const _caption = (
  size: 14.0,
  height: 20.0,
  weight: FontWeight.w400,
  muted: true,
);
const _captionStrong = (
  size: 14.0,
  height: 20.0,
  weight: FontWeight.w500,
  muted: true,
);

Map<String, (TextStyle?, _Role)> _slots(TextTheme t) => {
  'displayLarge': (t.displayLarge, _counter),
  'displayMedium': (t.displayMedium, _numeral),
  'displaySmall': (t.displaySmall, _numeral),
  'headlineLarge': (t.headlineLarge, _title),
  'headlineMedium': (t.headlineMedium, _title),
  'headlineSmall': (t.headlineSmall, _title),
  'titleLarge': (t.titleLarge, _title),
  'titleMedium': (t.titleMedium, _bodyStrong),
  'titleSmall': (t.titleSmall, _captionStrong),
  'bodyLarge': (t.bodyLarge, _body),
  'bodyMedium': (t.bodyMedium, _body),
  'bodySmall': (t.bodySmall, _caption),
  'labelLarge': (t.labelLarge, _bodyStrong),
  'labelMedium': (t.labelMedium, _caption),
  'labelSmall': (t.labelSmall, _caption),
};

void main() {
  for (final brightness in Brightness.values) {
    final expected = _palette[brightness]!;

    group('${brightness.name} theme', () {
      final theme = vaslTheme(brightness);
      final colors = theme.extension<VaslColors>()!;

      test('uses the Vasl palette', () {
        expect(colors.background, expected.background);
        expect(colors.text, expected.text);
        expect(colors.muted, expected.muted);
        expect(colors.hairline, expected.hairline);
        expect(colors.accent, expected.accent);
        expect(colors.error, expected.error);
      });

      test('maps the palette onto the ColorScheme', () {
        final scheme = theme.colorScheme;

        expect(scheme.primary, expected.accent);
        expect(scheme.secondary, expected.accent);
        expect(scheme.onPrimary, expected.background);
        expect(scheme.onSecondary, expected.background);
        expect(scheme.surface, expected.background);
        expect(scheme.onSurface, expected.text);
        expect(scheme.onSurfaceVariant, expected.muted);
        expect(scheme.outline, expected.muted);
        expect(scheme.outlineVariant, expected.hairline);
        expect(scheme.error, expected.error);
        expect(scheme.onError, expected.background);
      });

      test('text, muted, accent and error reach 4.5 on the background', () {
        for (final color in [
          colors.text,
          colors.muted,
          colors.accent,
          colors.error,
        ]) {
          expect(
            contrastRatio(color, colors.background),
            greaterThanOrEqualTo(4.5),
            reason: '$color',
          );
        }
      });

      test('cards have no elevation', () {
        expect(theme.cardTheme.elevation, 0);
      });

      test('buttons are pills', () {
        for (final style in [
          theme.filledButtonTheme.style,
          theme.outlinedButtonTheme.style,
          theme.textButtonTheme.style,
          theme.elevatedButtonTheme.style,
          theme.segmentedButtonTheme.style,
        ]) {
          expect(style?.shape?.resolve(const {}), isA<StadiumBorder>());
        }
      });

      for (final MapEntry(key: slot, value: (style, role)) in _slots(
        theme.textTheme,
      ).entries) {
        test('$slot follows the type table', () {
          expect(style!.fontSize, role.size);
          expect(style.fontSize, greaterThanOrEqualTo(14));
          expect(style.height, closeTo(role.height / role.size, 1e-9));
          expect(style.fontWeight, role.weight);
          expect(style.color, role.muted ? expected.muted : expected.text);
        });
      }

      test('counter and numerals use tabular figures', () {
        for (final style in [
          theme.textTheme.displayLarge,
          theme.textTheme.displayMedium,
          theme.textTheme.displaySmall,
        ]) {
          expect(
            style!.fontFeatures,
            contains(const FontFeature.tabularFigures()),
          );
        }
      });
    });
  }
}
