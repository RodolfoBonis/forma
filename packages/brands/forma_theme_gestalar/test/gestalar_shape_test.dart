import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_gestalar/theme/gestalar_shape.g.dart';
import 'package:material_ui/material_ui.dart';

/// Parity: the generated GestalarShape must reproduce the exact shape/density
/// values Gestalar hand-wrote before v4 phase 2c-1 (Gestalar radius scale,
/// 44pt touch target), as the v4 contracts.
void main() {
  group('GestalarShape v4 values', () {
    test('radii', () {
      expect(GestalarShape.shape.button, 16);
      expect(GestalarShape.shape.input, 12);
      expect(GestalarShape.shape.card, 16);
      expect(GestalarShape.shape.chip, 999);
      expect(GestalarShape.shape.dialog, 24);
    });

    test('density', () {
      expect(GestalarShape.density.mode, FormaDensityMode.comfortable);
      expect(GestalarShape.density.buttonHeight, 56);
      expect(GestalarShape.density.buttonHeightSm, 44);
      expect(GestalarShape.density.inputHeight, 56);
      expect(GestalarShape.density.minTouchTarget, 44);
      expect(GestalarShape.density.fullWidthButtons, isTrue);
      expect(GestalarShape.density.visualDensity, VisualDensity.standard);
    });
  });
}
