import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A roomy, touch-first shape/density pair.
const _comfyShape = FormaShape(
  button: 16,
  input: 12,
  card: 16,
  chip: 999,
  dialog: 24,
);
const _comfyDensity = FormaDensity(
  mode: FormaDensityMode.comfortable,
  buttonHeight: 56,
  buttonHeightSm: 44,
  inputHeight: 56,
  minTouchTarget: 48,
  fullWidthButtons: true,
);

/// A tight, pointer-first shape/density pair.
const _denseShape = FormaShape(
  button: 8,
  input: 8,
  card: 12,
  chip: 999,
  dialog: 14,
);
const _denseDensity = FormaDensity(
  mode: FormaDensityMode.compact,
  buttonHeight: 38,
  buttonHeightSm: 32,
  inputHeight: 38,
  minTouchTarget: 32,
  fullWidthButtons: false,
);

void main() {
  group('FormaShape', () {
    test('lerp interpolates each radius', () {
      final mid = FormaShape.lerp(_comfyShape, _denseShape, 0.5);
      expect(mid.button, (_comfyShape.button + _denseShape.button) / 2);
      expect(mid.dialog, (_comfyShape.dialog + _denseShape.dialog) / 2);
    });

    test('copyWith overrides only the given radius', () {
      final b = _comfyShape.copyWith(button: 2);
      expect(b.button, 2);
      expect(b.input, _comfyShape.input);
    });

    test('== and hashCode are value-based', () {
      const a = _comfyShape;
      const b = FormaShape(
        button: 16,
        input: 12,
        card: 16,
        chip: 999,
        dialog: 24,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(_denseShape));
    });
  });

  group('FormaDensity', () {
    test('mode maps to the Material visual density', () {
      expect(_comfyDensity.visualDensity, VisualDensity.standard);
      expect(_denseDensity.visualDensity, VisualDensity.compact);
      expect(
        _comfyDensity.copyWith(mode: FormaDensityMode.compact).visualDensity,
        VisualDensity.compact,
      );
    });

    test('mode and fullWidthButtons are independent slots', () {
      // The crossed pair compact + fullWidthButtons:true is the one no brand
      // uses; neither slot derives from the other, so the pair is expressible.
      const d = FormaDensity(
        mode: FormaDensityMode.compact,
        buttonHeight: 40,
        buttonHeightSm: 32,
        inputHeight: 40,
        minTouchTarget: 40,
        fullWidthButtons: true,
      );
      expect(d.mode, FormaDensityMode.compact);
      expect(d.fullWidthButtons, isTrue);
      expect(d.visualDensity, VisualDensity.compact);
    });

    test('lerp interpolates sizes and steps mode/flag at the midpoint', () {
      final below = FormaDensity.lerp(_comfyDensity, _denseDensity, 0.25);
      final above = FormaDensity.lerp(_comfyDensity, _denseDensity, 0.75);
      expect(below.buttonHeight, 56 + (38 - 56) * 0.25);
      expect(above.buttonHeight, 56 + (38 - 56) * 0.75);
      expect(below.mode, _comfyDensity.mode);
      expect(above.mode, _denseDensity.mode);
      expect(below.fullWidthButtons, _comfyDensity.fullWidthButtons);
      expect(above.fullWidthButtons, _denseDensity.fullWidthButtons);
    });

    test('copyWith overrides only the given slot', () {
      final b = _comfyDensity.copyWith(buttonHeight: 10);
      expect(b.buttonHeight, 10);
      expect(b.inputHeight, _comfyDensity.inputHeight);
      expect(b.mode, _comfyDensity.mode);
    });

    test('== and hashCode are value-based', () {
      const a = _comfyDensity;
      const b = FormaDensity(
        mode: FormaDensityMode.comfortable,
        buttonHeight: 56,
        buttonHeightSm: 44,
        inputHeight: 56,
        minTouchTarget: 48,
        fullWidthButtons: true,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(_denseDensity));
    });
  });
}
