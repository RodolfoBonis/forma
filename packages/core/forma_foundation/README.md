# forma_foundation

Foundation layer of the [Forma Design System](https://github.com/RodolfoBonis/forma).

Provides the brand-agnostic base every Forma package builds on:

- **Design tokens** — `FormaSpacing`, `FormaRadius`, `FormaDurations`.
- **Theme engine** — `FormaTheme.build` produces a Material 3 `ThemeData` and registers
  the Forma extensions.
- **Contracts** — `FormaColors` (grouped v4 semantic colours, read via
  `context.forma.colors`), `FormaTypeScale` (a role-named v4 type scale, read via
  `context.forma.typography`), `FormaShape` (corner radii by role, read via
  `context.forma.shape`), `FormaDensity` (control sizing + a
  `FormaDensityMode`, read via `context.forma.density`), `FormaElevation`
  (shadow sets by level, read via `context.forma.elevation`), `FormaMotion`
  (durations + easing curves, read via `context.forma.motion`) and
  `FormaComponents` (per-component tokens such as badge/avatar/mode-toggle text
  weights, read via `context.forma.components`), plus the legacy
  `FormaThemeExtension` / `FormaTypographyExtension` / `FormaShapeExtension`
  kept until components migrate off them. `FormaElevation`/`FormaMotion`/
  `FormaComponents` have no legacy extension; their shared defaults live in
  `FormaEffectsDefaults` and `FormaComponentDefaults`, and `FormaTheme.build`
  falls back to them (its optional `formaElevation`/`formaMotion`/
  `formaComponents`). Each brand bundles its own fonts; nothing is fetched at
  runtime.

It contains no components and no brand colors. Theme packages fill the contracts; `forma_ui`
consumes them.

```dart
import 'package:forma_foundation/forma_foundation.dart';

// With a brand's generated v4 type scale (the preferred path):
final theme = FormaTheme.build(
  extension: myBrandExtension,
  typography: MyBrandTypeScale.scale,
  seedColor: const Color(0xFF9B2242),
);

// Or from a single bundled family — pass the package-resolved name
// (`packages/<package>/<family>`), since a font declared in a package
// registers under that name and a bare `'Inter'` would fall back:
final theme = FormaTheme.build(
  extension: myBrandExtension,
  fontFamily: 'packages/forma_theme_plantao_facil/Inter',
  seedColor: const Color(0xFF9B2242),
);
```

See the [repository README](https://github.com/RodolfoBonis/forma) for the full architecture.
