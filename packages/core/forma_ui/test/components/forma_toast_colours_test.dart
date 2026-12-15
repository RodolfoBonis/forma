import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the per-kind accent colour and the raised surface of [FormaToast].
/// Toasts are overlay-only and auto-dismiss, so the goldens never show them.
void main() {
  const colors = FormaTestTheme.v4Colors;

  Future<void> showToast(WidgetTester tester, FormaToastVariant variant) async {
    await tester.pumpWidget(
      wrapForTest(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => FormaToast.show(
              context,
              message: 'Msg',
              variant: variant,
              duration: const Duration(seconds: 5),
            ),
            child: const Text('show'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Future<void> dismiss(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  final cases = <(FormaToastVariant, IconData, Color)>[
    (FormaToastVariant.info, Icons.info_outline, colors.feedback.info.onSoft),
    (
      FormaToastVariant.success,
      Icons.check_circle_outline,
      colors.feedback.success.solid,
    ),
    (
      FormaToastVariant.warning,
      Icons.warning_amber_rounded,
      colors.feedback.warning.solid,
    ),
    (
      FormaToastVariant.error,
      Icons.error_outline,
      colors.feedback.danger.solid,
    ),
  ];

  for (final (variant, icon, accent) in cases) {
    testWidgets('${variant.name} accents the icon with $accent', (
      tester,
    ) async {
      await showToast(tester, variant);

      expect(tester.widget<Icon>(find.byIcon(icon)).color, accent);
      // The card sits on the raised surface.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color == colors.surface.raised,
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('Msg')).style!.color,
        colors.text.primary,
      );

      await dismiss(tester);
    });
  }
}
