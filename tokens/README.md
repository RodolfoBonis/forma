# Forma design tokens

This directory is the **single source of truth** for Forma's design tokens.
The JSON here is authored by hand; the Dart under `packages/**/lib/**/*.g.dart`
and `tokens/tokens.resolved.json` are **generated** from it by the
`tools/forma_tokens` CLI and committed to the repo.

> Never edit a generated file (`*.g.dart`, `tokens.resolved.json`) by hand.
> Change the JSON here and run `melos run tokens:build`.

## Format

Tokens are written in the [Design Tokens Community Group] format
(Design Tokens Format Module, the `2025.10` draft at
`designtokens.org/TR/2025.10/`). A token is an object with a `$value` and
usually inherits its `$type` from an enclosing group:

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
  or the build fails. Author colours as hex with the helper below.
- **Dimension** — `{ "value": 16, "unit": "px" }` (Forma authors px).
- **Duration** — `{ "value": 220, "unit": "ms" }`.
- **Alias** — a string `"{group.token}"` referencing another token's `$value`,
  e.g. `"$value": "{plantao_facil.primary.700}"`.

Generate a colour value from a hex string:

```sh
dart run tools/forma_tokens/bin/forma_tokens.dart hex '#1A6B4A'
```

## Layout

```
tokens/
  contract/forma_contract.json   # the FormaThemeExtension slot contract + contrast pairs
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
override when no reasonable structure reproduces an existing name.

## How to change a token

1. Edit the JSON under `tokens/`.
2. `melos run tokens:build` — regenerates the committed Dart + resolved JSON.
3. Review the diff (and, for a colour, the catalog goldens) and commit both the
   JSON and the generated files together.

## How to add a token

- **A core scale value** → add it to `core/<scale>.json`. It appears on the
  matching class (`FormaSpacing`, `FormaRadius`, `FormaDurations`).
- **A brand colour primitive** → add it to `brands/<brand>/primitives.json`.
- **A brand semantic mapping** → add/point a slot in
  `brands/<brand>/modes/<mode>.json`. Every required contract slot must be
  filled; unknown slots are rejected.

## Contract & contrast

`contract/forma_contract.json` lists the semantic slots (which are required)
and the foreground/background **contrast pairs** every brand × mode must meet.
A pair below its threshold fails the build unless the mode declares a waiver:

```jsonc
// in a modes/<mode>.json file
"$extensions": {
  "com.forma.contrast-waivers": [
    { "pair": "onPrimary-on-primaryColor", "ratio": 2.78, "reason": "…" }
  ]
}
```

## Commands

| Command | What it does |
|---------|--------------|
| `melos run tokens:build` | Regenerate the committed Dart + `tokens.resolved.json`. |
| `melos run tokens:check` | Fail (non-zero) if any generated file is stale. Runs in CI. |
| `dart run tools/forma_tokens/bin/forma_tokens.dart hex '#RRGGBB'` | Print the DTCG colour value for a hex. |

[Design Tokens Community Group]: https://www.designtokens.org/
