import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:material_ui/material_ui.dart';

/// Every v4 colour slot in [FormaTestTheme.v4Colors], keyed by its dotted path.
Map<String, Color> _v4ColourSlots(FormaColors c) => <String, Color>{
  'bg.canvas': c.bg.canvas,
  'bg.subtle': c.bg.subtle,
  'surface.base': c.surface.base,
  'surface.raised': c.surface.raised,
  'surface.sunken': c.surface.sunken,
  'text.primary': c.text.primary,
  'text.secondary': c.text.secondary,
  'text.tertiary': c.text.tertiary,
  'text.disabled': c.text.disabled,
  'text.brand': c.text.brand,
  'text.onBrand': c.text.onBrand,
  'border.subtle': c.border.subtle,
  'border.base': c.border.base,
  'border.strong': c.border.strong,
  'border.focus': c.border.focus,
  'icon.base': c.icon.base,
  'icon.muted': c.icon.muted,
  'icon.onBrand': c.icon.onBrand,
  'brand.base': c.brand.base,
  'brand.hover': c.brand.hover,
  'brand.pressed': c.brand.pressed,
  'brand.soft': c.brand.soft,
  'brand.softBorder': c.brand.softBorder,
  'brand.subtle': c.brand.subtle,
  'secondary.base': c.secondary.base,
  'secondary.soft': c.secondary.soft,
  'accent.base': c.accent.base,
  'accent.soft': c.accent.soft,
  'feedback.success.solid': c.feedback.success.solid,
  'feedback.success.soft': c.feedback.success.soft,
  'feedback.success.onSoft': c.feedback.success.onSoft,
  'feedback.warning.solid': c.feedback.warning.solid,
  'feedback.warning.soft': c.feedback.warning.soft,
  'feedback.warning.onSoft': c.feedback.warning.onSoft,
  'feedback.danger.solid': c.feedback.danger.solid,
  'feedback.danger.soft': c.feedback.danger.soft,
  'feedback.danger.onSoft': c.feedback.danger.onSoft,
  'feedback.info.solid': c.feedback.info.solid,
  'feedback.info.soft': c.feedback.info.soft,
  'feedback.info.onSoft': c.feedback.info.onSoft,
};

void main() {
  group('FormaTestTheme.data', () {
    testWidgets('registers the v4 FormaThemeData', (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        wrapWithTestTheme(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final forma = Theme.of(captured).extension<FormaThemeData>()!;
      expect(forma.colors, same(FormaTestTheme.v4Colors));
      expect(forma.typography, same(FormaTestTheme.v4Typography));
      // Mobile (comfortable) shape by default.
      expect(forma.density.mode, FormaDensityMode.comfortable);
      expect(forma.shape.button, FormaRadius.button);
    });

    testWidgets('desktop wrap carries the compact shape/density', (
      tester,
    ) async {
      late BuildContext captured;
      await tester.pumpWidget(
        wrapWithTestTheme(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
          desktop: true,
        ),
      );

      final forma = Theme.of(captured).extension<FormaThemeData>()!;
      expect(forma.density.mode, FormaDensityMode.compact);
      expect(forma.shape.button, 8);
    });

    test('data(desktop:) selects the mobile or desktop shape/density', () {
      expect(
        FormaTestTheme.data().extension<FormaThemeData>()!.density.mode,
        FormaDensityMode.comfortable,
      );
      expect(
        FormaTestTheme.data(desktop: true)
            .extension<FormaThemeData>()!
            .density
            .mode,
        FormaDensityMode.compact,
      );
    });
  });

  group('FormaTestTheme.v4Colors', () {
    test('every v4 colour slot is pairwise distinct', () {
      final slots = _v4ColourSlots(FormaTestTheme.v4Colors);
      // 40 slots: bg 2, surface 3, text 6, border 4, icon 3, brand 6,
      // secondary 2, accent 2, feedback 12.
      expect(slots, hasLength(40));

      final byColour = <Color, List<String>>{};
      for (final entry in slots.entries) {
        byColour.putIfAbsent(entry.value, () => <String>[]).add(entry.key);
      }
      final collisions = byColour.entries
          .where((e) => e.value.length > 1)
          .map((e) => '${e.key}: ${e.value.join(", ")}')
          .toList();

      expect(
        collisions,
        isEmpty,
        reason:
            'These v4 colour slots share a value, so a test cannot tell a '
            'wrong-slot read from the right one:\n${collisions.join("\n")}',
      );
    });
  });

  group('FormaTestTheme density', () {
    test('v4 inputHeight is distinct from buttonHeight', () {
      final density = FormaTestTheme.data()
          .extension<FormaThemeData>()!
          .density;
      expect(density.inputHeight, isNot(density.buttonHeight));
    });
  });

  // A plain `test` (not `testWidgets`): `FontLoader.load` schedules a
  // system-font relayout frame callback, which the `testWidgets` teardown would
  // flag as "an animation is still running". In real golden use the callback is
  // flushed by the frames pumped after loading.
  test('loadAppFonts completes without throwing', () async {
    await expectLater(loadAppFonts(), completes);
  });
}
