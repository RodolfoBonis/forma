// Phase 3c accessibility fix: every brand that enables the snackbar now paints
// a legible content/action/disabled-action/close colour from the v4 tokens,
// instead of inheriting Material's seeded onInverseSurface/inversePrimary
// (which, on the raised surface the engine uses, dropped to ~1.0–2.6:1).
//
// This renders a REAL SnackBar (with its close icon) under every brand theme,
// reads the colours it actually paints and the background off the painted
// Material, and asserts they clear WCAG AA (4.5:1 for text, 3:1 for the icon).
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/gallery_themes.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The colour a widget actually paints, read from the `RichText` it builds
/// (both `Text` and `Icon` build one).
Color _paintedColor(WidgetTester tester, Finder finder) {
  final rich = tester.widget<RichText>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  return (rich.text as TextSpan).style!.color!;
}

void main() {
  const minTextContrast = 4.5;
  const minIconContrast = 3.0;

  for (final gt in galleryThemes) {
    testWidgets('${gt.name}: real SnackBar content/action/close clear AA', (
      tester,
    ) async {
      final theme = gt.data;
      final forma = theme.extension<FormaThemeData>()!;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: SnackBar(
                // A completed animation lets the SnackBar render on a settled
                // frame without a ScaffoldMessenger entry transition.
                animation: kAlwaysCompleteAnimation,
                showCloseIcon: true,
                content: const Text('Mensagem'),
                action: SnackBarAction(label: 'DESFAZER', onPressed: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);

      // Read the background off the painted Material, not the theme.
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      );
      final background = material.color!;

      final content = _paintedColor(tester, find.text('Mensagem'));
      final action = _paintedColor(tester, find.text('DESFAZER'));
      final close = _paintedColor(tester, find.byIcon(Icons.close));

      // Content is the primary text colour; content + action clear AA (4.5:1),
      // the close icon clears the 3:1 bar for non-text UI.
      expect(content, forma.colors.text.primary);
      expect(
        _contrast(content, background),
        greaterThanOrEqualTo(minTextContrast),
        reason: '${gt.name} snackbar content contrast too low',
      );
      expect(
        _contrast(action, background),
        greaterThanOrEqualTo(minTextContrast),
        reason: '${gt.name} snackbar action contrast too low',
      );
      expect(
        _contrast(close, background),
        greaterThanOrEqualTo(minIconContrast),
        reason: '${gt.name} snackbar close-icon contrast too low',
      );
    });
  }
}
