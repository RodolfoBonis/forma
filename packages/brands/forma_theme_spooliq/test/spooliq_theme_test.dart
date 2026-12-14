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
}
