import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_plantao_facil/theme/pf_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('alertBanner.urgencySurface (per-mode component token)', () {
    test('light overrides to PfColors.urgencySurface (#FFF8E8)', () {
      final forma = PlantaoFacilTheme.light.extension<FormaThemeData>()!;
      expect(
        forma.components.alertBanner.urgencySurface,
        PfColors.urgencySurface,
      );
      expect(PfColors.urgencySurface, const Color(0xFFFFF8E8));
    });
  });

  group('PlantaoFacilTheme', () {
    testWidgets('exposes PfEffects (the shared core defaults) via '
        'context.forma', (tester) async {
      late FormaThemeData forma;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlantaoFacilTheme.light,
          home: Builder(
            builder: (context) {
              forma = context.forma;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(forma.elevation, PfEffects.elevation);
      expect(forma.motion, PfEffects.motion);
      // Plantao Facil authors no effects.json, so its holder is the shared
      // core defaults.
      expect(forma.elevation, FormaEffectsDefaults.elevation);
      expect(forma.motion, FormaEffectsDefaults.motion);
    });
  });

  group('PlantaoFacilTheme.light is seed-only (no Material customisation)', () {
    test('component sub-themes stay at the Material defaults', () {
      final ref = ThemeData(useMaterial3: true);
      final theme = PlantaoFacilTheme.light;
      expect(theme.splashFactory, ref.splashFactory);
      expect(theme.dialogTheme, const DialogThemeData());
      expect(theme.checkboxTheme, const CheckboxThemeData());
    });

    test('the colour scheme is the plain seeded scheme (not brand-mapped)', () {
      final seeded = ColorScheme.fromSeed(seedColor: PfColors.primary700);
      expect(PlantaoFacilTheme.light.colorScheme.primary, seeded.primary);
    });

    test('merges the TextTheme over Material typography', () {
      final body = PlantaoFacilTheme.light.textTheme.bodyMedium!;
      expect(body.decoration, TextDecoration.none);
      expect(body.decorationColor, isNotNull);
    });
  });
}
