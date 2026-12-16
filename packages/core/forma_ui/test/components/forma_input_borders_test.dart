import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the focused / error / resting border colours of the text-style inputs.
/// These borders are set on the `InputDecoration` (not driven by interaction),
/// but the goldens only render the resting field, so the focused (`brand.base`)
/// and error (`feedback.danger.solid`) borders are only guarded here.
void main() {
  const colors = FormaTestTheme.v4Colors;

  InputDecoration decorationOf(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).decoration!;

  Color border(InputBorder b) => (b as OutlineInputBorder).borderSide.color;

  group('FormaTextField borders', () {
    testWidgets('focused=brand.base, error=danger, enabled=border.subtle', (
      tester,
    ) async {
      await tester.pumpWidget(wrapForTest(const FormaTextField(hint: 'x')));
      final d = decorationOf(tester);
      expect(border(d.focusedBorder!), colors.brand.base);
      expect(border(d.errorBorder!), colors.feedback.danger.solid);
      expect(border(d.focusedErrorBorder!), colors.feedback.danger.solid);
      expect(border(d.enabledBorder!), colors.border.subtle);
    });
  });

  group('FormaNumberField borders', () {
    testWidgets('focused=brand.base, error=danger, enabled=border.subtle', (
      tester,
    ) async {
      await tester.pumpWidget(wrapForTest(FormaNumberField(onChanged: (_) {})));
      final d = decorationOf(tester);
      expect(border(d.focusedBorder!), colors.brand.base);
      expect(border(d.errorBorder!), colors.feedback.danger.solid);
      expect(border(d.enabledBorder!), colors.border.subtle);
    });
  });
}
