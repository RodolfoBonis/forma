import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_spooliq/forma_theme_spooliq.dart';
import 'package:forma_theme_spooliq/theme/spooliq_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('alertBanner.urgencySurface (per-mode component token)', () {
    test('inherits the core default — per-mode feedback.danger.soft', () {
      final light = SpooliqTheme.light.extension<FormaThemeData>()!;
      final dark = SpooliqTheme.dark.extension<FormaThemeData>()!;
      expect(
        light.components.alertBanner.urgencySurface,
        light.colors.feedback.danger.soft,
      );
      expect(
        dark.components.alertBanner.urgencySurface,
        dark.colors.feedback.danger.soft,
      );
      expect(
        light.components.alertBanner.urgencySurface,
        const Color(0xFFF8D7DA),
      );
      expect(
        dark.components.alertBanner.urgencySurface,
        const Color(0xFF2E1517),
      );
    });
  });

  group('SpooliqTheme', () {
    for (final (name, theme, brightness) in [
      ('light', SpooliqTheme.light, Brightness.light),
      ('dark', SpooliqTheme.dark, Brightness.dark),
    ]) {
      test('$name registers the Forma extensions with the desktop shape', () {
        expect(theme.brightness, brightness);
        final forma = theme.extension<FormaThemeData>()!;
        // The v4 shape/density is the compact, pointer-first desktop form.
        expect(forma.shape.button, 8);
        expect(forma.shape.input, 8);
        expect(forma.shape.card, 12);
        expect(forma.shape.chip, 999);
        expect(forma.shape.dialog, 14);
        expect(forma.density.mode, FormaDensityMode.compact);
        expect(forma.density.buttonHeight, 38);
        expect(forma.density.buttonHeightSm, 32);
        expect(forma.density.inputHeight, 38);
        expect(forma.density.minTouchTarget, 32);
        expect(forma.density.fullWidthButtons, isFalse);
        expect(forma.density.visualDensity, VisualDensity.compact);
      });

      test('$name uses the coral brand as primary', () {
        expect(
          theme.extension<FormaThemeData>()!.colors.brand.base,
          SpooliqColors.primary500,
        );
        expect(theme.colorScheme.primary, SpooliqColors.primary500);
      });

      test('$name exposes SpooliqEffects (the shared core defaults)', () {
        final forma = theme.extension<FormaThemeData>()!;
        expect(forma.elevation, SpooliqEffects.elevation);
        expect(forma.motion, SpooliqEffects.motion);
        // SpoolIQ authors no effects.json, so its holder is the core defaults.
        expect(forma.elevation, FormaEffectsDefaults.elevation);
        expect(forma.motion, FormaEffectsDefaults.motion);
      });
    }
  });

  group('SpoolIQ Material customisation (engine spec)', () {
    final cases = <(String, ThemeData, Color, Color)>[
      (
        'light',
        SpooliqTheme.light,
        SpooliqColors.neutral900,
        SpooliqColors.neutral0,
      ),
      (
        'dark',
        SpooliqTheme.dark,
        SpooliqColors.neutral100,
        SpooliqColors.neutral900,
      ),
    ];

    for (final (name, theme, tipBg, tipFg) in cases) {
      final forma = theme.extension<FormaThemeData>()!;

      test('$name uses NoSplash', () {
        expect(theme.splashFactory, NoSplash.splashFactory);
      });

      test('$name maps the scheme (accent as secondary)', () {
        final s = theme.colorScheme;
        expect(s.primary, forma.colors.brand.base);
        expect(s.secondary, forma.colors.accent.base);
        expect(s.surface, forma.colors.surface.base);
        expect(s.surfaceContainer, forma.colors.surface.raised);
      });

      test('$name paints the surface overlays', () {
        expect(theme.canvasColor, forma.colors.bg.canvas);
        expect(theme.dividerColor, forma.colors.border.subtle);
        expect(
          theme.hoverColor,
          forma.colors.text.primary.withValues(alpha: 0.04),
        );
        expect(theme.dividerTheme.color, forma.colors.border.subtle);
        expect(theme.textSelectionTheme.cursorColor, forma.colors.brand.base);
        expect(
          theme.textSelectionTheme.selectionColor,
          forma.colors.brand.base.withValues(alpha: 0.25),
        );
      });

      test('$name focus colour comes from the v4 focus border', () {
        expect(
          theme.focusColor,
          forma.colors.border.focus.withValues(alpha: 0.12),
        );
        // SpoolIQ's focus border is its primary.
        expect(
          theme.focusColor,
          SpooliqColors.primary500.withValues(alpha: 0.12),
        );
      });

      test('$name dialog — elevation 12, card background', () {
        expect(theme.dialogTheme.elevation, 12);
        expect(theme.dialogTheme.backgroundColor, forma.colors.surface.base);
      });

      test('$name checkbox radius is 4', () {
        final shape = theme.checkboxTheme.shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(4));
      });

      test('$name scrollbar thumb from muted text', () {
        expect(
          theme.scrollbarTheme.thumbColor!.resolve(<WidgetState>{}),
          forma.colors.text.secondary.withValues(alpha: 0.35),
        );
      });

      test('$name popup-menu and menu surfaces', () {
        expect(theme.popupMenuTheme.color, forma.colors.surface.raised);
        expect(theme.popupMenuTheme.elevation, 8);
        expect(
          theme.menuTheme.style!.backgroundColor!.resolve(<WidgetState>{}),
          forma.colors.surface.raised,
        );
      });

      test('$name snackbar and progress indicator', () {
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
        expect(
          theme.snackBarTheme.backgroundColor,
          forma.colors.surface.raised,
        );
        expect(theme.progressIndicatorTheme.color, forma.colors.brand.base);
      });

      test('$name tooltip colours per brightness', () {
        expect((theme.tooltipTheme.decoration! as BoxDecoration).color, tipBg);
        expect(theme.tooltipTheme.textStyle?.color, tipFg);
      });

      test('$name has no bottom sheet theme (SpoolIQ sets none)', () {
        expect(theme.bottomSheetTheme, const BottomSheetThemeData());
      });
    }
  });
}
