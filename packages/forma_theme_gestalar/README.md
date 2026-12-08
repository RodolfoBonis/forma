# forma_theme_gestalar

Gestalar brand theme for the [Forma Design System](https://github.com/RodolfoBonis/forma).

A warm, intimate brand for an expecting couple: **terracotta** primary, **sage** accent,
a warm **sand** canvas in light and a warm **dark brown** (`ink`, never pure black) in dark.
Mobile, touch-first density (44pt targets). Titles in **Fraunces**, UI/body in **DM Sans**.

```dart
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';

MaterialApp(
  theme: GestalarTheme.light,
  darkTheme: GestalarTheme.dark,
  themeMode: ThemeMode.system,
  home: const HomePage(),
);
```

Use it with the `forma_ui` primitives, which read colours, typography and shape from the
active theme. In addition to the Forma contracts, both variants register a
`GestalarThemeExtension` with the Gestalar-only tokens; read it via
`Theme.of(context).extension<GestalarThemeExtension>()!` or the `context.gestalar` shortcut.

## Colour mapping (Forma slot ← Gestalar semantic token)

Primitives and the semantic Light/Dark mapping come from the Gestalar Figma file
(`ramps` + the semantic array). Every `FormaThemeExtension` slot is filled in both
variants:

| Forma slot | Gestalar semantic | Light | Dark |
|---|---|---|---|
| `appBackground` | `bg/canvas` | `sand/100` | `ink/950` |
| `cardBackground` | `surface/default` | `white` | `ink/900` |
| `primaryColor` | `brand/default` | `terracotta/600` | `terracotta/400` |
| `primarySurface` | `surface/brand-soft` | `terracotta/50` | `terracotta/950` |
| `primaryBorder` | `brand/soft` | `terracotta/100` | `terracotta/900` |
| `secondaryColor` | `accent/default` | `sage/600` | `sage/400` |
| `secondarySurface` | `surface/accent-soft` | `sage/100` | `sage/900` |
| `accentColor` | `accent/default` | `sage/600` | `sage/400` |
| `accentSurface` | `surface/accent-soft` | `sage/100` | `sage/900` |
| `textPrimary` | `text/primary` | `ink/900` | `sand/100` |
| `textMuted` | `text/secondary` | `ink/600` | `ink/300` |
| `textHint` | `text/tertiary` | `ink/500` | `ink/400` |
| `border` | `border/subtle` | `sand/300` | `ink/800` |
| `borderStrong` | `border/default` | `sand/400` | `ink/700` |
| `successColor` | `feedback/success` | `sage/600` | `sage/400` |
| `successSurface` | `feedback/success-soft` | `sage/100` | `sage/900` |
| `successText` | `text/accent` | `sage/700` | `sage/300` |
| `warningColor` | `feedback/warning` | `honey/700` | `honey/300` |
| `warningSurface` | `feedback/warning-soft` | `honey/100` | `honey/900` |
| `warningText` | *(derived: `feedback/warning`)* | `honey/700` | `honey/300` |
| `urgencySurface` | `surface/peach-soft` | `peach/100` | `terracotta/900` |
| `errorColor` | `feedback/error` | `berry/500` | `berry/300` |
| `errorSurface` | `feedback/error-soft` | `berry/100` | `berry/900` |
| `errorText` | *(derived from berry ramp)* | `berry/700` | `berry/300` |
| `infoSurface` | `feedback/info-soft` | `sky/100` | `sky/900` |
| `infoText` | `feedback/info` | `sky/700` | `sky/300` |
| `primaryHover` | *(derived: `brand/pressed`)* | `terracotta/700` | `terracotta/300` |
| `primaryPress` | *(derived: one step beyond)* | `terracotta/800` | `terracotta/200` |
| `primarySubtle` | `brand/soft` | `terracotta/100` | `terracotta/900` |
| `onPrimary` | `text/on-brand` | `white` | `ink/950` |
| `surfaceElevated` | `surface/raised` | `white` | `ink/800` |

### Judgement calls

- **`secondary` = `accent` = sage.** Gestalar's semantic layer defines a two-colour brand
  (terracotta + sage); it has no distinct "secondary" token, so both Forma secondary and
  accent slots resolve to the sage `accent/*` tokens rather than inventing a third hue.
- **`border`/`borderStrong` ← `border/subtle`/`border/default`.** Gestalar has four border
  tokens (subtle, default, strong, focus) but Forma has two. The everyday divider maps to
  `border/subtle` and the emphasised border to `border/default`; `border/strong` and
  `border/focus` are exposed through `GestalarThemeExtension` instead (focus via
  `borderFocus`).
- **`urgencySurface` ← `surface/peach-soft`.** Gestalar has no "urgency" token; the warm
  peach surface reads as *attention, not error*, so it fills this slot instead of reusing
  `feedback/error-soft`.
- **`warningText`/`errorText` derived.** Gestalar defines no explicit foreground-text tokens
  for warning/error, so `warningText` reuses `feedback/warning` (`honey/700`/`honey/300`,
  already text-grade) and `errorText` steps the error ramp to `berry/700`/`berry/300`.
- **`primaryHover`/`primaryPress` derived.** The only state token is `brand/pressed`; hover
  and press step the terracotta ramp (darker in light, lighter in dark) for distinct feedback.

### Gestalar-only tokens (`GestalarThemeExtension`)

Tokens that Forma has no slot for are **not** added to `forma_foundation`; the theme package
exposes them as its own `ThemeExtension` (with `copyWith`/`lerp`):

| Extension field | Gestalar token | Light | Dark |
|---|---|---|---|
| `roleGestante` | `role/gestante` | `terracotta/500` | `terracotta/400` |
| `roleGestanteSoft` | `role/gestante-soft` | `terracotta/100` | `terracotta/900` |
| `roleParceiro` | `role/parceiro` | `sage/600` | `sage/400` |
| `roleParceiroSoft` | `role/parceiro-soft` | `sage/100` | `sage/900` |
| `publicColor` | `public/default` | `sky/700` | `sky/300` |
| `publicSoft` | `public/soft` | `sky/100` | `sky/900` |
| `surfacePeachSoft` | `surface/peach-soft` | `peach/100` | `terracotta/900` |
| `textBrand` | `text/brand` | `terracotta/700` | `terracotta/300` |
| `borderFocus` | `border/focus` | `terracotta/500` | `terracotta/300` |
| `elevation1/2/3` | elevation 1/2/3 | `ink/900` shadow sets | same |
| `motionInstant/Fast/Base/Slow/Celebrate` | motion durations | 120 / 200 / 320 / 480 / 1200 ms | same |
| `listStagger` | list stagger | 40 ms | same |

## Typography (Gestalar style → `FormaTypographyExtension` slot)

Both fonts are OFL and resolved at runtime via `google_fonts` by family name — the same way
the other brand themes ship their typeface, so **no font assets are bundled** (and no licence
files are vendored). The spec's px size, line-height and tracking are preserved.

| Forma slot | Font | Size / line / tracking | Gestalar style |
|---|---|---|---|
| `displayHero` | Fraunces SemiBold | 40 / 44 / -1% | Display |
| `h1` | Fraunces SemiBold | 32 / 38 / -0.5% | Title 1 |
| `h2` | Fraunces SemiBold | 26 / 32 / -0.5% | Title 2 |
| `h3` | Fraunces SemiBold | 22 / 28 / 0 | Title 3 |
| `h4`, `title18` | DM Sans SemiBold | 17 / 24 / 0 | Headline |
| `title16` | DM Sans SemiBold | 16 / 24 / 0 | Body Strong |
| `title15` | DM Sans SemiBold | 15 / 22 / 0 | Callout (bumped to SemiBold) |
| `body16` | DM Sans Regular | 16 / 24 / 0 | Body |
| `body14` | DM Sans Regular | 14 / 20 / 0 | *(derived)* |
| `body14Medium` | DM Sans Medium | 14 / 20 / 0 | Subhead |
| `body13` | DM Sans Regular | 13 / 16 / 0 | *(derived)* |
| `body13Bold` | DM Sans SemiBold | 13 / 16 / 0 | Label |
| `caption12` | DM Sans Regular | 12 / 16 / 0 | Caption |
| `caption12Med` | DM Sans SemiBold | 12 / 16 / 0 | Caption Strong |
| `overline10` | DM Sans Bold | 11 / 14 / 8% | Overline (uppercase at call site) |
| `nav10`, `nav10Bold` | DM Sans Medium/SemiBold | 11 / 14 / 0 | *(TabBar labels)* |

The spec's **Numeric XL** (64/68) and **Numeric L** (40/44) have no Forma slot and are exposed
as `GestalarTypography.numericXl` / `.numericL` for hero counters.

## Contrast (WCAG)

Measured with Flutter's relative-luminance (`Color.computeLuminance`). Body/primary-action
text meets AA (≥ 4.5:1) in both variants; semantic/accent "text" tokens are used for labels,
badges and large text and meet AA large-text / UI (≥ 3:1). The tests assert these thresholds.

Pairs **below small-text AA (4.5:1)** — kept as-is (palette not altered), use at ≥ 18px or
16px-bold:

| Pair | Variant | Ratio |
|---|---|---|
| `warningText` on `warningSurface` (`honey/700` on `honey/100`) | light | **4.29** |
| `roleGestante` on `cardBackground` (`terracotta/500` on white) | light | **3.82** |
| `textHint` on `cardBackground` (`ink/400` on `ink/900`) — placeholder/disabled, WCAG-exempt | dark | **4.32** |

All other defined text/background pairs are ≥ 4.5:1.
