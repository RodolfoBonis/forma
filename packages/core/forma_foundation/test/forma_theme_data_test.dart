import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

FormaColors _uniform(Color c) {
  final tone = FormaFeedbackTone(solid: c, soft: c, onSoft: c);
  return FormaColors(
    bg: FormaBgColors(canvas: c, subtle: c),
    surface: FormaSurfaceColors(base: c, raised: c, sunken: c),
    text: FormaTextColors(
      primary: c,
      secondary: c,
      tertiary: c,
      disabled: c,
      brand: c,
      onBrand: c,
    ),
    border: FormaBorderColors(subtle: c, base: c, strong: c, focus: c),
    icon: FormaIconColors(base: c, muted: c, onBrand: c),
    brand: FormaBrandColors(
      base: c,
      hover: c,
      pressed: c,
      soft: c,
      softBorder: c,
      subtle: c,
    ),
    secondary: FormaSecondaryColors(base: c, soft: c),
    accent: FormaAccentColors(base: c, soft: c),
    feedback: FormaFeedbackColors(
      success: tone,
      warning: tone,
      danger: tone,
      info: tone,
    ),
  );
}

void main() {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  group('FormaThemeData', () {
    test('copyWith, lerp and equality', () {
      final a = FormaThemeData(colors: _uniform(black));
      final b = FormaThemeData(colors: _uniform(white));
      expect(a, FormaThemeData(colors: _uniform(black)));
      expect(a.copyWith(colors: _uniform(white)), b);
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      // lerp(null) returns the receiver unchanged.
      expect(a.lerp(null, 0.5), a);
    });
  });

  group('context.forma', () {
    testWidgets('resolves when a FormaThemeData is registered', (tester) async {
      final colors = _uniform(const Color(0xFF123456));
      late FormaColors read;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: <ThemeExtension<dynamic>>[
              FormaThemeData(colors: colors),
            ],
          ),
          home: Builder(
            builder: (context) {
              read = context.forma.colors;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read.bg.canvas, const Color(0xFF123456));
      expect(read, colors);
    });

    testWidgets('throws an actionable error when absent', (tester) async {
      Object? caught;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              try {
                context.forma;
              } on Object catch (e) {
                caught = e;
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(caught, isA<FlutterError>());
      expect(caught.toString(), contains('No FormaThemeData found'));
    });
  });
}
