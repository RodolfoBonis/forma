// Guard for the engine's conditional interactive-label theming (phase 3e
// follow-up). Two things:
//   1. The brands where text.interactive == brand.base (Gestalar both, PF —
//      and SpoolIQ dark) must NOT gain the text/outlined/elevated-button,
//      tab-bar, list-tile or floating-label themes, so their ThemeData stays
//      byte-identical to Material's defaults.
//   2. Where it IS themed (SpoolIQ light), a real Material TextField floats its
//      label in the interactive colour ONLY while focused and neither error nor
//      disabled — the resting, error and disabled states keep Material's
//      defaults, so the error cue is not lost.
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/gallery_themes.dart';
import 'package:forma_theme_spooliq/forma_theme_spooliq.dart';
import 'package:material_ui/material_ui.dart';

/// The painted colour of the floating label `Email` inside a rendered
/// InputDecorator.
Color _labelColor(WidgetTester tester) {
  final rich = tester
      .widgetList<RichText>(find.byType(RichText))
      .firstWhere((r) => r.text.toPlainText() == 'Email');
  return rich.text.style!.color!;
}

Future<void> _pumpField(
  WidgetTester tester, {
  required ThemeData theme,
  bool enabled = true,
  String? errorText,
  bool focus = false,
}) async {
  final node = FocusNode();
  addTearDown(node.dispose);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: TextField(
          focusNode: node,
          enabled: enabled,
          // A value keeps the label floating in every state.
          controller: TextEditingController(text: 'x'),
          decoration: InputDecoration(labelText: 'Email', errorText: errorText),
        ),
      ),
    ),
  );
  if (focus) {
    node.requestFocus();
    await tester.pumpAndSettle();
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  group('brands where interactive == brand.base keep Material defaults', () {
    for (final name in const <String>[
      'Gestalar Light',
      'Gestalar Dark',
      'Plantão Fácil Light',
      'SpoolIQ Dark',
    ]) {
      test('$name does not set the interactive-label themes', () {
        final t = galleryThemes.firstWhere((g) => g.name == name).data;
        expect(t.textButtonTheme, const TextButtonThemeData());
        expect(t.outlinedButtonTheme, const OutlinedButtonThemeData());
        expect(t.elevatedButtonTheme, const ElevatedButtonThemeData());
        expect(t.inputDecorationTheme.floatingLabelStyle, isNull);
        expect(t.tabBarTheme.labelColor, isNull);
        expect(t.listTileTheme.selectedColor, isNull);
      });
    }
  });

  group('SpoolIQ light floating label by state (a real TextField)', () {
    final interactive = SpooliqTheme.light
        .extension<FormaThemeData>()!
        .colors
        .text
        .interactive;

    testWidgets('focused → the interactive colour', (tester) async {
      await _pumpField(tester, theme: SpooliqTheme.light, focus: true);
      expect(_labelColor(tester), interactive);
    });

    testWidgets('resting (unfocused) → not the interactive colour', (
      tester,
    ) async {
      await _pumpField(tester, theme: SpooliqTheme.light);
      expect(_labelColor(tester), isNot(interactive));
    });

    testWidgets('error → not interactive (keeps the error cue)', (
      tester,
    ) async {
      await _pumpField(
        tester,
        theme: SpooliqTheme.light,
        focus: true,
        errorText: 'Obrigatório',
      );
      expect(_labelColor(tester), isNot(interactive));
    });

    testWidgets('disabled → not interactive', (tester) async {
      await _pumpField(tester, theme: SpooliqTheme.light, enabled: false);
      expect(_labelColor(tester), isNot(interactive));
    });
  });
}
