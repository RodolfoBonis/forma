import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the per-variant colour maps that the goldens cover only for a story's
/// default knob (so most variants never render in a golden). Table-driven over
/// the full variant set of each component.
void main() {
  const colors = FormaTestTheme.v4Colors;

  BoxDecoration decorationOf(WidgetTester tester, Type ancestor) {
    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(ancestor),
            matching: find.byType(Container),
          )
          .first,
    );
    return container.decoration! as BoxDecoration;
  }

  Color textColor(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style!.color!;

  group('FormaAlertBanner variant map', () {
    final cases = <(FormaAlertVariant, Color, Color)>[
      (
        FormaAlertVariant.success,
        colors.feedback.success.soft,
        colors.feedback.success.onSoft,
      ),
      (
        FormaAlertVariant.warning,
        colors.feedback.warning.soft,
        colors.feedback.warning.onSoft,
      ),
      (
        FormaAlertVariant.error,
        colors.feedback.danger.soft,
        colors.feedback.danger.onSoft,
      ),
      (
        FormaAlertVariant.info,
        colors.feedback.info.soft,
        colors.feedback.info.onSoft,
      ),
      // urgency reads its surface from the component-token tier; the fake
      // theme inherits the core default, which aliases feedback.danger.soft.
      (
        FormaAlertVariant.urgency,
        colors.feedback.danger.soft,
        colors.feedback.warning.onSoft,
      ),
    ];

    for (final (variant, background, text) in cases) {
      testWidgets('${variant.name} fills $background', (tester) async {
        await tester.pumpWidget(
          wrapForTest(FormaAlertBanner(message: 'Msg', variant: variant)),
        );
        expect(decorationOf(tester, FormaAlertBanner).color, background);
        expect(textColor(tester, 'Msg'), text);
      });
    }
  });

  group('FormaBadge variant map', () {
    final cases = <(FormaBadgeVariant, Color, Color)>[
      (
        FormaBadgeVariant.success,
        colors.feedback.success.soft,
        colors.feedback.success.onSoft,
      ),
      (
        FormaBadgeVariant.warning,
        colors.feedback.warning.soft,
        colors.feedback.warning.onSoft,
      ),
      (
        FormaBadgeVariant.error,
        colors.feedback.danger.soft,
        colors.feedback.danger.onSoft,
      ),
      (
        FormaBadgeVariant.info,
        colors.feedback.info.soft,
        colors.feedback.info.onSoft,
      ),
      (FormaBadgeVariant.neutral, colors.surface.base, colors.text.secondary),
      (FormaBadgeVariant.primary, colors.brand.soft, colors.text.interactive),
    ];

    for (final (variant, background, text) in cases) {
      testWidgets('${variant.name} fills $background', (tester) async {
        await tester.pumpWidget(
          wrapForTest(FormaBadge(label: 'L', variant: variant)),
        );
        expect(decorationOf(tester, FormaBadge).color, background);
        expect(textColor(tester, 'L'), text);
      });
    }
  });

  group('FormaTabs selected vs unselected', () {
    testWidgets('selected reads text.interactive, unselected text.secondary', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaTabs(
            tabs: const [
              FormaTab(label: 'A'),
              FormaTab(label: 'B'),
            ],
            index: 0,
            onChanged: (_) {},
          ),
        ),
      );
      expect(textColor(tester, 'A'), colors.text.interactive);
      expect(textColor(tester, 'B'), colors.text.secondary);
    });
  });
}
