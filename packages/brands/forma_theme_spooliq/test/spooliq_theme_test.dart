import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_spooliq/forma_theme_spooliq.dart';
import 'package:forma_theme_spooliq/theme/spooliq_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SpooliqTheme', () {
    for (final (name, theme, brightness) in [
      ('light', SpooliqTheme.light, Brightness.light),
      ('dark', SpooliqTheme.dark, Brightness.dark),
    ]) {
      test('$name registers Forma extensions with desktop shape', () {
        expect(theme.brightness, brightness);
        expect(theme.extension<FormaThemeExtension>(), isNotNull);
        expect(theme.extension<FormaTypographyExtension>(), isNotNull);
        // The legacy FormaShapeExtension is generated from SpooliqShape via
        // toLegacy; it must match the desktop preset field-for-field.
        final shape = theme.extension<FormaShapeExtension>()!;
        const desktop = FormaShapeExtension.desktop;
        expect(shape.buttonRadius, desktop.buttonRadius);
        expect(shape.inputRadius, desktop.inputRadius);
        expect(shape.cardRadius, desktop.cardRadius);
        expect(shape.chipRadius, desktop.chipRadius);
        expect(shape.dialogRadius, desktop.dialogRadius);
        expect(shape.buttonHeight, desktop.buttonHeight);
        expect(shape.buttonHeightSmall, desktop.buttonHeightSmall);
        expect(shape.inputHeight, desktop.inputHeight);
        expect(shape.minTouchTarget, desktop.minTouchTarget);
        expect(shape.expandButtons, desktop.expandButtons);
        expect(shape.visualDensity, desktop.visualDensity);
      });

      test('$name uses the coral brand as primary', () {
        expect(
          theme.extension<FormaThemeExtension>()!.primaryColor,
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
      final c = theme.extension<FormaThemeExtension>()!;
      final forma = theme.extension<FormaThemeData>()!;

      test('$name uses NoSplash', () {
        expect(theme.splashFactory, NoSplash.splashFactory);
      });

      test('$name maps the scheme (accent as secondary)', () {
        final s = theme.colorScheme;
        expect(s.primary, c.primaryColor);
        expect(s.secondary, c.accentColor);
        expect(s.surface, c.cardBackground);
        expect(s.surfaceContainer, c.resolvedSurfaceElevated);
      });

      test('$name paints the surface overlays', () {
        expect(theme.canvasColor, c.appBackground);
        expect(theme.dividerColor, c.border);
        expect(theme.hoverColor, c.textPrimary.withValues(alpha: 0.04));
        expect(theme.dividerTheme.color, c.border);
        expect(theme.textSelectionTheme.cursorColor, c.primaryColor);
        expect(
          theme.textSelectionTheme.selectionColor,
          c.primaryColor.withValues(alpha: 0.25),
        );
      });

      test('$name focus colour comes from the v4 focus border', () {
        expect(
          theme.focusColor,
          forma.colors.border.focus.withValues(alpha: 0.12),
        );
        // SpoolIQ's focus border is its primary.
        expect(theme.focusColor, c.primaryColor.withValues(alpha: 0.12));
      });

      test('$name dialog — elevation 12, card background', () {
        expect(theme.dialogTheme.elevation, 12);
        expect(theme.dialogTheme.backgroundColor, c.cardBackground);
      });

      test('$name checkbox radius is 4', () {
        final shape = theme.checkboxTheme.shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(4));
      });

      test('$name scrollbar thumb from muted text', () {
        expect(
          theme.scrollbarTheme.thumbColor!.resolve(<WidgetState>{}),
          c.textMuted.withValues(alpha: 0.35),
        );
      });

      test('$name popup-menu and menu surfaces', () {
        expect(theme.popupMenuTheme.color, c.resolvedSurfaceElevated);
        expect(theme.popupMenuTheme.elevation, 8);
        expect(
          theme.menuTheme.style!.backgroundColor!.resolve(<WidgetState>{}),
          c.resolvedSurfaceElevated,
        );
      });

      test('$name snackbar and progress indicator', () {
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
        expect(theme.snackBarTheme.backgroundColor, c.resolvedSurfaceElevated);
        expect(theme.progressIndicatorTheme.color, c.primaryColor);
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
