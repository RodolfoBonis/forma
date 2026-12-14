# forma_foundation

Foundation layer of the [Forma Design System](https://github.com/RodolfoBonis/forma).

Provides the brand-agnostic base every Forma package builds on:

- **Design tokens** — `FormaSpacing`, `FormaRadius`, `FormaDurations`.
- **Theme engine** — `FormaThemeData.toThemeData` produces a Material 3
  `ThemeData` from a `FormaThemeData` and the legacy scaffolding extensions. It
  is the single place in the system that builds a brand's `ThemeData`; the
  Material-level differences between brands are a typed `FormaMaterialSpec`, not
  per-brand code.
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
  kept only as scaffolding the engine registers (components no longer read
  them; removed in a later slice). `FormaElevation`/`FormaMotion`/
  `FormaComponents` have no legacy extension; their shared defaults live in
  `FormaEffectsDefaults` and `FormaComponentDefaults`, which a `FormaThemeData`
  carries. Each brand bundles its own fonts; nothing is fetched at runtime.

It contains no components and no brand colors. Theme packages fill the contracts; `forma_ui`
consumes them.

```dart
import 'package:forma_foundation/forma_foundation.dart';

// Assemble the v4 contracts (from a brand's generated holders) into a
// FormaThemeData, then run it through the engine. The seed-only default adds
// no Material-level customisation beyond a seeded ColorScheme and the Forma
// extensions:
final theme = FormaThemeData(
  colors: MyBrandSemanticColors.light,
  typography: MyBrandTypeScale.scale,
  shape: MyBrandShape.shape,
  density: MyBrandShape.density,
  elevation: MyBrandEffects.elevation,
  motion: MyBrandEffects.motion,
  components: MyBrandComponents.components,
).toThemeData(
  legacyColors: MyBrandLegacyColors.light,
  seedColor: const Color(0xFF9B2242),
);

// A brand that customises the Material layer passes a FormaMaterialSpec, which
// states every difference (mapped ColorScheme, component themes, splash, …) as
// typed data:
final customised = formaThemeData.toThemeData(
  legacyColors: MyBrandLegacyColors.light,
  seedColor: const Color(0xFF9B2242),
  spec: const FormaMaterialSpec(
    colorScheme: FormaColorSchemeSpec(),
    surfaceOverlays: true,
    checkboxRadius: 6,
    dialog: FormaDialogSpec(),
    // Apply the Forma TextTheme raw instead of merging it over Material's
    // default typography (so its styles keep no decoration/decorationColor).
    mergeTextTheme: false,
  ),
);
```

See the [repository README](https://github.com/RodolfoBonis/forma) for the full architecture.
