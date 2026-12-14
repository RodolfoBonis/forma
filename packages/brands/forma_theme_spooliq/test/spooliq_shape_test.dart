import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_spooliq/theme/spooliq_shape.g.dart';
import 'package:material_ui/material_ui.dart';

/// Parity: the generated SpooliqShape must reproduce the exact shape/density
/// values SpoolIQ shipped before v4 phase 2c-1 (the Forma desktop preset),
/// both as the v4 contracts and as the legacy FormaShapeExtension.
void main() {
  group('SpooliqShape v4 values', () {
    test('radii', () {
      expect(SpooliqShape.shape.button, 8);
      expect(SpooliqShape.shape.input, 8);
      expect(SpooliqShape.shape.card, 12);
      expect(SpooliqShape.shape.chip, 999);
      expect(SpooliqShape.shape.dialog, 14);
    });

    test('density', () {
      expect(SpooliqShape.density.mode, FormaDensityMode.compact);
      expect(SpooliqShape.density.buttonHeight, 38);
      expect(SpooliqShape.density.buttonHeightSm, 32);
      expect(SpooliqShape.density.inputHeight, 38);
      expect(SpooliqShape.density.minTouchTarget, 32);
      expect(SpooliqShape.density.fullWidthButtons, isFalse);
      expect(SpooliqShape.density.visualDensity, VisualDensity.compact);
    });
  });

  test('toLegacy equals the pre-v4 FormaShapeExtension (desktop), field by '
      'field', () {
    final legacy = SpooliqShape.shape.toLegacy(SpooliqShape.density);
    const desktop = FormaShapeExtension.desktop;
    expect(legacy.buttonRadius, desktop.buttonRadius);
    expect(legacy.inputRadius, desktop.inputRadius);
    expect(legacy.cardRadius, desktop.cardRadius);
    expect(legacy.chipRadius, desktop.chipRadius);
    expect(legacy.dialogRadius, desktop.dialogRadius);
    expect(legacy.buttonHeight, desktop.buttonHeight);
    expect(legacy.buttonHeightSmall, desktop.buttonHeightSmall);
    expect(legacy.inputHeight, desktop.inputHeight);
    expect(legacy.minTouchTarget, desktop.minTouchTarget);
    expect(legacy.expandButtons, desktop.expandButtons);
    expect(legacy.visualDensity, desktop.visualDensity);
  });
}
