import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the error / resting border reads of [FormaSelect]'s trigger and its
/// error label. The error path (danger border + danger label) is never shown
/// by the goldens, which capture the default, resting field only.
void main() {
  const colors = FormaTestTheme.v4Colors;

  const options = <FormaSelectOption<int>>[
    FormaSelectOption<int>(value: 1, label: 'Um'),
  ];

  Color triggerBorder(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    return (box.decoration! as BoxDecoration).border!.top.color;
  }

  group('FormaSelect colours', () {
    testWidgets('error state borders and labels with feedback.danger.solid', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaSelect<int>(
            options: options,
            onChanged: (_) {},
            errorText: 'Obrigatório',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(triggerBorder(tester), colors.feedback.danger.solid);
      expect(
        tester.widget<Text>(find.text('Obrigatório')).style!.color,
        colors.feedback.danger.solid,
      );
    });

    testWidgets('resting state borders with border.subtle', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaSelect<int>(options: options, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      expect(triggerBorder(tester), colors.border.subtle);
    });
  });
}
