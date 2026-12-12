import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_testing/forma_testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FormaTestTheme.data', () {
    testWidgets('registers the three Forma theme extensions', (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        wrapWithTestTheme(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final theme = Theme.of(captured);
      expect(
        theme.extension<FormaThemeExtension>(),
        same(FormaTestTheme.colors),
      );
      expect(theme.extension<FormaTypographyExtension>(), isNotNull);
      // Mobile shape by default: no desktop shape extension registered.
      expect(theme.extension<FormaShapeExtension>(), isNull);
    });

    testWidgets('desktop wrap registers the desktop shape extension', (
      tester,
    ) async {
      late BuildContext captured;
      await tester.pumpWidget(
        wrapWithTestTheme(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
          desktop: true,
        ),
      );

      expect(
        Theme.of(captured).extension<FormaShapeExtension>(),
        same(FormaShapeExtension.desktop),
      );
    });

    test('data(shape:) adds the shape extension only when supplied', () {
      expect(FormaTestTheme.data().extension<FormaShapeExtension>(), isNull);
      expect(
        FormaTestTheme.data(shape: FormaShapeExtension.desktop)
            .extension<FormaShapeExtension>(),
        same(FormaShapeExtension.desktop),
      );
    });
  });

  // A plain `test` (not `testWidgets`): `FontLoader.load` schedules a
  // system-font relayout frame callback, which the `testWidgets` teardown would
  // flag as "an animation is still running". In real golden use the callback is
  // flushed by the frames pumped after loading.
  test('loadAppFonts completes without throwing', () async {
    await expectLater(loadAppFonts(), completes);
  });
}
