# Forma design tokens

This directory is the **single source of truth** for Forma's design tokens.
The JSON here is authored by hand; the Dart under `packages/**/lib/**/*.g.dart`
and `tokens/tokens.resolved.json` are **generated** from it by the
`tools/forma_tokens` CLI and committed to the repo.

> Never edit a generated file (`*.g.dart`, `tokens.resolved.json`) by hand.
> Change the JSON here and run `melos run tokens:build`.

## Format

Tokens are written in the [Design Tokens Community Group] format
([Design Tokens Format Module `2025.10`][dtcg], the Final Community Group
Report of 28 October 2025 — a stable report intended for implementation, not a
draft). A token is an object with a `$value` and usually inherits its `$type`
from an enclosing group:

```jsonc
{
  "$type": "color",
  "primary": {
    "700": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.101, 0.419, 0.290],
        "hex": "#1A6B4A"
      },
      "$description": "Main primary green."
    }
  }
}
```

- **Colour** — `{ "colorSpace": "srgb", "components": [r, g, b], "hex": "#RRGGBB" }`.
  The `hex` is authoritative; `components` must round (× 255) to the same bytes
  or the build fails. For a translucent colour add `"alpha"` (0..1) and an
  8-digit `"hex"` (`#RRGGBBAA`); the two must agree. Author colours as hex with
  the helper below.

- **Dimension** — `{ "value": 16, "unit": "px" }` (Forma authors px).
- **Duration** — `{ "value": 220, "unit": "ms" }` (`ms` or `s`, never negative).
- **Shadow** — `{ "color": <colour>, "offsetX": <dim>, "offsetY": <dim>,
  "blur": <dim>, "spread": <dim> }`, or an **array** of those objects for a
  multi-layer shadow (painted back-to-front). `blur` is never negative; `spread`
  may be. The `color`'s authored alpha round-trips exactly (see the colour note
  above). Used by elevation (see [Elevation & motion](#elevation--motion)).
- **CubicBezier** — `[x1, y1, x2, y2]`, the four control-point numbers of an
  easing curve, with the x coordinates (`x1`, `x2`) within `0..1`. Emitted as a
  Flutter `Cubic`.
- **Alias** — a string `"{group.token}"` referencing another token's `$value`,
  e.g. `"$value": "{plantao_facil.primary.700}"`. An alias in a `primitives.json`
  (or a core scale) may only reference a token **in its own class**; crossing
  into another brand is rejected (a brand must not depend on another brand). The
  same rule holds for a **semantic slot's alias and a `com.forma.mix`
  operand**: a brand's mode files may reference only that brand's own tokens (or
  a brand-agnostic core scale), never another brand's. An alias's resolved
  `$type` must match the token it points at.

Generate a colour value from a hex string:

```sh
dart run tools/forma_tokens/bin/forma_tokens.dart hex '#1A6B4A'
```

### Supported subset of the spec

Forma implements a deliberate subset of DTCG `2025.10`. These are supported:
`$value`, `$type` (on a token or inherited from a group), `$description`,
`$extensions`, `$deprecated`, and `"{group.token}"` aliases. Colour, dimension
(px), duration (ms/s), `fontWeight` (a number 1..1000), the `shadow` composite
and `cubicBezier` are the supported `$type`s.

The following spec features are **not** implemented and are rejected with an
explicit error rather than silently ignored (change the JSON to avoid them):

- JSON Pointer `$ref` references (§6.6.2) — use a `"{group.token}"` alias.
- `$root` group tokens (§6.2).
- `$extends` group extension (§6.4).

## Forma `$extensions`

Two custom `$extensions` keys drive generation:

- `com.forma.dartName` (on a token) — overrides the member name the generator
  would otherwise derive from the token path. Only use it when no reasonable
  structure reproduces an existing name.
- `com.forma.mix` (on a semantic slot) — marks the slot as a two-colour mix,
  emitted as `Color.lerp(a, b, t)` for a derived interaction step (e.g. a hover
  that sits between a rest and a pressed step with no ramp token of its own):

  ```jsonc
  "primaryHover": {
    // The hand-written $value MUST equal lerp(a, b, t); the build fails if it
    // drifts, and this value is what contrast and tokens.resolved.json use.
    "$value": { "colorSpace": "srgb", "components": [0.62, 0.29, 0.2], "hex": "#9E4A33" },
    "$extensions": {
      "com.forma.mix": {
        "a": "{gestalar.terracotta.600}",
        "b": "{gestalar.terracotta.700}",
        "t": 0.5
      }
    }
  }
  ```

  `a`, `b` and `t` are all required: `a` and `b` are `"{…}"` aliases to the two
  operand colours (the brand's own tokens, or a core token — never another
  brand's), and `t` is a number in `0..1`. The build fails on a missing,
  mistyped or out-of-range value rather than guessing a default. The computed
  `lerp` reproduces Flutter's `Color.lerp` byte-for-byte, so the hand-written
  `$value` must equal what the app renders (it can differ by one unit from a
  naive 8-bit midpoint).

  A slot's `$description` is emitted as `//` comments above its argument in the
  generated holder, so the reasoning for a derived value lives next to it.

## Layout

```
tokens/
  contract/forma_contract.json   # the v4 FormaColors contract (groups), the
                                 #   legacy->v4 mapping, and contrast pairs
  contract/forma_typography_contract.json  # the v4 FormaTypeScale roles and
                                 #   their legacy FormaTypographyExtension slots
  contract/forma_shape_contract.json  # the v4 FormaShape/FormaDensity slots and
                                 #   their legacy FormaShapeExtension fields
  core/                          # brand-agnostic scales → forma_foundation
    manifest.json
    spacing.json  radius.json  durations.json
    elevation.json  motion.json  # shared elevation & motion defaults
    components.json              # shared component-token defaults
  brands/<brand>/                # one folder per brand
    manifest.json                # Dart class names, target paths, modes
    primitives.json              # the brand colour palette
    modes/<mode>.json            # slot → primitive mapping, per theme mode
    typography.json              # the brand's font families + 18 type roles
    shape.json                   # the brand's corner radii + control density
    effects.json                 # OPTIONAL elevation/motion overrides
    components.json              # OPTIONAL component-token overrides
  tokens.resolved.json           # GENERATED: every token fully resolved + alias chain
```

Dart member names fall out of the token **path** (camelCase join of the
segments below the namespace root): `primary.700` → `primary700`,
`bg.surfaceElevated` → `bgSurfaceElevated`. Structure the JSON so the names you
want fall out of that rule; only use a `$extensions["com.forma.dartName"]`
override when no reasonable structure reproduces an existing name. A path that
would yield a Dart reserved word (`default`) or an illegal identifier (`2xl`),
or two tokens that would collide on one member name, fail the build.

## How to change a token

1. Edit the JSON under `tokens/`.
2. `melos run tokens:build` — regenerates the committed Dart + resolved JSON.
3. Review the diff (and, for a colour, the catalog goldens) and commit both the
   JSON and the generated files together.

## How to add a token

- **A core scale value** → add it to `core/<scale>.json`. It appears on the
  matching class (`FormaSpacing`, `FormaRadius`, `FormaDurations`).
- **A brand colour primitive** → add it to `brands/<brand>/primitives.json`.
- **A brand type role / font** → edit `brands/<brand>/typography.json` (see
  [Typography](#typography) below).

- **A brand shape radius or density value** → edit `brands/<brand>/shape.json`
  (see [Shape & density](#shape--density) below).
- **A shared elevation/motion default, or a brand override** → edit
  `core/elevation.json` / `core/motion.json`, or `brands/<brand>/effects.json`
  (see [Elevation & motion](#elevation--motion) below).
- **A component-token default, or a brand override** → edit
  `core/components.json`, or `brands/<brand>/components.json` (see
  [Component tokens](#component-tokens) below).
- **A brand semantic mapping** → add/point a token in
  `brands/<brand>/modes/<mode>.json`. A mode is authored once in the v4 groups
  (`bg`, `surface`, `text`, `border`, `icon`, `brand`, `secondary`, `accent`,
  `feedback`), plus the legacy-only `urgencySurface`. Every v4 token must be
  filled; unknown tokens are rejected. The legacy `FormaThemeExtension` holder
  is generated from these values through the mapping in the contract — do not
  author it separately.

## Contract & contrast

`contract/forma_contract.json` is the v4 colour contract. It has three parts:

- `root` + `groups` — the `FormaColors` contract: one group per field (`bg`,
  `surface`, `text`, `border`, `icon`, `brand`, `secondary`, `accent`) with its
  tokens, plus `feedback` (each token a `solid`/`soft`/`onSoft` tone). Every
  token carries a one-line `description` that becomes its dartdoc. The generator
  turns this into `FormaColors` and one class per group in `forma_foundation`,
  and a `<Prefix>SemanticColors` holder per brand. Each brand × mode must fill
  every token; an unknown token is rejected.
- `legacy` — maps every legacy `FormaThemeExtension` slot to the v4 token that
  replaces it (or declares it `{"legacyOnly": true}`, as `urgencySurface` is).
  The mapping must be **total** over the 31 legacy slots and **one-to-one** (no
  two slots on the same v4 token); the legacy `<Prefix>LegacyColors` holder is
  generated from the v4 values through it, so a mode is authored once.
- `legacyFallbacks` — the reverse direction, for `context.forma`: a v4 token
  that no legacy slot maps to names a v4 token one *does* map to, so
  `FormaColors.fromLegacy` can fill it from a theme built on the legacy
  contract alone. Every v4 token must be exactly one of a mapping target or a
  `legacyFallback` key — never both, never neither — and a fallback must point
  at a mapping target directly (no chains). Example: `bg.subtle` →
  `bg.canvas`, `border.focus` → `brand.base`.
- `contrast` — the foreground/background **contrast pairs** every brand × mode
  must meet, named by v4 token (e.g. `text.onBrand-on-brand.base`).

A pair below its threshold fails the build unless the mode declares a waiver. A
waiver needs the pair id, the **measured** `ratio`, and a written `reason`:

```jsonc
// in a modes/<mode>.json file
"$extensions": {
  "com.forma.contrast-waivers": [
    { "pair": "text.onBrand-on-brand.base", "ratio": 2.78, "reason": "…" }
  ]
}
```

The build re-measures every waived pair and fails if the waiver is **stale**
(the pair now passes — remove the waiver) or if the recorded `ratio` has drifted
from the measured one by more than 0.01 (update it). A translucent foreground is
composited over its background before measuring; a translucent background is
rejected.

## Typography

Typography is defined once, like colours. The roles live in
`contract/forma_typography_contract.json`; each brand authors those roles in
`brands/<brand>/typography.json`. The pipeline generates:

- `FormaTypeScale` (in `forma_foundation`) — one `TextStyle` field per role,
  with `copyWith`, `lerp`, `==`, and `FormaTypeScale.fromLegacy` /`toLegacy`
  bridging the legacy `FormaTypographyExtension`. Read it from a widget with
  `context.forma.typography` (e.g. `context.forma.typography.bodyMd`).
- `<Prefix>TypeScale` per brand (e.g. `PfTypeScale`) — the brand's `scale`,
  each `TextStyle` resolved from the fonts bundled in that brand's package.

### The contract

`contract/forma_typography_contract.json` lists the 18 roles, in order, each
with a `name` (the `FormaTypeScale` field, e.g. `bodyMd`), the `legacy`
`FormaTypographyExtension` slot it maps to one-to-one (e.g. `body14`), and a
one-line `description` (emitted as dartdoc). The mapping must be **total** over
the 18 legacy slots and **one-to-one** — the legacy extension is projected from
the scale through it, so a role is defined once.

### A brand's `typography.json`

Two groups:

- `families` (`$type: fontFamily`) — the brand's typeface names, each a plain
  string `$value` (e.g. `"inter": { "$value": "Inter" }`). The family must be
  bundled by the brand package (declared under `flutter: fonts:` in its
  pubspec, with the OFL licence alongside the `.ttf`). A family may opt into a
  variable-font weight axis (`com.forma.weightAxis`) and into a package-scoped
  family (`com.forma.packageScoped`) — see the options below.
- `roles` (`$type: typography`) — one DTCG `typography` composite per role,
  with `fontFamily` (a `"{families.<name>}"` alias), `fontSize`, `fontWeight`,
  and optional `letterSpacing` (px) and `lineHeight` (a number — see below).

```jsonc
"bodyMd": {
  "$value": {
    "fontFamily": "{families.inter}",
    "fontSize": { "value": 14, "unit": "px" },
    "fontWeight": 400
  }
}
```

The tool validates every role is present, no unknown role, every referenced
family is declared (and bundled under `flutter: fonts:` in the brand's pubspec,
with its asset present on disk), weights are a multiple of 100 within 100..900,
and sizes are positive — naming the file and token on the first problem.

By default each generated `TextStyle` names its family as the fully-resolved
`packages/<brand package>/<Family>` string, with **no** `package:` argument —
exactly the string Flutter's `TextStyle` constructor computes from a
`fontFamily` + `package` pair, so rendering is identical. Emitting it this way
means a later `copyWith(fontFamily:)` or a merged `TextStyle(fontFamily:)`
replaces the family cleanly, instead of a stored package re-prefixing the new
family into a path that does not exist (`packages/<brand>/monospace`). A family
that opts into `com.forma.packageScoped` is emitted with a separate `package:`
argument instead — see the options below.

**`lineHeight`: a DTCG number, with an exact px escape hatch.** DTCG 2025.10's
typography `lineHeight` is a unitless number (a multiple of the font size), so
that is what `$value.lineHeight` holds (keeping the files valid for other DTCG
tools and a future Figma Variables sync). When you need a specific px line box
height *and* bit-exact output, add the authored px to the token's
`$extensions["com.forma.lineHeightPx"]`; the generator then emits
`height: <px> / <fontSize>` (bit-identical to a hand-written division, e.g.
Gestalar's `44 / 40`) and **fails** if `$value.lineHeight` is not the same
double as `px / fontSize`, printing the expected number so you can paste it.
Without the extension, the generator emits the multiple as written. Omit
`lineHeight` entirely for a role with no line height (the three Inter brands do).
`letterSpacing` stays a px dimension (logical-pixel tracking), used directly and
optional.

```jsonc
"display": {
  "$value": {
    "fontFamily": "{families.fraunces}",
    "fontSize": { "value": 40, "unit": "px" },
    "fontWeight": 600,
    "lineHeight": 1.1,
    "letterSpacing": { "value": -0.4, "unit": "px" }
  },
  "$extensions": { "com.forma.lineHeightPx": 44 }
}
```

**Options that keep a brand's 3.x rendering (`com.forma.weightAxis`,
`com.forma.packageScoped`).** Both are per-family opt-ins set in
`$extensions` on a `fontFamily` primitive, same shape and strictness: a
non-bool value, the key on a level where it has no effect (a role token, or the
`families` group), and any misspelt `com.forma.*` key are each a `TokenError`
naming the file and token. Both default **off** — leave them off for a new
brand, and turn one on only to reproduce how an existing brand rendered before
the token migration. Each has a trap.

- `com.forma.weightAxis: true` emits a `wght` `FontVariation` next to
  `fontWeight` in every style that uses the family, so the weight renders even
  where a platform does not map `fontWeight` onto the axis (Gestalar's Fraunces
  + DM Sans do this). **The trap:** an explicit `wght` axis value pins the
  variable axis, so a `copyWith(fontWeight:)` or raw `TextStyle(fontWeight:)`
  override does not *move* the weight the glyph is drawn at — but it is not
  inert. A requested weight `>= w600` still makes the engine synthesise bold on
  top of the pinned axis, so overriding `fontWeight` to a semibold-or-heavier
  value changes pixels (verified with a pixel-buffer render: on a wght-400
  pinned base, w400 and w500 are identical, w600 and w700 are identical, and the
  two pairs differ). Leave it off (as Inter does) when components or app code
  set `fontWeight` on top of a theme style and must control the rendered weight.
- `com.forma.packageScoped: true` emits the style as
  `fontFamily: '<Family>', package: '<brand package>'` instead of the resolved
  `packages/<brand package>/<Family>` name (Gestalar's two families do this to
  keep their 3.x behaviour). **The trap:** the stored package re-prefixes any
  family named later on top of the style, so a bare family set through
  `copyWith(fontFamily:)` or a `TextStyle` merge resolves *inside* the brand
  package — `monospace` becomes `packages/<brand package>/monospace`, and an
  app's own font does not resolve. Leave it off (as the three Inter brands do)
  when app code sets a bare family on top of a theme style.

### How to add a role or change a brand's scale

- **Add a role:** add it to `contract/forma_typography_contract.json` (name +
  legacy slot + description), add a matching slot to
  `FormaTypographyExtension` (hand-written), add the role to **every** brand's
  `typography.json`, then `melos run tokens:build`. A new role arrives in a
  minor version; apps start from a brand's scale and use `copyWith`.
- **Change a brand's scale:** edit that brand's `typography.json` and run
  `melos run tokens:build`; review the diff and the catalog goldens.

## Shape & density

Shape and density are defined once, like colours and typography, and generated
into two v4 contracts carried by `FormaThemeData`:

- `FormaShape` (in `forma_foundation`) — corner radii by role
  (`button`, `input`, `card`, `chip`, `dialog`). Read it from a widget with
  `context.forma.shape`.
- `FormaDensity` (in `forma_foundation`) — `mode` (a `FormaDensityMode`:
  `comfortable` or `compact`), the control sizes (`buttonHeight`,
  `buttonHeightSm`, `inputHeight`, `minTouchTarget`) and `fullWidthButtons`.
  Read it with `context.forma.density`. `FormaDensity.visualDensity` derives a
  Material `VisualDensity` from `mode`.

Both bridge the legacy `FormaShapeExtension` with `fromLegacy` and `toLegacy`:
`FormaShape.fromLegacy` / `FormaDensity.fromLegacy` read each contract's own
fields from the legacy extension, and `FormaShape.toLegacy(density)` projects
the pair back onto the single legacy extension (`buttonRadius`,
`expandButtons` ↔ `fullWidthButtons`, `visualDensity` ↔ `mode`, …). Each brand
gets a generated `<Prefix>Shape` holder with `shape` and `density` constants.

### The contract

`contract/forma_shape_contract.json` names the slots and the legacy
`FormaShapeExtension` field each maps to one-to-one. It has a `shape` section
(the radii) and a `density` section (the `sizes`, the `mode` and the
`fullWidthButtons` flag). The mapping must be **total** over the 11
`FormaShapeExtension` fields and one-to-one. The `mode` section also declares
the `FormaDensityMode` enum (its name, each value and the `VisualDensity`
constant it maps to, and the `default` used by `fromLegacy`); each value needs
a distinct `VisualDensity` so the reverse mapping is unambiguous. The
`fromLegacy` bridge is lossy for a `VisualDensity` the contract does not name:
it collapses to the `default` mode, so a legacy density outside the contract's
modes does not survive a `fromLegacy`/`toLegacy` round-trip.

### A brand's `shape.json`

Two groups:

- `radii` (`$type: dimension`) — one DTCG `dimension` (px) per radius role.
  Alias a `tokens/core/radius.json` primitive (e.g. `"{radius.card}"`) only
  when the brand means to follow the core scale, so that a change to the
  primitive should change the brand too. A value that merely happens to equal
  a primitive is authored as a literal (Gestalar and SpoolIQ have their own
  radius scales and use literals throughout).
- `density` — the control sizes as DTCG `dimension` (px) tokens, plus two
  **Forma-specific** values that are not DTCG types: `mode` (a bare string that
  must be one of the contract's `FormaDensityMode` values) and
  `fullWidthButtons` (a bare JSON boolean). The tool validates both against the
  contract, so an invalid mode or a non-bool flag fails the build naming the
  file and token.

Every radius and density size must resolve to a `dimension`: a token (or its
group) that declares a `$type` other than `dimension` fails the build. A
control size (`buttonHeight`, `buttonHeightSm`, `inputHeight`,
`minTouchTarget`) must be greater than zero; a radius may be zero (a square
corner); a negative value is rejected everywhere.

```jsonc
{
  "radii": {
    "$type": "dimension",
    "button": { "$value": "{radius.button}" },
    "chip": { "$value": { "value": 999, "unit": "px" } }
    // input, card, dialog …
  },
  "density": {
    "mode": "comfortable",
    "fullWidthButtons": true,
    "buttonHeight": { "$value": { "value": 56, "unit": "px" } }
    // buttonHeightSm, inputHeight, minTouchTarget …
  }
}
```

The tool rejects a missing slot, an unknown slot, a non-px unit, a negative
size, an invalid `mode`, a non-bool `fullWidthButtons`, and any `com.forma.*`
extension (shape.json reads none) — each a `TokenError` naming the file and
token. `mode` and `fullWidthButtons` are independent tokens: the tool never
derives one from the other, even though every brand pairs them today.

### How to change a brand's shape or density

Edit that brand's `shape.json` and run `melos run tokens:build`; review the
diff and the catalog goldens.

## Elevation & motion

Elevation and motion are defined once, like colours, typography and shape, and
generated into two v4 contracts carried by `FormaThemeData`:

- `FormaElevation` (in `forma_foundation`) — shadow sets by level (`level1`,
  `level2`, `level3`), each a `List<BoxShadow>`. Level 0 is "no shadow" and has
  no token. Read it from a widget with `context.forma.elevation`.
- `FormaMotion` (in `forma_foundation`) — transition durations (`instant`,
  `fast`, `base`, `slow`) and easing curves (`standard`, `decelerate`, `inOut`,
  each a `Cubic`). Read it with `context.forma.motion`.

There is **no** legacy `forma_foundation` extension for elevation or motion, so
unlike shape there is no `fromLegacy`/`toLegacy` bridge. Instead there are
shared **core defaults** and a per-brand **override**.

### The contract

`contract/forma_effects_contract.json` names the `FormaElevation` levels, the
`FormaMotion` durations and easing curves (each with the dartdoc emitted on the
field), and the class names / output paths. The generator turns it into the
`FormaElevation` and `FormaMotion` classes and a `FormaEffectsDefaults`
core-defaults holder in `forma_foundation`.

### The shared core defaults

`core/elevation.json` and `core/motion.json` author the values every brand
inherits unless it overrides them, and the fallback the theme engine uses when
a theme passes no elevation/motion. `core/elevation.json` is a `shadow` group
(`level1`/`level2`/`level3`); `core/motion.json` has a `duration` group
(`instant`/`fast`/`base`/`slow`, aliasing the `FormaDurations` primitives where
the role is that primitive) and a `cubicBezier` group (`standard`/`decelerate`/
`inOut`). These feed both `FormaEffectsDefaults` and every brand that does not
override them.

### A brand's override

`brands/<brand>/effects.json` is **optional**. A brand with no file inherits the
core defaults for every slot. A brand with one may author or override any slot
and omit the rest (the omitted slots fall back to the core) — it mirrors the
core structure:

```jsonc
{
  "elevation": {
    "$type": "shadow",
    "level1": { "$value": [ { "color": …, "offsetX": …, "offsetY": …,
                             "blur": …, "spread": … } ] }
    // level2, level3 …
  },
  "motion": {
    "durations": { "$type": "duration", "fast": { "$value": … } /* … */ }
    // "easing" omitted → the core curves are inherited
  }
}
```

Gestalar overrides elevation and the motion durations (its two-layer ink
shadows and 120/200/320/480 timings) and inherits the core easing curves;
Plantão Fácil, Dominus and SpoolIQ author no `effects.json` and inherit
everything. The `source` and the file must agree: a manifest that declares an
`effects` `source` which does not exist, and an `effects.json` left in a brand
directory while the manifest declares none, are both a `TokenError` (so a brand
never silently falls back to the core defaults when it looks authored). Shadow
colours preserve their authored alpha exactly: a fractional opacity such as
Gestalar's `0.06` emits `Color.fromRGBO(…, 0.06)`, while a byte-exact one emits
`Color(0x…)`. The tool rejects an unknown group or slot (validated on the full
path, so a misspelt `elevaton` is caught), a known slot that carries no
`$value` (which would silently inherit the core), a slot with the wrong
`$type`, a malformed shadow (missing field, unknown or `$`-prefixed property,
non-colour colour, non-px dimension, negative blur, empty array), a
`cubicBezier` that is not four numbers or whose x coordinates leave `0..1`, a
duration with a bad unit or a negative value, any non-finite number, an alias to
a token of the wrong type or into another brand, and any `com.forma.*` extension
(effects files read none) — each a `TokenError` naming the file and token. A
duration that aliases a `FormaDurations` primitive emits a reference to it; one
that aliases another effects slot emits the resolved literal.

### How to change a brand's elevation or motion

Edit (or add) that brand's `effects.json`, or the shared `core/elevation.json`
/`core/motion.json`, then run `melos run tokens:build`; review the diff and the
catalog goldens.

## Component tokens

Component tokens are the third tier: a design decision a `forma_ui` component
would otherwise hard-code, moved into the theme. Defined once, like colours,
and generated into a `FormaComponents` aggregate carried by `FormaThemeData`:

- `FormaComponents` (in `forma_foundation`) — one field per component, each a
  small token class (`FormaBadgeTokens`, `FormaAvatarTokens`,
  `FormaModeToggleTokens`). Read it from a widget with
  `context.forma.components` (e.g. `context.forma.components.badge.labelWeight`).

There is **no** legacy extension for component tokens, so — like elevation and
motion — there is no `fromLegacy`/`toLegacy` bridge: there are shared **core
defaults** and a per-brand **override**.

### The contract

`contract/forma_components_contract.json` names the aggregate class, the
`FormaComponentDefaults` core-defaults holder and output paths, and the
components — each with its aggregate `field`, its token `class` and its `slots`
(a `name`, a `type` and a `description`, the description emitted as the field's
dartdoc). Adding a component or a slot is a contract-plus-`core/components.json`
change only; the emitter and pipeline are driven entirely by the contract and
the slot-type table (`componentSlotKinds` in
`tools/forma_tokens/lib/src/components_contract.dart`).

**Slot types.** A slot `type` is one of four, each described once in the
`componentSlotKinds` table (its Dart type, the literal it emits, how two values
interpolate in `lerp`, and the imports it needs):

| `type` | Dart type | authored `$value` |
|--------|-----------|-------------------|
| `fontWeight` | `FontWeight` | a DTCG number; at emit it must be one of the nine canonical weights 100..900 |
| `dimension` | `double` | a px dimension (finite, non-negative) |
| `color` | `Color` | a DTCG colour value |
| `duration` | `Duration` | a DTCG duration (ms/s) |

A `type` outside that table is a `TokenError` at parse time — the contract, the
pipeline and the emitter all read the table, so an unsupported type can never
silently become a `FontWeight`. **Adding a slot type** is one new entry in
`componentSlotKinds` (the four fields above); its value parser and literal
emitter already exist in the tool for every DTCG type, and the
contract/pipeline/emitter switches pick it up automatically. The real contract
uses only `fontWeight` and `dimension`; `color`/`duration` are exercised by a
fixture pipeline test.

**A pinned `wght` axis vs. a `fontWeight` token (the Gestalar trap).** Under a
brand whose fonts pin the `wght` variation axis (Gestalar — see
[`com.forma.weightAxis`](#typography)), a `fontWeight` a component sets does NOT
move that axis — but it is not cosmetic: a requested weight `>= w600` still
makes the text engine synthesise bold on top of the pinned axis. So a
component-weight token carries the weight the widget actually renders, and is
applied as a plain `fontWeight`, never as a pinned `wght` `FontVariation`.
Phase 2c-3 got this backwards and shipped Gestalar overrides (badge/avatar 400,
selected mode-toggle 500) on the premise that the field was ignored; a
pixel-buffer render disproved it — on a wght-400 pinned base, w400 and w500 are
identical, w600 and w700 are identical, and the two pairs differ — so the
overrides were removed and Gestalar inherits the core defaults (w600/w700/w700).
(The mode toggle sets explicit theme styles, so its token is
context-independent.)

### The shared core defaults

`core/components.json` authors the value every brand inherits unless it
overrides it — each the value the matching component hard-codes today, so a
later migration onto `context.forma.components` is behaviour-identical for a
brand that does not override the slot. It mirrors the contract's structure: one
group per component field, one token per slot, each carrying its `$type` and
`$value`.

### A brand's override

`brands/<brand>/components.json` is **optional** and declared in the brand
manifest (`components.source`), exactly like `effects.json`. A brand with no
file inherits the core defaults for every slot; a brand with one authors only
the slots that differ and omits the rest. No brand currently ships one — every
brand inherits the core defaults. (Gestalar briefly did, but the overrides were
removed once a render proved they changed its pixels; see the trap above.) A
slot may alias a token (resolved to a reference, with the
owning class's import derived from the token's owner file); a brand may alias
only its own and core tokens, never another brand's. The tool rejects an
unknown component or slot (validated on the full path), a slot with no
`$value`, the wrong `$type`, a fontWeight outside 1..1000 or non-integer (and,
at emit, a non-canonical weight), a non-finite or negative dimension, a
declared source that does not exist, a `components.json` present while the
manifest declares none, and any `com.forma.*` extension — each a `TokenError`
naming the file and token.

### How to change a brand's component tokens

Edit (or add) that brand's `components.json`, or the shared
`core/components.json`, then run `melos run tokens:build`; review the diff and
the catalog goldens.

## Commands

| Command | What it does |
|---------|--------------|
| `melos run tokens:build` | Regenerate the committed Dart + `tokens.resolved.json`. |
| `melos run tokens:check` | Fail (non-zero) if any generated file is stale or orphaned. Runs in CI. |
| `dart run tools/forma_tokens/bin/forma_tokens.dart hex '#RRGGBB'` | Print the DTCG colour value for a hex. |

[Design Tokens Community Group]: https://www.designtokens.org/
[dtcg]: https://www.designtokens.org/tr/2025.10/format/
