# forma_theme_gestalar

Gestalar brand theme for the [Forma Design System](https://github.com/RodolfoBonis/forma).

A warm, intimate brand for an expecting couple: **terracotta** primary, **sage** accent,
a warm **sand** canvas in light and a warm **dark brown** (`ink`, never pure black) in dark.
Mobile, touch-first density (44pt targets). Titles in **Fraunces**, UI/body in **DM Sans**
— both fonts are bundled with the package and resolved offline (no runtime font fetch).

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

The spec's size scales are exposed as constants: `GestalarSpacing`
(`0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64`), `GestalarRadius`
(`sm 8, md 12, lg 16, xl 24, 2xl 32, full 999`) and `GestalarElevation`
(`level1/2/3`, also surfaced on the extension as `elevation1/2/3`).

## Colour mapping (Forma slot ← Gestalar semantic token)

Primitives and the semantic Light/Dark mapping come from the Gestalar Figma file
(`ramps` + the semantic array). Every v4 `FormaColors` slot is filled in both
variants:

| Forma slot | Gestalar semantic | Light | Dark |
|---|---|---|---|
| `bg.canvas` | `bg/canvas` | `sand/100` | `ink/950` |
| `surface.base` | `surface/default` | `white` | `ink/900` |
| `brand.base` | `brand/default` | `terracotta/600` | `terracotta/400` |
| `brand.soft` | `surface/brand-soft` | `terracotta/50` | `terracotta/950` |
| `brand.softBorder` | `brand/soft` | `terracotta/100` | `terracotta/900` |
| `secondary.base` | `accent/default` | `sage/600` | `sage/400` |
| `secondary.soft` | `surface/accent-soft` | `sage/100` | `sage/900` |
| `accent.base` | `accent/default` | `sage/600` | `sage/400` |
| `accent.soft` | `surface/accent-soft` | `sage/100` | `sage/900` |
| `text.primary` | `text/primary` | `ink/900` | `sand/100` |
| `text.secondary` | `text/secondary` | `ink/600` | `ink/300` |
| `text.tertiary` | `text/tertiary` | `ink/500` | `ink/400` |
| `border.subtle` | `border/subtle` | `sand/300` | `ink/800` |
| `border.base` | `border/default` | `sand/400` | `ink/700` |
| `border.strong` | `border/strong` | `ink/400` | `ink/400` |
| `feedback.success.solid` | `feedback/success` | `sage/600` | `sage/400` |
| `feedback.success.soft` | `feedback/success-soft` | `sage/100` | `sage/900` |
| `feedback.success.onSoft` | `text/accent` | `sage/700` | `sage/300` |
| `feedback.warning.solid` | `feedback/warning` | `honey/700` | `honey/300` |
| `feedback.warning.soft` | `feedback/warning-soft` | `honey/100` | `honey/900` |
| `feedback.warning.onSoft` | *(derived: darkened for legibility)* | `honey/900` | `honey/300` |
| `alertBanner.urgencySurface` (component) | `surface/peach-soft` | `peach/100` | `terracotta/900` |
| `feedback.danger.solid` | `feedback/error` | `berry/500` | `berry/300` |
| `feedback.danger.soft` | `feedback/error-soft` | `berry/100` | `berry/900` |
| `feedback.danger.onSoft` | *(derived from berry ramp)* | `berry/700` | `berry/300` |
| `feedback.info.soft` | `feedback/info-soft` | `sky/100` | `sky/900` |
| `feedback.info.onSoft` | `feedback/info` | `sky/700` | `sky/300` |
| `brand.hover` | *(derived: midpoint default↔pressed)* | `~terracotta/650` | `~terracotta/350` |
| `brand.pressed` | `brand/pressed` | `terracotta/700` | `terracotta/300` |
| `brand.subtle` | `brand/soft` | `terracotta/100` | `terracotta/900` |
| `text.onBrand` | `text/on-brand` | `white` | `ink/950` |
| `text.onSecondary` | *(matches Material-seeded onSecondary)* | `white` | `#442A22` |
| `text.onAccent` | *(not engine-mapped — Gestalar's Material secondary is its own secondary, not accent — so chosen freely to clear the pair)* | `white` | `ink/950` |
| `text.onDanger` | *(matches Material-seeded onError)* | `white` | `#690005` |
| `text.interactive` | = `brand.base` (distinct from `text.brand`) | `terracotta/600` | `terracotta/400` |
| `surface.raised` | `surface/raised` | `white` | `ink/800` |

### Judgement calls

- **`secondary` = `accent` = sage.** Gestalar's semantic layer defines a two-colour brand
  (terracotta + sage); it has no distinct "secondary" token, so both Forma secondary and
  accent slots resolve to the sage `accent/*` tokens rather than inventing a third hue.
- **`border/*` fully mapped (phase 3d).** Gestalar's four border tokens now map one-to-one
  onto the v4 contract: `border.subtle` ← `border/subtle`, `border.base` ← `border/default`,
  `border.strong` ← `border/strong` (`ink/400`), and `border.focus` ← `border/focus`. Phase 3d
  corrected the 3.x off-by-one, where the default border lived in `border.strong` and the real
  strong border (`ink/400`) was exposed through the now-removed
  `GestalarThemeExtension.borderStrong`. `border/focus` is still mirrored by
  `GestalarThemeExtension.borderFocus` (it equals `border.focus`).
- **`alertBanner.urgencySurface` ← `surface/peach-soft` (component token).** Gestalar has
  no "urgency" semantic token; the warm peach surface reads as *attention, not error*, so
  it overrides this per-mode colour component token instead of reusing `feedback/error-soft`.
- **Phase-3e foreground slots match what the engine seeded.** `text.onSecondary`,
  `text.onAccent` and `text.onDanger` were authored to the exact colours the
  Material engine seeded for Gestalar before phase 3e mapped them, so the
  resolved `ThemeData` is byte-identical. Likewise, the five dark-mode foreground
  colour *component* tokens (primary/danger button, mode-toggle selected label,
  checkmark, push icon) are pinned to `white`: Gestalar dark's on-brand
  foreground is warm ink, but those widgets rendered white before the component
  tier, so the override keeps every golden unchanged. `text.interactive` (the
  brand-coloured interactive label colour) equals Gestalar's `brand.base`
  (terracotta/600 light, terracotta/400 dark) — distinct from `text.brand`
  (terracotta/700/300) — because the brand fill already clears AA as text, so
  interactive labels keep today's colour.
- **`warningText` derived (darkened).** Gestalar defines no explicit warning-foreground
  token. The fill (`feedback/warning` = `honey/700`) gives only 4.29:1 on `honey/100`, which
  fails small-text AA at the 11px FormaBadge renders. Light `warningText` is therefore the
  darkest step `honey/900` (10.19:1); dark keeps `honey/300` on `honey/900` (7.63:1).
  `errorText` likewise steps the error ramp to `berry/700`/`berry/300`.
- **`primaryPress`/`primaryHover`.** Press is the design's `brand/pressed`
  (`terracotta/700` light, `terracotta/300` dark). The ramp has no token halfway to the rest
  colour, so hover is **derived** as the midpoint of `brand/default`↔`brand/pressed`
  (`Color.lerp(..., 0.5)`) — a subtle intermediate interaction step.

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
| `bgSubtle` | `bg/subtle` | `sand/200` | `ink/900` |
| `surfaceSunken` | `surface/sunken` | `sand/200` | `ink/950` |
| `textBrand` | `text/brand` | `terracotta/700` | `terracotta/300` |
| `textDisabled` | `text/disabled` | `ink/300` | `ink/600` |
| `borderFocus` | `border/focus` | `terracotta/500` | `terracotta/300` |
| `iconDefault` | `icon/default` | `ink/700` | `ink/200` |
| `iconMuted` | `icon/muted` | `ink/400` | `ink/500` |
| `iconOnBrand` | `icon/on-brand` | `white` | `ink/950` |
| `elevation1/2/3` | elevation 1/2/3 | `ink/900` shadow sets | same |
| `motionInstant/Fast/Base/Slow/Celebrate` | motion durations | 120 / 200 / 320 / 480 / 1200 ms | same |
| `listStagger` | list stagger | 40 ms | same |

## Typography (Gestalar style → `FormaTypeScale` role)

Both fonts are OFL and **bundled with the package** as variable `.ttf` files under `fonts/`
(declared in `pubspec.yaml`, referenced with `package: 'forma_theme_gestalar'`). Nothing is
fetched from Google at runtime — the app stays offline-first and privacy-first. Weights are
applied through a `wght` [FontVariation] alongside `fontWeight`, pinning each role to the weight
the spec uses (Fraunces SemiBold; DM Sans Regular / Medium / SemiBold / Bold). A later
`fontWeight` override does not move the pinned axis, though a requested weight `>= w600` still
synthesises bold. Each family
ships its `OFL.txt`. The spec's px size, line-height and tracking are preserved.

Bundled size: **Fraunces ≈ 351 KB + DM Sans ≈ 234 KB** variable TTFs (upright only) + the two
`OFL.txt` (≈ 9 KB) = **≈ 0.59 MB** of font assets; the whole package stays well under 1 MB.

| Forma slot | Font | Size / line / tracking | Gestalar style |
|---|---|---|---|
| `displayHero` | Fraunces SemiBold | 40 / 44 / -1% | Display |
| `h1` | Fraunces SemiBold | 32 / 38 / -0.5% | Title 1 |
| `h2` | Fraunces SemiBold | 26 / 32 / -0.5% | Title 2 |
| `h3` | Fraunces SemiBold | 22 / 28 / 0 | Title 3 |
| `h4`, `title18` | DM Sans SemiBold | 17 / 24 / 0 | Headline |
| `title16` | DM Sans SemiBold | 16 / 24 / 0 | Body Strong |
| `title15` | DM Sans SemiBold | 15 / 22 / 0 | *(SemiBold 15/22 — see `callout` for the Regular cut)* |
| `body16` | DM Sans Regular | 16 / 24 / 0 | Body |
| `body14` | DM Sans Regular | 14 / 20 / 0 | *(derived)* |
| `body14Medium` | DM Sans Medium | 14 / 20 / 0 | Subhead |
| `body13` | DM Sans Regular | 13 / 16 / 0 | *(derived)* |
| `body13Bold` | DM Sans SemiBold | 13 / 16 / 0 | Label |
| `caption12` | DM Sans Regular | 12 / 16 / 0 | Caption |
| `caption12Med` | DM Sans SemiBold | 12 / 16 / 0 | Caption Strong |
| `overline10` | DM Sans Bold | 11 / 14 / 8% | Overline (uppercase at call site) |
| `nav10`, `nav10Bold` | DM Sans Medium/SemiBold | 11 / 14 / 0 | *(TabBar labels)* |

Styles that have no Forma slot are exposed as getters on `GestalarTypography`:

| Getter | Font | Size / line / tracking | Gestalar style |
|---|---|---|---|
| `callout` | DM Sans Regular | 15 / 22 / 0 | Callout |
| `numericL` | Fraunces SemiBold | 40 / 44 / -1% | Numeric L |
| `numericXl` | Fraunces SemiBold | 64 / 68 / -2% | Numeric XL |

## Contrast (WCAG 2.1)

Measured with Flutter's relative-luminance (`Color.computeLuminance`), the same path the app
renders at. Thresholds used here: **small-text AA = 4.5:1**; **large text (≥ 24 px regular, or
≥ 18.66 px / 14 pt bold) and UI components = 3:1**.

**Every text token, on every surface it is used on, meets small-text AA (≥ 4.5:1) in both
variants — with one documented exception (dark `textHint`).** The contrast test enforces 4.5:1
for every text-on-surface pair the theme defines and carries a single named exception map (pair
→ accepted floor + reason), so a regression in any other pair fails.

Representative ratios (foreground text token on its surface), worst case per token:

| Text token | On surface | Light | Dark |
|---|---|---|---|
| `text.primary` | canvas / card | 14.3 / 15.4 | 16.8 / 14.3 |
| `text.secondary` | card / raised | 7.8 | 6.7 / 5.8 |
| `text.tertiary` | canvas / card / raised | 5.1 / 5.4 / 5.4 | 5.1 / **4.32** / **3.76** |
| `feedback.success.onSoft` | `success-soft` | 5.43 | 6.19 |
| `feedback.warning.onSoft` | `warning-soft` | 10.19 | 7.63 |
| `feedback.danger.onSoft` | `error-soft` | 6.67 | 6.83 |
| `feedback.info.onSoft` | `info-soft` | 5.61 | 7.26 |
| `textBrand` | `brand-soft` | 6.58 | 8.29 |
| `text.onBrand` | `brand/default` | 5.17 | 6.50 |

**Exception (documented, enforced).** Dark `textHint` (`text/tertiary`, `ink/400`) is a
low-emphasis hint/tertiary colour: **4.32:1** on `surface/default` & `bg/subtle` (`ink/900`)
and **3.76:1** on `surface/raised` (`ink/800`) — above the 3:1 UI/large-text floor but below
small-text AA. This token is **not** WCAG-exempt (placeholder text is *not* exempt under
WCAG); it is an accepted design floor. Reserve it for non-essential hints, and use
`text.secondary` (`ink/300`) or `text.primary` for anything the user must read on a dark
surface.

### Accent / fill colours — not for small text

These tokens are for **icons, fills, chips, borders, avatars and badges**, not body or label
text. Against their nearest surfaces they fall below small-text AA (some below 3:1), by design.
For text on a soft surface use the matching *text* token instead:

| Fill colour | On surface | Ratio | Use this text token instead |
|---|---|---|---|
| `roleGestante` `terracotta/500` | `role/gestante-soft` `terracotta/100` | 3.15 | `textBrand` (`terracotta/700`) |
| `roleGestante` `terracotta/500` | canvas `sand/100` | 3.55 | `textBrand` / `textPrimary` |
| `roleParceiro` / `successColor` / `secondary` `sage/600` | `sage/100` soft | 3.81 | `successText` (`sage/700`) |
| `errorColor` `berry/500` | `error-soft` `berry/100` | 3.75 | `errorText` (`berry/700`) |
| *(dark)* `roleGestante` `terracotta/400` | `role/gestante-soft` `terracotta/900` | 4.49 | `textBrand` (`terracotta/300`) |

Soft-surface text pairings: `brand.soft` → `textBrand` (brand token);
`accent.soft`/`feedback.success.soft` → `feedback.success.onSoft`;
`feedback.warning.soft` → `feedback.warning.onSoft`; `feedback.danger.soft` →
`feedback.danger.onSoft`; `feedback.info.soft` → `feedback.info.onSoft`; neutral
`bg.subtle` & `surface.sunken` → `text.primary`/`text.secondary`.
