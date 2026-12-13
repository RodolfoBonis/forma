import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:forma_theme_dominus/forma_theme_dominus.dart';
import 'package:forma_theme_dominus/theme/dominus_legacy_colors.g.dart';
import 'package:forma_theme_dominus/theme/dominus_semantic_colors.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('dark legacy slots equal their mapped v4 tokens', () {
    expectLegacyMatchesV4(DominusLegacyColors.dark, DominusSemanticColors.dark);
  });

  testWidgets('dark theme exposes context.forma', (tester) async {
    late FormaColors read;
    await tester.pumpWidget(
      MaterialApp(
        theme: DominusTheme.dark,
        home: Builder(
          builder: (context) {
            read = context.forma.colors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(read, DominusSemanticColors.dark);
  });
}
