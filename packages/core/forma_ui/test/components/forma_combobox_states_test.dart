import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

Future<List<FormaSelectOption<String>>> _search(String query) async => const [
  FormaSelectOption<String>(value: 'ana', label: 'Ana'),
];

/// Pins the resting and hover border reads of [FormaCombobox]'s trigger. The
/// trigger rests on `border.subtle` (the faint hairline) and strengthens to
/// `border.base` (the default edge) on pointer hover — a state the goldens
/// never capture, since they render no pointer.
void main() {
  const colors = FormaTestTheme.v4Colors;

  Color triggerBorder(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    return (box.decoration! as BoxDecoration).border!.top.color;
  }

  Future<void> hover(WidgetTester tester, Finder target) async {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(target));
    await tester.pumpAndSettle();
  }

  group('FormaCombobox trigger border', () {
    testWidgets('resting trigger borders with border.subtle', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaCombobox<String>(search: _search, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      expect(triggerBorder(tester), colors.border.subtle);
    });

    testWidgets('hovered trigger borders with border.base', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaCombobox<String>(search: _search, onChanged: (_) {})),
      );
      await hover(tester, find.byType(FormaCombobox<String>));

      expect(triggerBorder(tester), colors.border.base);
    });
  });
}
