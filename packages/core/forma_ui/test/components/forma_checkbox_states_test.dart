import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the checked / unchecked / disabled colour reads of [FormaCheckbox].
/// Goldens capture only the default (unchecked, enabled) state, so the checked
/// fill, the disabled tint and the resting border slot are only guarded here.
void main() {
  final colors = FormaTestTheme.v4Colors;

  BoxDecoration boxDecoration(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    return box.decoration! as BoxDecoration;
  }

  group('FormaCheckbox colours', () {
    testWidgets('checked + enabled fills and borders with brand.base', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaCheckbox(value: true, label: 'Aceito', onChanged: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      final decoration = boxDecoration(tester);
      expect(decoration.color, colors.brand.base);
      expect(decoration.border!.top.color, colors.brand.base);
      expect(
        tester.widget<Text>(find.text('Aceito')).style!.color,
        colors.text.primary,
      );
    });

    testWidgets('unchecked rests on surface.base with a border.strong edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaCheckbox(value: false, label: 'Aceito', onChanged: (_) {}),
        ),
      );
      await tester.pumpAndSettle();

      final decoration = boxDecoration(tester);
      expect(decoration.color, colors.surface.base);
      expect(decoration.border!.top.color, colors.border.strong);
    });

    testWidgets('disabled + checked tints with text.tertiary', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          const FormaCheckbox(value: true, label: 'Aceito', onChanged: null),
        ),
      );
      await tester.pumpAndSettle();

      final decoration = boxDecoration(tester);
      expect(decoration.color, colors.text.tertiary);
      expect(decoration.border!.top.color, colors.text.tertiary);
      expect(
        tester.widget<Text>(find.text('Aceito')).style!.color,
        colors.text.tertiary,
      );
    });
  });
}
