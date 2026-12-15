import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_dominus/theme/dominus_shape.g.dart';
import 'package:material_ui/material_ui.dart';

/// Parity: the generated DominusShape must reproduce the exact shape/density
/// values Dominus shipped before v4 phase 2c-1 (the Forma mobile default), as
/// the v4 contracts.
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
}
