import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.x contrast ratio between two opaque colours, using Flutter's own
/// relative-luminance computation.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final themes = <(String, ThemeData, Brightness)>[
    ('light', GestalarTheme.light, Brightness.light),
    ('dark', GestalarTheme.dark, Brightness.dark),
  ];

  group('GestalarTheme', () {
    for (final (name, theme, brightness) in themes) {
      test('$name registers all Forma + Gestalar extensions', () {
        expect(theme.brightness, brightness);
        expect(theme.extension<FormaThemeExtension>(), isNotNull);
        expect(theme.extension<FormaTypographyExtension>(), isNotNull);
        expect(theme.extension<FormaShapeExtension>(), GestalarTheme.shape);
        expect(theme.extension<GestalarThemeExtension>(), isNotNull);
      });

      test('$name fills every FormaThemeExtension slot', () {
        final c = theme.extension<FormaThemeExtension>()!;
        // Required slots are non-nullable, so compile-time guarantees they are
        // set; assert the optional extended slots are populated too.
        expect(c.primaryHover, isNotNull);
        expect(c.primaryPress, isNotNull);
        expect(c.primarySubtle, isNotNull);
        expect(c.onPrimary, isNotNull);
        expect(c.surfaceElevated, isNotNull);
      });

      test('$name uses the Gestalar shape (mobile, 44pt touch target)', () {
        final s = theme.extension<FormaShapeExtension>()!;
        expect(s.chipRadius, 999);
        expect(s.buttonRadius, 16);
        expect(s.minTouchTarget, 44);
        expect(s.expandButtons, isTrue);
      });

      test(
        '$name typography uses Fraunces for display and DM Sans for body',
        () {
          final t = theme.extension<FormaTypographyExtension>()!;
          // Runtime fetching is off in tests, so styles fall back to the plain
          // family name.
          expect(t.displayHero.fontFamily, 'Fraunces');
          expect(t.h1.fontFamily, 'Fraunces');
          expect(t.body16.fontFamily, 'DM Sans');
          expect(t.caption12.fontFamily, 'DM Sans');
        },
      );
    }

    test('light maps the terracotta brand and sage accent', () {
      final c = GestalarTheme.light.extension<FormaThemeExtension>()!;
      expect(c.primaryColor, GestalarColors.terracotta600);
      expect(c.accentColor, GestalarColors.sage600);
      expect(c.appBackground, GestalarColors.sand100);
      expect(c.textPrimary, GestalarColors.ink900);
      expect(GestalarTheme.light.colorScheme.primary, c.primaryColor);
    });

    test('dark is a warm dark brown, not black', () {
      final c = GestalarTheme.dark.extension<FormaThemeExtension>()!;
      expect(c.appBackground, GestalarColors.ink950);
      expect(c.cardBackground, GestalarColors.ink900);
      // Warm brown canvas: red channel clearly above blue, and not black.
      expect(c.appBackground.r, greaterThan(c.appBackground.b));
      expect(c.appBackground.computeLuminance(), greaterThan(0.0));
    });

    test('Gestalar role / public tokens map to the brand ramps', () {
      final light = GestalarTheme.light.extension<GestalarThemeExtension>()!;
      expect(light.roleGestante, GestalarColors.terracotta500);
      expect(light.roleParceiro, GestalarColors.sage600);
      expect(light.publicColor, GestalarColors.sky700);
      expect(light.surfacePeachSoft, GestalarColors.peach100);
      expect(light.elevation1, isNotEmpty);
      expect(light.motionBase, const Duration(milliseconds: 320));
    });

    test('FormaThemeExtension.lerp halfway yields a blended extension', () {
      final a = GestalarTheme.light.extension<FormaThemeExtension>()!;
      final b = GestalarTheme.dark.extension<FormaThemeExtension>()!;
      final mid = a.lerp(b, 0.5);
      expect(mid.primaryColor, Color.lerp(a.primaryColor, b.primaryColor, 0.5));
    });

    test('GestalarThemeExtension.lerp blends colours and durations', () {
      final a = GestalarTheme.light.extension<GestalarThemeExtension>()!;
      final b = GestalarTheme.dark.extension<GestalarThemeExtension>()!;
      final mid = a.lerp(b, 0.5);
      expect(mid.roleGestante, Color.lerp(a.roleGestante, b.roleGestante, 0.5));
      expect(mid.motionBase, const Duration(milliseconds: 320));
      expect(mid.elevation1.length, a.elevation1.length);
    });

    test('GestalarThemeExtension.copyWith overrides a single field', () {
      final a = GestalarTheme.light.extension<GestalarThemeExtension>()!;
      final b = a.copyWith(publicColor: const Color(0xFF000000));
      expect(b.publicColor, const Color(0xFF000000));
      expect(b.roleGestante, a.roleGestante);
    });
  });

  group('WCAG AA contrast', () {
    // Body / primary-action text must meet AA for normal text (>= 4.5:1).
    for (final (name, theme, _) in themes) {
      test('$name body & action text meet AA (4.5:1)', () {
        final c = theme.extension<FormaThemeExtension>()!;
        final pairs = <(String, Color, Color)>[
          ('textPrimary on appBackground', c.textPrimary, c.appBackground),
          ('textPrimary on cardBackground', c.textPrimary, c.cardBackground),
          ('textMuted on cardBackground', c.textMuted, c.cardBackground),
          ('onPrimary on primaryColor', c.resolvedOnPrimary, c.primaryColor),
        ];
        for (final (label, fg, bg) in pairs) {
          final ratio = _contrast(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason: '$name: $label is ${ratio.toStringAsFixed(2)}:1 (< 4.5)',
          );
        }
      });

      // Semantic / accent "text" tokens are used on their soft surfaces for
      // labels, badges and large text; they must meet the AA large-text / UI
      // threshold (>= 3:1). See the README contrast table for exact ratios —
      // notably light warningText-on-warningSurface (4.29) and dark
      // textHint-on-cardBackground (4.32) sit below small-text AA on purpose.
      test('$name semantic & accent text meet AA large/UI (3:1)', () {
        final c = theme.extension<FormaThemeExtension>()!;
        final g = theme.extension<GestalarThemeExtension>()!;
        final pairs = <(String, Color, Color)>[
          ('textHint on cardBackground', c.textHint, c.cardBackground),
          ('successText on successSurface', c.successText, c.successSurface),
          ('warningText on warningSurface', c.warningText, c.warningSurface),
          ('errorText on errorSurface', c.errorText, c.errorSurface),
          ('infoText on infoSurface', c.infoText, c.infoSurface),
          ('textBrand on primarySurface', g.textBrand, c.primarySurface),
          ('roleGestante on cardBackground', g.roleGestante, c.cardBackground),
          ('roleParceiro on cardBackground', g.roleParceiro, c.cardBackground),
          ('publicColor on cardBackground', g.publicColor, c.cardBackground),
        ];
        for (final (label, fg, bg) in pairs) {
          final ratio = _contrast(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(3.0),
            reason: '$name: $label is ${ratio.toStringAsFixed(2)}:1 (< 3.0)',
          );
        }
      });
    }
  });
}
