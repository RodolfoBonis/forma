import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the on / off colour reads of [FormaSwitch]. The thumb's `text.onBrand`
/// and the off-track `border.strong` slots are not obvious by name, and the
/// goldens only capture one resting state per story.
void main() {
  const colors = FormaTestTheme.v4Colors;

  Color trackColor(WidgetTester tester) {
    final track = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    return (track.decoration! as BoxDecoration).color!;
  }

  Color thumbColor(WidgetTester tester) {
    final thumb = tester.widget<Container>(
      find.descendant(
        of: find.byType(AnimatedAlign),
        matching: find.byType(Container),
      ),
    );
    return (thumb.decoration! as BoxDecoration).color!;
  }

  group('FormaSwitch colours', () {
    testWidgets('on reads brand.base track and text.onBrand thumb', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(FormaSwitch(value: true, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      expect(trackColor(tester), colors.brand.base);
      expect(thumbColor(tester), colors.text.onBrand);
    });

    testWidgets('off reads border.strong track and text.secondary thumb', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(FormaSwitch(value: false, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      expect(trackColor(tester), colors.border.strong);
      expect(thumbColor(tester), colors.text.secondary);
    });
  });
}
