import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_dominus/forma_theme_dominus.dart';
import 'package:forma_theme_dominus/theme/dominus_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('alertBanner.urgencySurface (per-mode component token)', () {
    test('dark overrides to DominusColors.safewordSurface (#2E1413)', () {
      final forma = DominusTheme.dark.extension<FormaThemeData>()!;
      expect(
        forma.components.alertBanner.urgencySurface,
        DominusColors.safewordSurface,
      );
      expect(DominusColors.safewordSurface, const Color(0xFF2E1413));
    });
  });

  group('DominusTheme.dark', () {
    testWidgets('is a dark Material 3 theme', (tester) async {
      late ThemeData theme;
      await tester.pumpWidget(
        MaterialApp(
          theme: DominusTheme.dark,
          home: Builder(
            builder: (context) {
              theme = Theme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, DominusColors.bgCanvas);
    });

    testWidgets('registers v4 FormaColors with Dominus colours', (
      tester,
    ) async {
      late FormaColors colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: DominusTheme.dark,
          home: Builder(
            builder: (context) {
              colors = context.forma.colors;
              return const SizedBox();
            },
          ),
        ),
      );

      // Base slots.
      expect(colors.brand.base, DominusColors.brandPrimary);
      expect(colors.bg.canvas, DominusColors.bgCanvas);
      expect(colors.surface.base, DominusColors.bgSurface);
      // Extended brand-state slots.
      expect(colors.brand.hover, DominusColors.brandPrimaryHover);
      expect(colors.brand.pressed, DominusColors.brandPrimaryPress);
      expect(colors.text.onBrand, DominusColors.textOnPrimary);
      expect(colors.surface.raised, DominusColors.bgSurfaceElevated);
    });

    testWidgets('exposes DominusEffects (the shared core defaults) via '
        'context.forma', (tester) async {
      late FormaThemeData forma;
      await tester.pumpWidget(
        MaterialApp(
          theme: DominusTheme.dark,
          home: Builder(
            builder: (context) {
              forma = context.forma;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(forma.elevation, DominusEffects.elevation);
      expect(forma.motion, DominusEffects.motion);
      // Dominus authors no effects.json, so its holder is the core defaults.
      expect(forma.elevation, FormaEffectsDefaults.elevation);
      expect(forma.motion, FormaEffectsDefaults.motion);
    });
  });

  group('DominusTheme.dark is seed-only (no Material customisation)', () {
    test('component sub-themes stay at the Material defaults', () {
      final ref = ThemeData(useMaterial3: true, brightness: Brightness.dark);
      final theme = DominusTheme.dark;
      expect(theme.splashFactory, ref.splashFactory);
      expect(theme.dialogTheme, const DialogThemeData());
      expect(theme.checkboxTheme, const CheckboxThemeData());
      expect(theme.tooltipTheme, const TooltipThemeData());
    });

    test('the colour scheme is the plain seeded scheme (not brand-mapped)', () {
      final seeded = ColorScheme.fromSeed(
        seedColor: DominusColors.brandPrimary,
        brightness: Brightness.dark,
      );
      expect(DominusTheme.dark.colorScheme.primary, seeded.primary);
    });
  });
}
