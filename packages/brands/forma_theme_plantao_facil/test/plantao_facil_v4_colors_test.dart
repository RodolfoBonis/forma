import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_plantao_facil/theme/pf_legacy_colors.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_semantic_colors.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('light legacy slots equal their mapped v4 tokens', () {
    expectLegacyMatchesV4(PfLegacyColors.light, PfSemanticColors.light);
  });

  testWidgets('light theme exposes context.forma', (tester) async {
    late FormaColors read;
    await tester.pumpWidget(
      MaterialApp(
        theme: PlantaoFacilTheme.light,
        home: Builder(
          builder: (context) {
            read = context.forma.colors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(read, PfSemanticColors.light);
  });
}
