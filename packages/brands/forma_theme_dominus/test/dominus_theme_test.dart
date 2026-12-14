import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_dominus/forma_theme_dominus.dart';
import 'package:forma_theme_dominus/theme/dominus_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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

    testWidgets('registers a FormaThemeExtension with Dominus colors', (
      tester,
    ) async {
      late FormaThemeExtension ext;
      await tester.pumpWidget(
        MaterialApp(
          theme: DominusTheme.dark,
          home: Builder(
            builder: (context) {
              ext = Theme.of(context).extension<FormaThemeExtension>()!;
              return const SizedBox();
            },
          ),
        ),
      );

      // Base slots.
      expect(ext.primaryColor, DominusColors.brandPrimary);
      expect(ext.appBackground, DominusColors.bgCanvas);
      expect(ext.cardBackground, DominusColors.bgSurface);
      // Extended brand-state slots.
      expect(ext.primaryHover, DominusColors.brandPrimaryHover);
      expect(ext.primaryPress, DominusColors.brandPrimaryPress);
      expect(ext.onPrimary, DominusColors.textOnPrimary);
      expect(ext.surfaceElevated, DominusColors.bgSurfaceElevated);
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
