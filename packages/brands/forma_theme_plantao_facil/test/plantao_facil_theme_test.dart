import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_plantao_facil/theme/pf_effects.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
}
