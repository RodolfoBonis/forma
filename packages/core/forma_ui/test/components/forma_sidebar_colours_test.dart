import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the selected-item and badge colour maps of [FormaSidebar], none of
/// which the default-state goldens exercise for every variant.
void main() {
  const colors = FormaTestTheme.v4Colors;

  Color iconColor(WidgetTester tester, IconData icon) =>
      tester.widget<Icon>(find.byIcon(icon)).color!;
  Color textColor(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style!.color!;

  Finder filledWith(Color color) => find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration! as BoxDecoration).color == color,
  );

  testWidgets(
    'selected item reads brand.soft pill + text.interactive content',
    (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          const SizedBox(
            width: 260,
            height: 400,
            child: FormaSidebar(
              sections: [
                FormaSidebarSection(
                  items: [
                    FormaSidebarItem(
                      icon: Icons.home,
                      label: 'Início',
                      selected: true,
                    ),
                    FormaSidebarItem(icon: Icons.settings, label: 'Config'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      // The selected tile fill is brand.soft.
      expect(filledWith(colors.brand.soft), findsOneWidget);
      expect(iconColor(tester, Icons.home), colors.text.interactive);
      expect(textColor(tester, 'Início'), colors.text.interactive);
      // Unselected item content is text.secondary.
      expect(iconColor(tester, Icons.settings), colors.text.secondary);
      expect(textColor(tester, 'Config'), colors.text.secondary);
    },
  );

  group('sidebar badge variants', () {
    final cases = <(FormaSidebarBadgeVariant, String, Color, Color)>[
      (
        FormaSidebarBadgeVariant.neutral,
        'N',
        colors.bg.canvas,
        colors.text.secondary,
      ),
      (
        FormaSidebarBadgeVariant.primary,
        'P',
        colors.brand.soft,
        colors.text.interactive,
      ),
      (
        FormaSidebarBadgeVariant.warning,
        'W',
        colors.feedback.warning.soft,
        colors.feedback.warning.onSoft,
      ),
      (
        FormaSidebarBadgeVariant.error,
        'E',
        colors.feedback.danger.soft,
        colors.feedback.danger.onSoft,
      ),
    ];

    for (final (variant, badge, bg, fg) in cases) {
      testWidgets('${variant.name} badge fills its surface', (tester) async {
        await tester.pumpWidget(
          wrapForTest(
            SizedBox(
              width: 260,
              height: 200,
              child: FormaSidebar(
                sections: [
                  FormaSidebarSection(
                    items: [
                      FormaSidebarItem(
                        icon: Icons.inbox,
                        label: 'Item',
                        badge: badge,
                        badgeVariant: variant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // The badge box is the closest Container ancestor of its label.
        final badgeBox = tester.widget<Container>(
          find
              .ancestor(of: find.text(badge), matching: find.byType(Container))
              .first,
        );
        expect((badgeBox.decoration! as BoxDecoration).color, bg);
        expect(textColor(tester, badge), fg);
      });
    }
  });
}
