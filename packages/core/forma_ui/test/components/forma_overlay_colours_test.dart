import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the colours that only appear once an overlay opens — the surface, the
/// highlighted/selected option, the empty state, and a destructive menu item.
/// Goldens capture every overlay closed, so none of this is covered there.
void main() {
  const colors = FormaTestTheme.v4Colors;

  Material raisedSurface(WidgetTester tester) => tester.widget<Material>(
    find.byWidgetPredicate(
      (w) => w is Material && w.color == colors.surface.raised,
    ),
  );

  // The single option/row tile painted with the brand.soft highlight.
  Finder softTile() => find.byWidgetPredicate(
    (w) =>
        w is Container &&
        (w.color == colors.brand.soft ||
            (w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).color == colors.brand.soft)),
  );

  group('FormaSelect overlay', () {
    testWidgets(
      'surface=raised, selected option = soft bg + text.interactive label',
      (tester) async {
        await tester.pumpWidget(
          wrapForTest(
            FormaSelect<int>(
              value: 1,
              options: const [
                FormaSelectOption<int>(value: 1, label: 'Um'),
                FormaSelectOption<int>(value: 2, label: 'Dois'),
              ],
              onChanged: (_) {},
            ),
          ),
        );
        await tester.tap(find.byType(FormaSelect<int>));
        await tester.pumpAndSettle();

        expect(raisedSurface(tester).color, colors.surface.raised);
        // 'Um' is selected and (on open) highlighted: soft bg + brand label.
        expect(softTile(), findsOneWidget);
        // Scope the label to the overlay surface (the trigger shows 'Um' too).
        final optLabel = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is Material && w.color == colors.surface.raised,
          ),
          matching: find.text('Um'),
        );
        expect(
          tester.widget<Text>(optLabel).style!.color,
          colors.text.interactive,
        );
      },
    );

    testWidgets('empty search result reads text.secondary', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaSelect<int>(
            searchable: true,
            options: const [FormaSelectOption<int>(value: 1, label: 'Um')],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.byType(FormaSelect<int>));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.text('Nenhum resultado')).style!.color,
        colors.text.secondary,
      );
    });
  });

  group('FormaCombobox overlay', () {
    testWidgets('surface=raised, first result highlighted with soft bg', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaCombobox<int>(
            search: (_) async => const [
              FormaSelectOption<int>(value: 1, label: 'Alpha'),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.byType(FormaCombobox<int>));
      await tester.pumpAndSettle();

      expect(raisedSurface(tester).color, colors.surface.raised);
      expect(softTile(), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
    });
  });

  group('FormaMenuButton', () {
    testWidgets('surface=raised, destructive item overlay = danger', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          FormaMenuButton(
            items: [
              FormaMenuItem(label: 'Normal', onTap: () {}),
              FormaMenuItem(label: 'Apagar', destructive: true, onTap: () {}),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(FormaMenuButton));
      await tester.pumpAndSettle();

      expect(raisedSurface(tester).color, colors.surface.raised);
      final destructive = tester.widget<MenuItemButton>(
        find.ancestor(
          of: find.text('Apagar'),
          matching: find.byType(MenuItemButton),
        ),
      );
      expect(
        destructive.style!.overlayColor!.resolve(<WidgetState>{}),
        colors.feedback.danger.solid.withValues(alpha: 0.08),
      );
    });
  });

  group('FormaCommandPalette', () {
    testWidgets('surface=raised, highlighted row reads soft bg', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => FormaCommandPalette.show(
                context,
                items: [
                  FormaCommandItem(id: 'a', label: 'Abrir', onSelected: () {}),
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(raisedSurface(tester).color, colors.surface.raised);
      // The first row is highlighted on open: soft bg.
      expect(softTile(), findsOneWidget);
      expect(find.text('Abrir'), findsOneWidget);
    });
  });
}
