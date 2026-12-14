import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins that single-line fields size to `context.forma.density.inputHeight`,
/// not `buttonHeight`. The fake theme nudges `inputHeight` 2px off
/// `buttonHeight` (they are equal in the real presets), which makes this
/// assertion able to catch a field that read the wrong density slot.
void main() {
  final density = FormaTestTheme.data().extension<FormaThemeData>()!.density;

  double fieldMinHeight(WidgetTester tester) => tester
      .widget<TextField>(find.byType(TextField))
      .decoration!
      .constraints!
      .minHeight;

  group('fields read density.inputHeight', () {
    test('the fake theme makes inputHeight distinct from buttonHeight', () {
      expect(density.inputHeight, isNot(density.buttonHeight));
    });

    testWidgets('FormaTextField sizes to inputHeight', (tester) async {
      await tester.pumpWidget(wrapForTest(const FormaTextField(hint: 'Nome')));
      expect(fieldMinHeight(tester), density.inputHeight);
    });

    testWidgets('FormaNumberField sizes to inputHeight', (tester) async {
      await tester.pumpWidget(wrapForTest(FormaNumberField(onChanged: (_) {})));
      expect(fieldMinHeight(tester), density.inputHeight);
    });
  });
}
