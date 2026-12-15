# forma_testing

Shared test-support layer for the [Forma Design System](https://github.com/RodolfoBonis/forma).

It depends only on `forma_foundation`, so `forma_ui`, the gallery, and brand packages can
dev-depend on it without creating a dependency cycle.

What it provides:

- **`FormaTestTheme`** — a single canonical fake theme. `FormaTestTheme.v4Colors`
  and `FormaTestTheme.v4Typography` are the fake v4 contracts; `FormaTestTheme
  .data(desktop: …)` builds a `ThemeData` carrying a `FormaThemeData` (the fake
  colours, typography, shape/density and resolved component defaults).
- **`wrapWithTestTheme`** — wraps a widget in a `MaterialApp` with the test theme (mobile
  shape by default, desktop shape via `desktop: true`).
- **`loadAppFonts`** — registers every family in `FontManifest.json` (including bundled
  package fonts) with `FontLoader`, so goldens render real fonts instead of the placeholder
  test font.
- **Golden helpers** — `expectWidgetMatchesGolden` pumps a widget at a fixed surface size
  and device pixel ratio 1.0 and compares it against a golden path; `useGoldenSurface`
  fixes the surface with consistent tear-down.
- **Golden comparator** — `useFormaGoldenComparator()` (call it in `setUpAll`) compares
  exactly by default. When `FORMA_GOLDEN_TOLERANCE_PERCENT` is set it accepts that share
  of the golden's content pixels (those that are not its background colour) plus 24
  pixels, for machines that anti-alias edges differently. It writes failure images under
  `failures/<golden directory>/` so the same story under two themes does not overwrite
  itself.

```dart
import 'package:forma_testing/forma_testing.dart';

testWidgets('renders', (tester) async {
  await tester.pumpWidget(wrapWithTestTheme(const MyWidget()));
  expect(find.byType(MyWidget), findsOneWidget);
});
```

See the [repository README](https://github.com/RodolfoBonis/forma) for the full architecture.
