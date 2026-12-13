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

  group('FormaColors.fromLegacy', () {
    // A distinct colour per legacy slot, so a swapped mapping fails loudly
    // instead of two slots coincidentally matching.
    const appBackground = Color(0xFF000001);
    const cardBackground = Color(0xFF000002);
    const surfaceElevated = Color(0xFF000003);
    const primaryColor = Color(0xFF000004);
    const primaryHover = Color(0xFF000005);
    const primaryPress = Color(0xFF000006);
    const primarySurface = Color(0xFF000007);
    const primaryBorder = Color(0xFF000008);
    const primarySubtle = Color(0xFF000009);
    const onPrimary = Color(0xFF00000A);
    const secondaryColor = Color(0xFF00000B);
    const secondarySurface = Color(0xFF00000C);
    const accentColor = Color(0xFF00000D);
    const accentSurface = Color(0xFF00000E);
    const textPrimary = Color(0xFF00000F);
    const textMuted = Color(0xFF000010);
    const textHint = Color(0xFF000011);
    const border = Color(0xFF000012);
    const borderStrong = Color(0xFF000013);
    const successColor = Color(0xFF000014);
    const successSurface = Color(0xFF000015);
    const successText = Color(0xFF000016);
    const warningColor = Color(0xFF000017);
    const warningSurface = Color(0xFF000018);
    const warningText = Color(0xFF000019);
    const urgencySurface = Color(0xFF00001A);
    const errorColor = Color(0xFF00001B);
    const errorSurface = Color(0xFF00001C);
    const errorText = Color(0xFF00001D);
    const infoSurface = Color(0xFF00001E);
    const infoText = Color(0xFF00001F);

    FormaThemeExtension legacy({bool withOptionals = true}) =>
        FormaThemeExtension(
          appBackground: appBackground,
          cardBackground: cardBackground,
          primaryColor: primaryColor,
          primarySurface: primarySurface,
          primaryBorder: primaryBorder,
          secondaryColor: secondaryColor,
          secondarySurface: secondarySurface,
          accentColor: accentColor,
          accentSurface: accentSurface,
          textPrimary: textPrimary,
          textMuted: textMuted,
          textHint: textHint,
          border: border,
          borderStrong: borderStrong,
          successColor: successColor,
          successSurface: successSurface,
          successText: successText,
          warningColor: warningColor,
          warningSurface: warningSurface,
          warningText: warningText,
          urgencySurface: urgencySurface,
          errorColor: errorColor,
          errorSurface: errorSurface,
          errorText: errorText,
          infoSurface: infoSurface,
          infoText: infoText,
          primaryHover: withOptionals ? primaryHover : null,
          primaryPress: withOptionals ? primaryPress : null,
          primarySubtle: withOptionals ? primarySubtle : null,
          onPrimary: withOptionals ? onPrimary : null,
          surfaceElevated: withOptionals ? surfaceElevated : null,
        );

    test('maps every mapped legacy slot to its v4 token', () {
      final v4 = FormaColors.fromLegacy(legacy());
      expect(v4.bg.canvas, appBackground, reason: 'appBackground');
      expect(v4.surface.base, cardBackground, reason: 'cardBackground');
      expect(v4.surface.raised, surfaceElevated, reason: 'surfaceElevated');
      expect(v4.brand.base, primaryColor, reason: 'primaryColor');
      expect(v4.brand.hover, primaryHover, reason: 'primaryHover');
      expect(v4.brand.pressed, primaryPress, reason: 'primaryPress');
      expect(v4.brand.soft, primarySurface, reason: 'primarySurface');
      expect(v4.brand.softBorder, primaryBorder, reason: 'primaryBorder');
      expect(v4.brand.subtle, primarySubtle, reason: 'primarySubtle');
      expect(v4.text.onBrand, onPrimary, reason: 'onPrimary');
      expect(v4.secondary.base, secondaryColor, reason: 'secondaryColor');
      expect(v4.secondary.soft, secondarySurface, reason: 'secondarySurface');
      expect(v4.accent.base, accentColor, reason: 'accentColor');
      expect(v4.accent.soft, accentSurface, reason: 'accentSurface');
      expect(v4.text.primary, textPrimary, reason: 'textPrimary');
      expect(v4.text.secondary, textMuted, reason: 'textMuted');
      expect(v4.text.tertiary, textHint, reason: 'textHint');
      expect(v4.border.base, border, reason: 'border');
      expect(v4.border.strong, borderStrong, reason: 'borderStrong');
      expect(v4.feedback.success.solid, successColor);
      expect(v4.feedback.success.soft, successSurface);
      expect(v4.feedback.success.onSoft, successText);
      expect(v4.feedback.warning.solid, warningColor);
      expect(v4.feedback.warning.soft, warningSurface);
      expect(v4.feedback.warning.onSoft, warningText);
      expect(v4.feedback.danger.solid, errorColor);
      expect(v4.feedback.danger.soft, errorSurface);
      expect(v4.feedback.danger.onSoft, errorText);
      expect(v4.feedback.info.soft, infoSurface);
      expect(v4.feedback.info.onSoft, infoText);
    });

    test('fills each v4-only token from its legacyFallback', () {
      final v4 = FormaColors.fromLegacy(legacy());
      expect(v4.bg.subtle, appBackground, reason: 'bg.subtle -> bg.canvas');
      expect(
        v4.surface.sunken,
        appBackground,
        reason: 'surface.sunken -> bg.canvas',
      );
      expect(
        v4.text.disabled,
        textHint,
        reason: 'text.disabled -> text.tertiary',
      );
      expect(v4.text.brand, primaryColor, reason: 'text.brand -> brand.base');
      expect(v4.border.subtle, border, reason: 'border.subtle -> border.base');
      expect(
        v4.border.focus,
        primaryColor,
        reason: 'border.focus -> brand.base',
      );
      expect(v4.icon.base, textPrimary, reason: 'icon.base -> text.primary');
      expect(v4.icon.muted, textHint, reason: 'icon.muted -> text.tertiary');
      expect(
        v4.icon.onBrand,
        onPrimary,
        reason: 'icon.onBrand -> text.onBrand',
      );
      expect(
        v4.feedback.info.solid,
        infoText,
        reason: 'feedback.info.solid -> feedback.info.onSoft',
      );
    });

    test('unset optional slots take their resolved* fallbacks', () {
      final v4 = FormaColors.fromLegacy(legacy(withOptionals: false));
      // resolvedSurfaceElevated -> cardBackground.
      expect(v4.surface.raised, cardBackground);
      // resolvedPrimaryHover / Press -> primaryColor.
      expect(v4.brand.hover, primaryColor);
      expect(v4.brand.pressed, primaryColor);
      // resolvedPrimarySubtle -> primarySurface.
      expect(v4.brand.subtle, primarySurface);
      // resolvedOnPrimary -> opaque white.
      expect(v4.text.onBrand, const Color(0xFFFFFFFF));
      expect(v4.icon.onBrand, const Color(0xFFFFFFFF));
    });
  });
}
