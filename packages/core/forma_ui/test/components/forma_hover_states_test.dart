import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../test_theme.dart';

/// Pins the hover colours the goldens never capture (they render no pointer).
/// Drives a real mouse hover over each target and reads the resulting colour.
void main() {
  const colors = FormaTestTheme.v4Colors;

  setUp(() {
    // `FocusableActionDetector` (checkbox, date field, data-table row) only
    // raises its hover highlight in the pointer ("traditional") strategy;
    // otherwise the hover state never flips in a test.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  Future<void> hover(WidgetTester tester, Finder target) async {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(target));
    await tester.pumpAndSettle();
  }

  BoxDecoration animatedBox(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration!
          as BoxDecoration;

  testWidgets('FormaCheckbox hover borders the box with brand.base', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapForTest(FormaCheckbox(value: false, onChanged: (_) {})),
    );
    await hover(tester, find.byType(FormaCheckbox));
    expect(animatedBox(tester).border!.top.color, colors.brand.base);
  });

  testWidgets('FormaDateField hover borders with border.strong', (
    tester,
  ) async {
    await tester.pumpWidget(wrapForTest(FormaDateField(onChanged: (_) {})));
    await hover(tester, find.byType(FormaDateField));
    expect(animatedBox(tester).border!.top.color, colors.border.strong);
  });

  testWidgets('FormaSelect trigger hover borders with border.strong', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapForTest(
        FormaSelect<int>(
          options: const [FormaSelectOption<int>(value: 1, label: 'Um')],
          onChanged: (_) {},
        ),
      ),
    );
    await hover(tester, find.byType(FormaSelect<int>));
    expect(animatedBox(tester).border!.top.color, colors.border.strong);
  });

  testWidgets('FormaPagination page button hovers to bg.canvas', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapForTest(
        FormaPagination(page: 1, totalPages: 3, onPageChanged: (_) {}),
      ),
    );
    // Hover the "2" page button (not the current page 1).
    await hover(tester, find.text('2'));
    final hovered = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((a) => a.decoration! as BoxDecoration)
        .firstWhere((d) => d.color == colors.bg.canvas);
    expect(hovered.color, colors.bg.canvas);
  });

  testWidgets('FormaDataTable row hovers to brand.base @ 6%', (tester) async {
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
    await hover(tester, find.text('one'));
    final hovered = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .firstWhere(
          (d) => d.color == colors.brand.base.withValues(alpha: 0.06),
        );
    expect(hovered.color, colors.brand.base.withValues(alpha: 0.06));
  });
}
