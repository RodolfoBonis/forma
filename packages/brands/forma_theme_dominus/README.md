# forma_theme_dominus

Dominus brand theme for the [Forma Design System](https://github.com/RodolfoBonis/forma).

A dark theme (wine-red primary with brass accent) that fills the v4 `FormaColors` contract and ships its
type scale. Its font (**Inter**) is bundled with the package (`fonts/Inter.ttf`, SIL OFL) and
resolved offline — nothing is fetched at runtime. Depends only on `forma_foundation`.

## Accessibility (v4 phase 3e)

Brand-coloured *text* uses a lighter wine `brand.primaryText` (#CF6E87 — 4.97:1
on the elevated surface) so it is legible on the dark surfaces; the solid brand
FILL stays the wine #9B2242. The engine paints text/outlined Material buttons
with the legible `text.interactive` (the snackbar action reads `text.brand`;
for Dominus both are the same lighter wine). On the danger red
(#E5484D) white reaches only 3.91:1, so `text.onDanger` is the near-black
`bg.canvas` (5.0:1); it drives both `ColorScheme.onError` and the Forma danger
button's label. Brand-coloured interactive labels (ghost/text buttons, selected
tabs, dropdown-selected rows) read `text.interactive` = the same lighter wine
`brand.primaryText`; the solid brand FILL stays #9B2242.

```dart
import 'package:forma_theme_dominus/forma_theme_dominus.dart';

MaterialApp(theme: DominusTheme.dark, home: const HomePage());
```

## Material styling

`DominusTheme.dark` runs through the shared Forma theme engine with a full
`FormaMaterialSpec` (v4 phase 3c): the Material `ColorScheme` is mapped from the
v4 `FormaColors` (its rose `secondary` as the Material secondary), and the dialog,
checkbox, snackbar, bottom-sheet, progress, scrollbar, popup-menu / menu and
tooltip sub-themes are themed from the brand tokens. It keeps the default splash
and merges its `TextTheme` over Material typography.

Use it with the `forma_ui` primitives, which read their colors and typography from the active
theme. See the [repository README](https://github.com/RodolfoBonis/forma) for the full architecture.
