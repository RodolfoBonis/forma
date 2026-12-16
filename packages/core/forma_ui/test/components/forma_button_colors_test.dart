import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the resolved per-variant [ButtonStyle] colour reads of [FormaButton],
/// including the disabled variant's `border.subtle` fill and `text.tertiary`
/// label and the ghost variant's `brand.softBorder` side — slots a wrong
/// mapping could swap without the goldens noticing a state they do not drive.
void main() {
  const colors = FormaTestTheme.v4Colors;

  ButtonStyle styleOf(WidgetTester tester) =>
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;

  Color bg(WidgetTester tester) =>
      styleOf(tester).backgroundColor!.resolve(<WidgetState>{})!;
  Color fg(WidgetTester tester) =>
      styleOf(tester).foregroundColor!.resolve(<WidgetState>{})!;
  Color? side(WidgetTester tester) =>
      styleOf(tester).side?.resolve(<WidgetState>{})?.color;

  group('FormaButton variant colours', () {
    testWidgets('primary fills brand.base', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaButton.primary(label: 'Ok', onPressed: () {})),
      );
      expect(bg(tester), colors.brand.base);
      // The label follows the component token, whose core default aliases the
      // semantic text.onBrand (phase 3e — no longer a hard-coded white).
      expect(fg(tester), colors.text.onBrand);
    });

    testWidgets(
      'secondary reads surface.base / text.secondary / border.subtle',
      (tester) async {
        await tester.pumpWidget(
          wrapForTest(FormaButton.secondary(label: 'Ok', onPressed: () {})),
        );
        expect(bg(tester), colors.surface.base);
        expect(fg(tester), colors.text.secondary);
        expect(side(tester), colors.border.subtle);
      },
    );

    testWidgets('danger fills feedback.danger.solid', (tester) async {
      await tester.pumpWidget(
        wrapForTest(FormaButton.danger(label: 'Ok', onPressed: () {})),
      );
      expect(bg(tester), colors.feedback.danger.solid);
      // Danger label follows the component token (core default text.onDanger).
      expect(fg(tester), colors.text.onDanger);
    });

    testWidgets(
      'ghost reads brand.soft / text.interactive / brand.softBorder',
      (tester) async {
        await tester.pumpWidget(
          wrapForTest(FormaButton.ghost(label: 'Ok', onPressed: () {})),
        );
        expect(bg(tester), colors.brand.soft);
        expect(fg(tester), colors.text.interactive);
        expect(side(tester), colors.brand.softBorder);
      },
    );

    testWidgets('disabled reads border.subtle fill and text.tertiary label', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          const FormaButton(label: 'Ok', variant: FormaButtonVariant.disabled),
        ),
      );
      expect(bg(tester), colors.border.subtle);
      expect(fg(tester), colors.text.tertiary);
    });
  });
}
