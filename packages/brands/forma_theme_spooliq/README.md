# forma_theme_spooliq

SpoolIQ brand theme for the [Forma Design System](https://github.com/RodolfoBonis/forma).

Light and dark themes (coral primary with teal accent) tuned for desktop: they fill
the compact desktop density and use **Inter**,
which is bundled with the package (`fonts/Inter.ttf`, SIL OFL) and resolved offline — nothing is
fetched at runtime. Depends only on `forma_foundation`.

## Accessibility (v4 phase 3e)

The coral primary is light, so foregrounds on it are **dark**, not white:
`text.onBrand` and `icon.onBrand` are `neutral/900` (#222222 — 5.73:1 on coral),
which every on-brand widget now follows (primary button, mode toggle, checkmark,
switch thumb, push-notification icon). Brand-coloured *text* is `primary/800`
(#A84141 — 6.00:1 on white; `primary/700` reached only 4.45:1), muted text is
`neutral/550` (#6B6B6B — 5.33:1 on white, 4.97:1 on canvas), and success-on-soft
text is #006B6F (5.08:1). The light `brand.pressed` moved to `primary/600` (the
darkest coral step keeping dark-text AA; `primary/700` fell to 3.57:1). Brand-
coloured interactive labels (ghost/text buttons, selected tabs/sidebar/
pagination, primary badges, dropdown-selected rows) read `text.interactive` =
`primary/800` (light) / `primary/500` (dark) — legible on neutral and
`brand.soft` surfaces where the coral fill is not; fills/borders stay coral.
Every declared text/background pair clears WCAG AA with **no waivers**.

```dart
import 'package:forma_theme_spooliq/forma_theme_spooliq.dart';

MaterialApp(
  theme: SpooliqTheme.light,
  darkTheme: SpooliqTheme.dark,
  home: const HomePage(),
);
```

Use it with the `forma_ui` primitives, which read their colors, typography and shape from the
active theme. See the [repository README](https://github.com/RodolfoBonis/forma) for the full
architecture.
