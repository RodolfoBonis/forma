import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/forma_gallery.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Use a wide surface so the three-pane (non-drawer) layout is exercised.
  setUp(TestWidgetsFlutterBinding.ensureInitialized);

  Future<void> pumpGallery(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GalleryApp(
        root: [
          GalleryFolder(
            'Components',
            children: [
              GalleryFolder('Buttons', children: [_buttonComponent()]),
            ],
          ),
        ],
        // The shared canonical fake theme; carries the Forma extensions so
        // components render without hand-rolling a theme here.
        themes: [GalleryTheme('Test', FormaTestTheme.data())],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('navigates to a use case and renders the preview', (
    tester,
  ) async {
    await pumpGallery(tester);

    // Expand the Buttons folder, then the FormaButton component.
    await tester.tap(find.text('Buttons'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FormaButton'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playground'));
    await tester.pumpAndSettle();

    // The preview shows the button with its initial knob value.
    expect(find.widgetWithText(FormaButton, 'Confirmar'), findsOneWidget);
  });

  testWidgets('editing a knob updates the preview live', (tester) async {
    await pumpGallery(tester);

    await tester.tap(find.text('Buttons'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FormaButton'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playground'));
    await tester.pumpAndSettle();

    // The controls panel registered a "Label" text field; edit it.
    final labelField = find.widgetWithText(TextField, 'Confirmar');
    expect(labelField, findsOneWidget);

    await tester.enterText(labelField, 'Salvar');
    await tester.pumpAndSettle();

    // Preview reflects the new value; old value is gone.
    expect(find.widgetWithText(FormaButton, 'Salvar'), findsOneWidget);
    expect(find.widgetWithText(FormaButton, 'Confirmar'), findsNothing);
  });
}

GalleryComponent _buttonComponent() {
  return GalleryComponent(
    'FormaButton',
    useCases: [
      UseCase('Playground', (context, k) {
        final label = k.string(label: 'Label', initialValue: 'Confirmar');
        return Padding(
          padding: const EdgeInsets.all(24),
          child: FormaButton(label: label, onPressed: () {}),
        );
      }),
      UseCase('All Variants', (context, k) => const SizedBox.shrink()),
    ],
  );
}
