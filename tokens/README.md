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
- **Duration** — `{ "value": 220, "unit": "ms" }`.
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
(px) and duration (ms/s) are the only `$type`s.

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
  core/                          # brand-agnostic scales → forma_foundation
    manifest.json
    spacing.json  radius.json  durations.json
  brands/<brand>/                # one folder per brand
    manifest.json                # Dart class names, target paths, modes
    primitives.json              # the brand colour palette
    modes/<mode>.json            # slot → primitive mapping, per theme mode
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

## Commands

| Command | What it does |
|---------|--------------|
| `melos run tokens:build` | Regenerate the committed Dart + `tokens.resolved.json`. |
| `melos run tokens:check` | Fail (non-zero) if any generated file is stale or orphaned. Runs in CI. |
| `dart run tools/forma_tokens/bin/forma_tokens.dart hex '#RRGGBB'` | Print the DTCG colour value for a hex. |

[Design Tokens Community Group]: https://www.designtokens.org/
[dtcg]: https://www.designtokens.org/tr/2025.10/format/
