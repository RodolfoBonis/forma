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

  // Phase 3c: Dominus moved off FormaMaterialSpec.seedOnly onto the full
  // Material treatment. Each test reads the value the aligned spec produces;
  // all would fail if the spec reverted to seedOnly (the scheme would be the
  // plain seeded one and every sub-theme its Material default).
  group('DominusTheme.dark Material customisation (engine spec)', () {
    final theme = DominusTheme.dark;
    final forma = theme.extension<FormaThemeData>()!;

    test('maps the scheme (rose secondary as Material secondary)', () {
      final s = theme.colorScheme;
      expect(s.primary, forma.colors.brand.base);
      expect(s.secondary, forma.colors.secondary.base);
      expect(s.surface, forma.colors.surface.base);
      expect(s.surfaceContainer, forma.colors.surface.raised);
      // The mapped primary is the exact brand colour, not the seeded tone.
      final seeded = ColorScheme.fromSeed(
        seedColor: DominusColors.brandPrimary,
        brightness: Brightness.dark,
      );
      expect(s.primary, isNot(seeded.primary));
    });

    test('keeps the default splash (not NoSplash)', () {
      expect(theme.splashFactory, isNot(NoSplash.splashFactory));
    });

    test('paints the surface overlays', () {
      expect(theme.canvasColor, forma.colors.bg.canvas);
      expect(theme.dividerColor, forma.colors.border.subtle);
      expect(
        theme.hoverColor,
        forma.colors.text.primary.withValues(alpha: 0.04),
      );
      expect(theme.dividerTheme.color, forma.colors.border.subtle);
      expect(theme.textSelectionTheme.cursorColor, forma.colors.brand.base);
    });

    test('focus colour comes from the v4 focus border at 0.12', () {
      expect(
        theme.focusColor,
        forma.colors.border.focus.withValues(alpha: 0.12),
      );
    });

    test('checkbox radius is the core subtle radius (4)', () {
      final shape = theme.checkboxTheme.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(FormaRadius.subtle));
      expect(FormaRadius.subtle, 4);
    });

    test('dialog — card background, transparent tint, default elevation', () {
      expect(theme.dialogTheme.backgroundColor, forma.colors.surface.base);
      expect(theme.dialogTheme.surfaceTintColor, Colors.transparent);
      expect(theme.dialogTheme.elevation, isNull);
    });

    test('snackbar floats on the raised surface', () {
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(theme.snackBarTheme.backgroundColor, forma.colors.surface.raised);
    });

    test('bottom sheet on the raised surface', () {
      expect(
        theme.bottomSheetTheme.backgroundColor,
        forma.colors.surface.raised,
      );
      expect(theme.bottomSheetTheme.surfaceTintColor, Colors.transparent);
    });

    test('progress indicator uses the brand colour and soft track', () {
      expect(theme.progressIndicatorTheme.color, forma.colors.brand.base);
      expect(
        theme.progressIndicatorTheme.linearTrackColor,
        forma.colors.brand.soft,
      );
    });

    test('scrollbar thumb from muted text', () {
      expect(
        theme.scrollbarTheme.thumbColor!.resolve(<WidgetState>{}),
        forma.colors.text.secondary.withValues(alpha: 0.35),
      );
    });

    test('popup-menu and menu surfaces on the raised surface', () {
      expect(theme.popupMenuTheme.color, forma.colors.surface.raised);
      expect(theme.popupMenuTheme.elevation, 8);
      expect(
        theme.menuTheme.style!.backgroundColor!.resolve(<WidgetState>{}),
        forma.colors.surface.raised,
      );
    });

    test('tooltip inverts (light surface, dark label)', () {
      expect(
        (theme.tooltipTheme.decoration! as BoxDecoration).color,
        DominusColors.textPrimary,
      );
      expect(theme.tooltipTheme.textStyle?.color, DominusColors.bgCanvas);
    });

    test('merges the TextTheme over Material typography', () {
      final body = theme.textTheme.bodyMedium!;
      expect(body.decoration, TextDecoration.none);
      expect(body.decorationColor, isNotNull);
    });
  });
}
