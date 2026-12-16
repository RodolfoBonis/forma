// Per-brand, per-mode evidence that FormaButton's primary and danger labels
// are painted from the component colour tokens (phase 3e), not a hard-coded
// white. The tokens' core defaults alias `text.onBrand` / `text.onDanger`, so
// SpoolIQ's dark-on-coral change reaches the button, while Gestalar dark pins
// white through a per-mode override and stays byte-identical.
//
// Lives in the gallery because only the catalog depends on both forma_ui (the
// button) and the brand packages (the themes).
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/gallery_themes.dart';
import 'package:material_ui/material_ui.dart';

/// The effective style of the `Text` rendering [label].
TextStyle _style(WidgetTester tester, String label) {
  final rich = tester
      .widgetList<RichText>(find.byType(RichText))
      .firstWhere((r) => r.text.toPlainText() == label);
  return rich.text.style!;
}

Widget _host(ThemeData theme, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  home: Scaffold(body: Center(child: child)),
);

FormaComponents _components(ThemeData t) =>
    t.extension<FormaThemeData>()!.components;

void main() {
  for (final theme in galleryThemes) {
    final td = theme.data;
    final tokens = _components(td).button;

    testWidgets('${theme.name}: primary label = button.primaryForeground', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(td, FormaButton.primary(label: 'Go', onPressed: () {})),
      );
      expect(_style(tester, 'Go').color, tokens.primaryForeground);
    });

    testWidgets('${theme.name}: danger label = button.dangerForeground', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(td, FormaButton.danger(label: 'Del', onPressed: () {})),
      );
      expect(_style(tester, 'Del').color, tokens.dangerForeground);
    });
  }

  group('the painted values each brand mode actually renders', () {
    ThemeData byName(String name) =>
        galleryThemes.firstWhere((t) => t.name == name).data;

    test('SpoolIQ primary foreground is the dark neutral (coral change)', () {
      // SpoolIQ moved onBrand to neutral/900 (#222222) so the coral primary
      // button is legible; the component token inherits that in both modes.
      for (final n in <String>['SpoolIQ Light', 'SpoolIQ Dark']) {
        expect(
          _components(byName(n)).button.primaryForeground,
          const Color(0xFF222222),
          reason: n,
        );
      }
    });

    test('Gestalar keeps white on both modes (must not change)', () {
      for (final n in <String>['Gestalar Light', 'Gestalar Dark']) {
        expect(
          _components(byName(n)).button.primaryForeground,
          const Color(0xFFFFFFFF),
          reason: n,
        );
        expect(
          _components(byName(n)).button.dangerForeground,
          const Color(0xFFFFFFFF),
          reason: n,
        );
      }
    });
  });
}
