import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the per-variant and disabled label colour reads of [FormaTextButton].
/// The disabled colour (`text.tertiary`) is a state the goldens do not render.
void main() {
  const colors = FormaTestTheme.v4Colors;

  Color? labelColor(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.color;

  group('FormaTextButton colours', () {
    testWidgets('primary reads text.interactive', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaTextButton.primary(label: 'Entrar', onPressed: () {})),
      );
      expect(labelColor(tester, 'Entrar'), colors.text.interactive);
    });

    testWidgets('danger reads feedback.danger.solid', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaTextButton.danger(label: 'Excluir', onPressed: () {})),
      );
      expect(labelColor(tester, 'Excluir'), colors.feedback.danger.solid);
    });

    testWidgets('neutral reads text.secondary', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaTextButton.neutral(label: 'Cancelar', onPressed: () {}),
        ),
      );
      expect(labelColor(tester, 'Cancelar'), colors.text.secondary);
    });

    testWidgets('disabled reads text.tertiary', (tester) async {
      await tester.pumpWidget(
        wrapForTest(const FormaTextButton.primary(label: 'Entrar')),
      );
      expect(labelColor(tester, 'Entrar'), colors.text.tertiary);
    });
  });
}
