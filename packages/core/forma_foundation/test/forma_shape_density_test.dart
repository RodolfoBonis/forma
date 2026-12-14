import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FormaShape', () {
    test('fromLegacy copies the radii from the legacy extension', () {
      final shape = FormaShape.fromLegacy(FormaShapeExtension.mobile);
      expect(shape.button, FormaShapeExtension.mobile.buttonRadius);
      expect(shape.input, FormaShapeExtension.mobile.inputRadius);
      expect(shape.card, FormaShapeExtension.mobile.cardRadius);
      expect(shape.chip, FormaShapeExtension.mobile.chipRadius);
      expect(shape.dialog, FormaShapeExtension.mobile.dialogRadius);
    });

    test('toLegacy round-trips every legacy field', () {
      const legacy = FormaShapeExtension.desktop;
      final shape = FormaShape.fromLegacy(legacy);
      final density = FormaDensity.fromLegacy(legacy);
      final back = shape.toLegacy(density);
      expect(back.buttonRadius, legacy.buttonRadius);
      expect(back.inputRadius, legacy.inputRadius);
      expect(back.cardRadius, legacy.cardRadius);
      expect(back.chipRadius, legacy.chipRadius);
      expect(back.dialogRadius, legacy.dialogRadius);
      expect(back.buttonHeight, legacy.buttonHeight);
      expect(back.buttonHeightSmall, legacy.buttonHeightSmall);
      expect(back.inputHeight, legacy.inputHeight);
      expect(back.minTouchTarget, legacy.minTouchTarget);
      expect(back.expandButtons, legacy.expandButtons);
      expect(back.visualDensity, legacy.visualDensity);
    });

    test('lerp interpolates each radius', () {
      final a = FormaShape.fromLegacy(FormaShapeExtension.mobile);
      final b = FormaShape.fromLegacy(FormaShapeExtension.desktop);
      final mid = FormaShape.lerp(a, b, 0.5);
      expect(mid.button, (a.button + b.button) / 2);
      expect(mid.dialog, (a.dialog + b.dialog) / 2);
    });

    test('copyWith overrides only the given radius', () {
      final a = FormaShape.fromLegacy(FormaShapeExtension.mobile);
      final b = a.copyWith(button: 2);
      expect(b.button, 2);
      expect(b.input, a.input);
    });

    test('== and hashCode are value-based', () {
      final a = FormaShape.fromLegacy(FormaShapeExtension.mobile);
      final b = FormaShape.fromLegacy(FormaShapeExtension.mobile);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(FormaShape.fromLegacy(FormaShapeExtension.desktop)));
    });
  });

  group('FormaDensity', () {
    test('fromLegacy copies sizes, the flag and maps the mode', () {
      final d = FormaDensity.fromLegacy(FormaShapeExtension.mobile);
      expect(d.buttonHeight, FormaShapeExtension.mobile.buttonHeight);
      expect(d.buttonHeightSm, FormaShapeExtension.mobile.buttonHeightSmall);
      expect(d.inputHeight, FormaShapeExtension.mobile.inputHeight);
      expect(d.minTouchTarget, FormaShapeExtension.mobile.minTouchTarget);
      expect(d.fullWidthButtons, FormaShapeExtension.mobile.expandButtons);
      expect(d.mode, FormaDensityMode.comfortable);
    });

    test('mode <-> visualDensity maps both ways', () {
      // standard -> comfortable -> standard
      expect(
        FormaDensity.fromLegacy(FormaShapeExtension.mobile).mode,
        FormaDensityMode.comfortable,
      );
      // compact -> compact -> compact
      expect(
        FormaDensity.fromLegacy(FormaShapeExtension.desktop).mode,
        FormaDensityMode.compact,
      );
      const comfortable = FormaDensity(
        mode: FormaDensityMode.comfortable,
        buttonHeight: 1,
        buttonHeightSm: 1,
        inputHeight: 1,
        minTouchTarget: 1,
        fullWidthButtons: true,
      );
      expect(comfortable.visualDensity, VisualDensity.standard);
      expect(
        comfortable.copyWith(mode: FormaDensityMode.compact).visualDensity,
        VisualDensity.compact,
      );
    });

    test('fullWidthButtons and mode survive the legacy round-trip without one '
        'deriving from the other', () {
      // The crossed pair compact + fullWidthButtons:true is the one no brand
      // uses (compact normally implies non-full-width buttons). If toLegacy
      // derived expandButtons from the mode — or fromLegacy derived the mode
      // from expandButtons — this pair would collapse on the way through the
      // legacy extension.
      const shape = FormaShape(
        button: 1,
        input: 1,
        card: 1,
        chip: 1,
        dialog: 1,
      );
      const density = FormaDensity(
        mode: FormaDensityMode.compact,
        buttonHeight: 40,
        buttonHeightSm: 32,
        inputHeight: 40,
        minTouchTarget: 40,
        fullWidthButtons: true,
      );
      final legacy = shape.toLegacy(density);
      expect(legacy.visualDensity, VisualDensity.compact);
      expect(legacy.expandButtons, isTrue);
      final back = FormaDensity.fromLegacy(legacy);
      expect(back.mode, FormaDensityMode.compact);
      expect(back.fullWidthButtons, isTrue);
    });

    test('lerp interpolates sizes and steps mode/flag at the midpoint', () {
      final a = FormaDensity.fromLegacy(FormaShapeExtension.mobile);
      final b = FormaDensity.fromLegacy(FormaShapeExtension.desktop);
      final below = FormaDensity.lerp(a, b, 0.25);
      final above = FormaDensity.lerp(a, b, 0.75);
      // buttonHeight = lerp(56, 38, t).
      expect(below.buttonHeight, 56 + (38 - 56) * 0.25);
      expect(above.buttonHeight, 56 + (38 - 56) * 0.75);
      expect(below.mode, a.mode);
      expect(above.mode, b.mode);
      expect(below.fullWidthButtons, a.fullWidthButtons);
      expect(above.fullWidthButtons, b.fullWidthButtons);
    });

    test('copyWith overrides only the given slot', () {
      final a = FormaDensity.fromLegacy(FormaShapeExtension.mobile);
      final b = a.copyWith(buttonHeight: 10);
      expect(b.buttonHeight, 10);
      expect(b.inputHeight, a.inputHeight);
      expect(b.mode, a.mode);
    });

    test('== and hashCode are value-based', () {
      final a = FormaDensity.fromLegacy(FormaShapeExtension.mobile);
      final b = FormaDensity.fromLegacy(FormaShapeExtension.mobile);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(FormaDensity.fromLegacy(FormaShapeExtension.desktop)));
    });
  });
}
