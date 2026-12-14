import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_gestalar/theme/gestalar_effects.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_theme.dart';
import 'package:forma_theme_gestalar/tokens/gestalar_metrics.dart';
import 'package:material_ui/material_ui.dart';

/// Parity: the generated GestalarEffects must reproduce the exact elevation
/// shadows and motion durations Gestalar hand-wrote before v4 phase 2c-2
/// (ink/900 tinted two-layer shadows; motion 120/200/320/480), and the legacy
/// `GestalarElevation` / `GestalarThemeExtension` defaults must still equal
/// them (single source of truth: `tokens/`).
void main() {
  group('GestalarEffects elevation values', () {
    test('level1 — y1 blur2 @6% + y2 blur8 @5%', () {
      expect(GestalarEffects.level1, const <BoxShadow>[
        BoxShadow(
          color: Color.fromRGBO(43, 35, 32, 0.06),
          offset: Offset(0, 1),
          blurRadius: 2,
        ),
        BoxShadow(
          color: Color.fromRGBO(43, 35, 32, 0.05),
          offset: Offset(0, 2),
          blurRadius: 8,
        ),
      ]);
      // Alpha is preserved exactly (not rounded to a byte).
      expect(GestalarEffects.level1[0].color.a, 0.06);
      expect(GestalarEffects.level1[1].color.a, 0.05);
      // Spread defaults to zero, as in the pre-v4 shadows.
      expect(GestalarEffects.level1[0].spreadRadius, 0);
    });

    test('level2 — y2 blur4 @6% + y8 blur24 @8%', () {
      expect(GestalarEffects.level2, const <BoxShadow>[
        BoxShadow(
          color: Color.fromRGBO(43, 35, 32, 0.06),
          offset: Offset(0, 2),
          blurRadius: 4,
        ),
        BoxShadow(
          color: Color.fromRGBO(43, 35, 32, 0.08),
          offset: Offset(0, 8),
          blurRadius: 24,
        ),
      ]);
      expect(GestalarEffects.level2[1].color.a, 0.08);
    });

    test('level3 — y4 blur8 @8% + y16 blur48 @14%', () {
      expect(GestalarEffects.level3, const <BoxShadow>[
        BoxShadow(
          color: Color.fromRGBO(43, 35, 32, 0.08),
          offset: Offset(0, 4),
          blurRadius: 8,
        ),
        BoxShadow(
          color: Color.fromRGBO(43, 35, 32, 0.14),
          offset: Offset(0, 16),
          blurRadius: 48,
        ),
      ]);
      expect(GestalarEffects.level3[1].color.a, 0.14);
    });
  });

  group('GestalarEffects motion values', () {
    test('durations are 120 / 200 / 320 / 480 ms', () {
      expect(GestalarEffects.instant, const Duration(milliseconds: 120));
      expect(GestalarEffects.fast, const Duration(milliseconds: 200));
      expect(GestalarEffects.base, const Duration(milliseconds: 320));
      expect(GestalarEffects.slow, const Duration(milliseconds: 480));
    });

    test('easing curves are inherited from the shared core defaults', () {
      void expectCubic(Curve curve, Cubic expected) {
        final c = curve as Cubic;
        expect(c.a, expected.a);
        expect(c.b, expected.b);
        expect(c.c, expected.c);
        expect(c.d, expected.d);
      }

      expectCubic(GestalarEffects.standard, Curves.easeOutCubic);
      expectCubic(GestalarEffects.decelerate, Curves.easeOut);
      expectCubic(GestalarEffects.inOut, Curves.easeInOut);
    });
  });

  group('single source of truth', () {
    test('GestalarElevation.levelN re-exposes the generated lists', () {
      expect(
        identical(GestalarElevation.level1, GestalarEffects.level1),
        isTrue,
      );
      expect(
        identical(GestalarElevation.level2, GestalarEffects.level2),
        isTrue,
      );
      expect(
        identical(GestalarElevation.level3, GestalarEffects.level3),
        isTrue,
      );
    });

    test('GestalarThemeExtension defaults come from the generated holder', () {
      const tokens = GestalarTheme.lightTokens;
      expect(tokens.motionInstant, const Duration(milliseconds: 120));
      expect(tokens.motionFast, const Duration(milliseconds: 200));
      expect(tokens.motionBase, const Duration(milliseconds: 320));
      expect(tokens.motionSlow, const Duration(milliseconds: 480));
      expect(tokens.elevation1, GestalarEffects.level1);
      expect(tokens.elevation2, GestalarEffects.level2);
      expect(tokens.elevation3, GestalarEffects.level3);
      // The Gestalar-only motion tokens are untouched by this phase.
      expect(tokens.motionCelebrate, const Duration(milliseconds: 1200));
      expect(tokens.listStagger, const Duration(milliseconds: 40));
    });
  });

  group('GestalarTheme exposes GestalarEffects through context.forma', () {
    for (final (name, theme) in <(String, ThemeData)>[
      ('light', GestalarTheme.light),
      ('dark', GestalarTheme.dark),
    ]) {
      testWidgets('$name registers GestalarEffects elevation & motion', (
        tester,
      ) async {
        late FormaThemeData forma;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Builder(
              builder: (context) {
                forma = context.forma;
                return const SizedBox();
              },
            ),
          ),
        );
        expect(forma.elevation, GestalarEffects.elevation);
        expect(forma.motion, GestalarEffects.motion);
      });
    }
  });
}
