import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_plantao_facil/theme/pf_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('alertBanner.urgencySurface (per-mode component token)', () {
    test('light overrides to PfColors.urgencySurface (#FFF8E8)', () {
      final forma = PlantaoFacilTheme.light.extension<FormaThemeData>()!;
      expect(
        forma.components.alertBanner.urgencySurface,
        PfColors.urgencySurface,
      );
      expect(PfColors.urgencySurface, const Color(0xFFFFF8E8));
    });
  });

  group('PlantaoFacilTheme', () {
    testWidgets('exposes PfEffects (the shared core defaults) via '
        'context.forma', (tester) async {
      late FormaThemeData forma;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlantaoFacilTheme.light,
          home: Builder(
            builder: (context) {
              forma = context.forma;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(forma.elevation, PfEffects.elevation);
      expect(forma.motion, PfEffects.motion);
      // Plantao Facil authors no effects.json, so its holder is the shared
      // core defaults.
      expect(forma.elevation, FormaEffectsDefaults.elevation);
      expect(forma.motion, FormaEffectsDefaults.motion);
    });
  });

  // Phase 3c: Plantão Fácil moved off FormaMaterialSpec.seedOnly onto the full
  // Material treatment. Each test below reads the value the aligned spec
  // produces; all would fail if the spec reverted to seedOnly (the scheme
  // would be the plain seeded one and every sub-theme its Material default).
  group('PlantaoFacilTheme.light Material customisation (engine spec)', () {
    final theme = PlantaoFacilTheme.light;
    final forma = theme.extension<FormaThemeData>()!;

    test('maps the scheme (indigo secondary as Material secondary)', () {
      final s = theme.colorScheme;
      expect(s.primary, forma.colors.brand.base);
      expect(s.secondary, forma.colors.secondary.base);
      expect(s.surface, forma.colors.surface.base);
      expect(s.surfaceContainer, forma.colors.surface.raised);
      // The mapped primary is the exact brand colour, not the seeded tone.
      final seeded = ColorScheme.fromSeed(seedColor: PfColors.primary700);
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
      // Default elevation (the brand sets none).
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

    test('tooltip inverts (darkest neutral surface, white label)', () {
      expect(
        (theme.tooltipTheme.decoration! as BoxDecoration).color,
        PfColors.neutral900,
      );
      expect(theme.tooltipTheme.textStyle?.color, PfColors.white);
    });

    test('merges the TextTheme over Material typography', () {
      final body = theme.textTheme.bodyMedium!;
      expect(body.decoration, TextDecoration.none);
      expect(body.decorationColor, isNotNull);
    });
  });
}
