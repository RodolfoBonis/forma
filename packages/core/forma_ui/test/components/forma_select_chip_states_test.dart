import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the selected / unselected colour reads of [FormaSelectChip], which the
/// goldens (default knobs, no interaction) do not exercise. The selected chip
/// is the one and only consumer of `context.forma.colors.brand.subtle`, so a
/// wrong slot here would otherwise go
/// unnoticed — the fake theme gives `brand.subtle` a value distinct from
/// `brand.soft`.
void main() {
  const colors = FormaTestTheme.v4Colors;

  BoxDecoration chipDecoration(WidgetTester tester) {
    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(InkWell),
        matching: find.byType(Container),
      ),
    );
    return container.decoration! as BoxDecoration;
  }

  group('FormaSelectChip colours', () {
    testWidgets(
      'selected reads brand.subtle fill / brand.base border / text.interactive icon',
      (tester) async {
        await tester.pumpWidget(
          wrapForTest(
            FormaSelectChip(
              label: 'Foto',
              selected: true,
              icon: Icons.photo_camera,
              onSelected: (_) {},
            ),
          ),
        );

        final decoration = chipDecoration(tester);
        expect(decoration.color, colors.brand.subtle);
        expect(decoration.border!.top.color, colors.brand.base);
        expect(
          tester.widget<Text>(find.text('Foto')).style!.color,
          colors.text.primary,
        );
        expect(
          tester.widget<Icon>(find.byIcon(Icons.photo_camera)).color,
          colors.text.interactive,
        );
      },
    );

    testWidgets(
      'unselected reads transparent / border.subtle / text.secondary',
      (tester) async {
        await tester.pumpWidget(
          wrapForTest(
            FormaSelectChip(
              label: 'Foto',
              selected: false,
              icon: Icons.photo_camera,
              onSelected: (_) {},
            ),
          ),
        );

        final decoration = chipDecoration(tester);
        expect(decoration.color, Colors.transparent);
        expect(decoration.border!.top.color, colors.border.subtle);
        expect(
          tester.widget<Text>(find.text('Foto')).style!.color,
          colors.text.secondary,
        );
        expect(
          tester.widget<Icon>(find.byIcon(Icons.photo_camera)).color,
          colors.text.secondary,
        );
      },
    );
  });
}
