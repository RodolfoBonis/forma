import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A [FormaColors] whose every token is [c] (handy for structural tests).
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
      onSecondary: c,
      onAccent: c,
      onDanger: c,
      interactive: c,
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

  group('FormaColors', () {
    test('equality is value-based', () {
      expect(_uniform(black), _uniform(black));
      expect(_uniform(black).hashCode, _uniform(black).hashCode);
      expect(_uniform(black), isNot(_uniform(white)));
    });

    test('copyWith replaces only the given group', () {
      final base = _uniform(black);
      final updated = base.copyWith(
        text: const FormaTextColors(
          primary: white,
          secondary: white,
          tertiary: white,
          disabled: white,
          brand: white,
          onBrand: white,
          onSecondary: white,
          onAccent: white,
          onDanger: white,
          interactive: white,
        ),
      );
      expect(updated.text.primary, white);
      // Other groups are untouched.
      expect(updated.bg.canvas, black);
      expect(updated.feedback.success.solid, black);
    });

    test('lerp at t=0 returns the first, t=1 the second', () {
      final a = _uniform(black);
      final b = _uniform(white);
      expect(FormaColors.lerp(a, b, 0), a);
      expect(FormaColors.lerp(a, b, 1), b);
    });

    test('lerp at t=0.5 blends each token', () {
      final a = _uniform(black);
      final b = _uniform(white);
      final mid = FormaColors.lerp(a, b, 0.5);
      final expected = Color.lerp(black, white, 0.5);
      expect(mid.text.primary, expected);
      expect(mid.bg.canvas, expected);
      expect(mid.feedback.danger.onSoft, expected);
      expect(mid.brand.hover, expected);
    });

    test('FormaFeedbackTone lerp/copyWith/equality', () {
      const a = FormaFeedbackTone(solid: black, soft: black, onSoft: black);
      const b = FormaFeedbackTone(solid: white, soft: white, onSoft: white);
      expect(FormaFeedbackTone.lerp(a, b, 0), a);
      expect(FormaFeedbackTone.lerp(a, b, 1), b);
      expect(a.copyWith(solid: white).solid, white);
      expect(a.copyWith(solid: white).soft, black);
      expect(
        a,
        const FormaFeedbackTone(solid: black, soft: black, onSoft: black),
      );
    });
  });
}
