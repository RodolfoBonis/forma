import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/theme/pf_shape.g.dart';
import 'package:material_ui/material_ui.dart';

/// Parity: the generated PfShape must reproduce the exact shape/density values
/// Plantão Fácil shipped before v4 phase 2c-1 (the Forma mobile default), as
/// the v4 contracts.
void main() {
  group('PfShape v4 values', () {
    test('radii', () {
      expect(PfShape.shape.button, 18);
      expect(PfShape.shape.input, 8);
      expect(PfShape.shape.card, 16);
      expect(PfShape.shape.chip, 24);
      expect(PfShape.shape.dialog, 20);
    });

    test('density', () {
      expect(PfShape.density.mode, FormaDensityMode.comfortable);
      expect(PfShape.density.buttonHeight, 56);
      expect(PfShape.density.buttonHeightSm, 44);
      expect(PfShape.density.inputHeight, 56);
      expect(PfShape.density.minTouchTarget, 48);
      expect(PfShape.density.fullWidthButtons, isTrue);
      expect(PfShape.density.visualDensity, VisualDensity.standard);
    });
  });
}
