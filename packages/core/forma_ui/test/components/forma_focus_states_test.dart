import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the focus-ring / focused-border colours, driven by keyboard focus.
/// The goldens render nothing focused, so these `brand.base` reads are only
/// guarded here.
void main() {
  const colors = FormaTestTheme.v4Colors;

  setUp(() {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  Future<void> tab(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }

  testWidgets('FormaCheckbox focus ring reads brand.base', (tester) async {
    await tester.pumpWidget(
      wrapForTest(FormaCheckbox(value: false, onChanged: (_) {})),
    );
    await tab(tester);
    // The focus ring is the plain Container wrapping the box (an
    // AnimatedContainer); scope to that ancestor so no scaffolding Container
    // is picked up.
    final ring =
        tester
                .widget<Container>(
                  find.ancestor(
                    of: find.byType(AnimatedContainer),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(ring.border!.top.color, colors.brand.base);
  });

  testWidgets('FormaDateField focused border reads brand.base', (tester) async {
    await tester.pumpWidget(wrapForTest(FormaDateField(onChanged: (_) {})));
    await tab(tester);
    final box =
        tester
                .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                .decoration!
            as BoxDecoration;
    expect(box.border!.top.color, colors.brand.base);
  });

  testWidgets('FormaDataTable focused row ring reads brand.base', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapForTest(
        SizedBox(
          height: 200,
          width: 400,
          child: FormaDataTable<String>(
            columns: [
              FormaColumn<String>(
                id: 'c',
                label: 'C',
                cellBuilder: (_, row) => Text(row),
              ),
            ],
            rows: const ['one', 'two'],
            onRowTap: (_) {},
          ),
        ),
      ),
    );
    await tab(tester);
    final ring = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.foregroundDecoration)
        .whereType<BoxDecoration>()
        .first;
    expect(ring.border!.top.color, colors.brand.base);
  });
}
