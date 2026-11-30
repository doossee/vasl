import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';
import 'package:vasl/ui/core/widgets/vasl_card.dart';

void main() {
  for (final colors in [VaslColors.dark, VaslColors.light]) {
    final brightness = colors == VaslColors.dark
        ? Brightness.dark
        : Brightness.light;
    test('${brightness.name}: button text reaches 4.5 on every gradient '
        'shade', () {
      for (final shade in accentShades(colors)) {
        expect(
          contrastRatio(colors.background, shade),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    for (final highlighted in [false, true]) {
      testWidgets('${brightness.name}, highlighted $highlighted: text, muted '
          'and accent reach 4.5 on the card', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: vaslTheme(brightness),
            home: VaslCard(highlighted: highlighted, child: const SizedBox()),
          ),
        );

        final card = tester
            .widget<Material>(
              find.descendant(
                of: find.byType(VaslCard),
                matching: find.byType(Material),
              ),
            )
            .color!;

        for (final color in [colors.text, colors.muted, colors.accent]) {
          expect(contrastRatio(color, card), greaterThanOrEqualTo(4.5));
        }
      });
    }
  }
}
