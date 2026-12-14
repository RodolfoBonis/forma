// Holds, in CI, the render fact the phase-3a docs cite: under Gestalar (whose
// fonts pin the `wght` axis via `fontVariations`), a `fontWeight` set on top of
// a theme style does NOT move the axis, but a requested weight >= w600 still
// makes the engine synthesise bold. So w400 and w500 render identical pixels,
// w600 and w700 render identical pixels, and the two pairs differ. This is why
// Gestalar cannot carry component-token weights that assume `fontWeight` is
// cosmetic (tokens/README.md, component_tokens_evidence_test.dart).
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Gestalar synthesises bold at w600, not at the pinned axis', (
    tester,
  ) async {
    final base = GestalarTheme.light.textTheme.bodyMedium!;
    // The base pins the wght axis to 400; copyWith below keeps that axis and
    // only changes the fontWeight field.
    expect(base.fontVariations, contains(const ui.FontVariation('wght', 400)));

    const weights = <FontWeight>[
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ];
    final buffers = <FontWeight, Uint8List>{};

    for (final w in weights) {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: GestalarTheme.light,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: ColoredBox(
                  color: const Color(0xFFFFFFFF),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('Ragxy', style: base.copyWith(fontWeight: w)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bytes = await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData();
        image.dispose();
        return data!.buffer.asUint8List();
      });
      buffers[w] = bytes!;
    }

    bool identicalPixels(FontWeight a, FontWeight b) =>
        listEquals(buffers[a], buffers[b]);

    // Below the synthetic-bold threshold: identical.
    expect(identicalPixels(FontWeight.w400, FontWeight.w500), isTrue);
    // At/above it: identical to each other, bolder than the pair below.
    expect(identicalPixels(FontWeight.w600, FontWeight.w700), isTrue);
    // The two pairs differ — the `fontWeight` field changed pixels.
    expect(identicalPixels(FontWeight.w400, FontWeight.w600), isFalse);
    expect(identicalPixels(FontWeight.w500, FontWeight.w700), isFalse);
  });
}
