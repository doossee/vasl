import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/ui/core/theme/vasl_theme.dart';
import 'package:vasl/ui/core/widgets/vasl_backdrop.dart';

void main() {
  for (final colors in [VaslColors.dark, VaslColors.light]) {
    final brightness = colors == VaslColors.dark
        ? Brightness.dark
        : Brightness.light;

    testWidgets('${brightness.name}: text and errors reach 4.5 on every pixel '
        'of the ring behind a screen', (tester) async {
      const boundary = Key('boundary');
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: vaslTheme(brightness),
          home: const RepaintBoundary(
            key: boundary,
            child: Scaffold(
              body: VaslBackdrop(
                style: VaslBackdropStyle.ring,
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      final pixels = <Color>{};
      await tester.runAsync(() async {
        final image = await tester
            .renderObject<RenderRepaintBoundary>(find.byKey(boundary))
            .toImage();
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        for (var i = 0; i < bytes.lengthInBytes; i += 4) {
          pixels.add(
            Color.fromARGB(
              255,
              bytes.getUint8(i),
              bytes.getUint8(i + 1),
              bytes.getUint8(i + 2),
            ),
          );
        }
        image.dispose();
      });

      expect(pixels.length, greaterThan(1), reason: 'the ring is drawn');
      for (final color in [colors.text, colors.error]) {
        final worst = pixels
            .map((pixel) => contrastRatio(color, pixel))
            .reduce((a, b) => a < b ? a : b);
        expect(worst, greaterThanOrEqualTo(4.5), reason: '$color');
      }
    });
  }
}
