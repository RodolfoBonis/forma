import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';
import 'package:forma_theme_gestalar/theme/gestalar_legacy_colors.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_semantic_colors.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final modes = <(String, ThemeData, FormaThemeExtension, FormaColors)>[
    (
      'light',
      GestalarTheme.light,
      GestalarLegacyColors.light,
      GestalarSemanticColors.light,
    ),
    (
      'dark',
      GestalarTheme.dark,
      GestalarLegacyColors.dark,
      GestalarSemanticColors.dark,
    ),
  ];

  for (final (name, theme, legacy, v4) in modes) {
    test('$name legacy slots equal their mapped v4 tokens', () {
      expectLegacyMatchesV4(legacy, v4);
    });

    testWidgets('$name theme exposes context.forma', (tester) async {
      late FormaColors read;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              read = context.forma.colors;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read, v4);
    });
  }
}
