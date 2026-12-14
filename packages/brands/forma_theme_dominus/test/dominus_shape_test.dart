import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_dominus/theme/dominus_shape.g.dart';
import 'package:material_ui/material_ui.dart';

/// Parity: the generated DominusShape must reproduce the exact shape/density
/// values Dominus shipped before v4 phase 2c-1 (the Forma mobile default),
/// both as the v4 contracts and as the legacy FormaShapeExtension.
void main() {
  group('DominusShape v4 values', () {
    test('radii', () {
      expect(DominusShape.shape.button, 18);
      expect(DominusShape.shape.input, 8);
      expect(DominusShape.shape.card, 16);
      expect(DominusShape.shape.chip, 24);
      expect(DominusShape.shape.dialog, 20);
    });

    test('density', () {
      expect(DominusShape.density.mode, FormaDensityMode.comfortable);
      expect(DominusShape.density.buttonHeight, 56);
      expect(DominusShape.density.buttonHeightSm, 44);
      expect(DominusShape.density.inputHeight, 56);
      expect(DominusShape.density.minTouchTarget, 48);
      expect(DominusShape.density.fullWidthButtons, isTrue);
      expect(DominusShape.density.visualDensity, VisualDensity.standard);
    });
  });

  test('toLegacy equals the pre-v4 FormaShapeExtension (mobile), field by '
      'field', () {
    final legacy = DominusShape.shape.toLegacy(DominusShape.density);
    expect(legacy.buttonRadius, 18);
    expect(legacy.inputRadius, 8);
    expect(legacy.cardRadius, 16);
    expect(legacy.chipRadius, 24);
    expect(legacy.dialogRadius, 20);
    expect(legacy.buttonHeight, 56);
    expect(legacy.buttonHeightSmall, 44);
    expect(legacy.inputHeight, 56);
    expect(legacy.minTouchTarget, 48);
    expect(legacy.expandButtons, isTrue);
    expect(legacy.visualDensity, VisualDensity.standard);
  });
}
