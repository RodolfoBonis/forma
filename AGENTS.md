# Forma — guide for AI agents and contributors

Forma is a multi-brand Flutter design system. One shared core, one package per
brand, and a catalog app. This file is for anyone (human or agent) changing
this repository. If you are *using* Forma inside an app, read the package
READMEs instead.

Stack: Flutter 3.50+ / Dart 3.14+, pub workspace + melos. Material comes from
`package:material_ui/material_ui.dart`. Never import
`package:flutter/material.dart`; it is deprecated in this SDK.

## Layout

```
packages/core/      brand-agnostic layers
  forma_foundation  tokens, theme engine, theme contracts (ThemeExtensions)
  forma_icons       semantic icon keys + registry for brand SVG overrides
  forma_ui          UI components
  forma_testing     shared test harness (fake theme, pump helpers, goldens)
  forma_core        compatibility facade that re-exports foundation + ui;
                    new code depends on the specific layers instead
packages/brands/    one package per brand (forma_theme_<brand>)
apps/forma_gallery  the catalog: every component and token, per brand
tokens/             DTCG JSON — the single source of truth for design tokens
tools/forma_tokens  pure-Dart CLI that generates Dart from tokens/ (never shipped)
scripts/            release and scaffolding helpers
```

Dependencies as they stand, never reversed and never sideways:

```
forma_foundation ← forma_icons ← forma_ui
forma_foundation ← forma_theme_<brand>
forma_foundation ← forma_testing
forma_gallery depends on all of the above
```

- `forma_ui` must not know any brand.
- A brand package must not depend on another brand package. Today brand
  packages depend only on `forma_foundation`.
- `forma_testing` depends only on `forma_foundation`, and `forma_foundation`
  must never depend on it, not even as a dev dependency.
- `tools/forma_tokens` is a build-time tool. No Forma package depends on it at
  runtime, and it is never published.

## Tokens are generated — never hand-edit the Dart

Design tokens live once as DTCG JSON under `tokens/`. The committed Dart
(`*.g.dart`) and `tokens/tokens.resolved.json` are **generated** from it by
`tools/forma_tokens` and committed to the repo.

- Do not edit a generated file (`*.g.dart`, `tokens.resolved.json`) by hand.
  Every one carries a `GENERATED … do not edit` header.
- Change the JSON under `tokens/`, then run `melos run tokens:build`, and
  commit the JSON and the regenerated files together.
- `melos run tokens:check` fails if any generated file is stale; it runs in CI.
- The old token file paths still work: each stays put and re-exports its
  `*.g.dart` (e.g. `tokens/pf_colors.dart` → `export 'pf_colors.g.dart';`), so
  `PfColors`, `FormaSpacing`, etc. keep their class names, members and import
  paths.
- See `tokens/README.md` for the format, the layout and how to add a token.

## Where a change goes

| You are adding | Where |
|----------------|-------|
| a token value (spacing/radius/duration, a brand colour, a brand semantic mapping) | the JSON under `tokens/`, then `melos run tokens:build` |
| a theme contract slot, a theme-engine change | `forma_foundation` (the contract class itself is still hand-written) |
| a semantic icon key | `forma_icons` |
| a component any brand could use | `forma_ui` |
| brand fonts, brand-only tokens not yet in the pipeline | `forma_theme_<brand>` |
| a widget only one product needs | the owning app's repository, not Forma (see `handoff/`) |

A component that two or more brands need is generalised and moved to
`forma_ui`.

## Rules for component code (`forma_ui`)

- Colours come from the theme contract, never from a literal. No `Color(0x…)`
  and no `Colors.*` (except `Colors.transparent`). New code reads the grouped
  v4 contract via `context.forma.colors` (e.g. `context.forma.colors.text
  .primary`, `…feedback.danger.soft`); every `forma_ui` component reads it. The one
  domain-specific colour with no semantic slot — `forma_alert_banner`'s
  `urgency` surface — is a per-mode colour component token read via
  `context.forma.components.alertBanner.urgencySurface` (see the component-token
  rule below), not a semantic colour. Brand-coloured interactive TEXT (and its
  paired icon) — a selected tab/sidebar/pagination label, a ghost/text-button
  label, a dropdown-selected row — reads `context.forma.colors.text.interactive`,
  not `brand.base`: the fill colour is not always legible as text (SpoolIQ's
  coral, Dominus's wine), and the contract guarantees `text.interactive` is. Use
  `brand.base` only for fills, borders, focus rings, cursors, dots and
  indicators.
- Text styles come from the theme typography, never from a raw `fontSize`. New
  code reads the v4 role-named scale via `context.forma.typography` (e.g.
  `context.forma.typography.bodyMd`); every `forma_ui` component reads it. The
  legacy `FormaTypographyExtension` / `context.formaTypography` was removed in
  v4.
- Radii, control heights and density come from the theme, not from numbers in
  the widget. New code reads the v4 contracts via `context.forma.shape` (e.g.
  `context.forma.shape.button`) and `context.forma.density` (e.g.
  `context.forma.density.buttonHeight`, `…minTouchTarget`, `…mode`); every
  `forma_ui` component reads them; the legacy `FormaShapeExtension` /
  `context.formaShape` was removed in v4. A component whose
  "compact" branch means the dense/desktop layout reads
  `context.forma.density.mode` (`FormaDensityMode.compact`); one that means
  "buttons stretch to full width" reads `context.forma.density.fullWidthButtons`.
- Shadows and motion come from the theme, not from a literal `BoxShadow`,
  `Duration` or `Curve`. New code reads the v4 contracts via
  `context.forma.elevation` (e.g. `context.forma.elevation.level2`) and
  `context.forma.motion` (e.g. `context.forma.motion.base`,
  `context.forma.motion.standard`); existing components still use `FormaDurations`
  and hard-coded shadows/curves until they migrate.
- A per-component design decision a component would otherwise hard-code — a
  text weight or size the typography and shape contracts do not express, for
  instance — comes from the component-token contract, read via
  `context.forma.components` (e.g.
  `context.forma.components.badge.labelWeight`). Add the slot to
  `tokens/contract/forma_components_contract.json` and its core default (what
  the widget hard-codes today) to `tokens/core/components.json`; a brand
  overrides only what differs in `tokens/brands/<brand>/components.json`. A
  `color` slot is **per mode**: its core default may alias a v4 semantic colour
  (e.g. `alertBanner.urgencySurface` aliases `feedback.danger.soft`), so the
  core defaults are produced by `FormaComponentDefaults.resolve(colors)` and
  each brand holder exposes one `FormaComponents` per mode
  (`<Prefix>Components.light`/`.dark`), the theme passing its mode's. A brand
  may override a colour slot once (all modes) or per mode (`{"light": …,
  "dark": …}`); a non-colour slot (`fontWeight`/`dimension`) stays
  mode-independent. Apply a `fontWeight` token as a plain `fontWeight`,
  never as a pinned `wght` `FontVariation`: under a brand whose fonts pin the
  axis through `fontVariations` (Gestalar) a `fontWeight` does not move the
  axis, but a requested weight `>= w600` still synthesises bold — so the token
  must carry the weight the widget actually renders. The badge, avatar and mode
  toggle read `context.forma.components` (`labelSize`/`labelWeight`,
  `initialsWeight`, `labelWeight`/`selectedLabelWeight`) — no brand overrides
  the weight slots, so every brand gets the core defaults (badge w600 / 11 px,
  avatar w700, mode toggle w400 / w700). The `color` slots are where the
  foregrounds that sit on a brand/danger fill live (phase 3e): the primary and
  danger button labels (`button.primaryForeground`/`dangerForeground`), the
  selected mode-toggle label (`modeToggle.selectedLabelColor`), the checkmark
  (`checkbox.checkColor`) and the push-notification icon
  (`pushNotification.iconForeground`). Each core default aliases the semantic
  foreground (`text.onBrand`, `text.onDanger` or `icon.onBrand`), so SpoolIQ's
  dark-on-coral change flows through; Gestalar dark overrides all five to white
  (its on-brand foreground is warm ink, but those widgets rendered white before
  the tier and must stay byte-identical). The alert banner reads the
  `alertBanner` `urgencySurface` colour slot: SpoolIQ inherits the core
  `feedback.danger.soft` default; Plantão Fácil, Dominus and Gestalar override
  with their own per-mode tints. The goldens stay byte-identical for every brand
  that inherits or pins today's value.
- Spacing uses `FormaSpacing`.
- Icons use `FormaIcon(FormaIconKey.x)`, not `Icons.*`, so a brand can swap
  them.
- No user-facing string is hard-coded in a component. Take it as a parameter.
- Disabled is a state (`onPressed: null`), not a variant.
- Every public member has a dartdoc comment.
- Wrap interactive widgets in `Semantics` with a label.

Some existing components still break these rules. Do not copy those patterns
into new code; fix them when you touch the file.

## Adding a component

1. Create it under `packages/core/forma_ui/lib/src/components/<category>/` and
   export it from `lib/forma_ui.dart`.
2. Add a widget test under `test/components/`, using the helpers from
   `forma_testing`.
3. Add a story under `apps/forma_gallery/lib/stories/components/<category>/`
   and register it in `apps/forma_gallery/lib/gallery_catalog.dart`.
4. Generate its goldens (see below) and look at the images before committing.

## Commands

Run from the repository root.

| Command | What it does |
|---------|--------------|
| `melos bootstrap` | resolve the workspace; run after any pubspec change |
| `melos run ci` | format + analyze (`--fatal-infos`) + tests + `tokens:check`. Must pass before a PR |
| `melos run tokens:build` | regenerate the Dart token sources from `tokens/` |
| `melos run tokens:check` | fail if any generated token file is stale (no writes) |
| `melos run test:golden` | compare every story × brand theme against its golden, pixel for pixel |
| `melos run test:golden:update` | regenerate goldens after an intended visual change |
| `melos run gallery:dev` | run the catalog in Chrome |

The `tools/forma_tokens` package is pure Dart, so it analyzes with
`analyze:tools` (`dart analyze`) and tests with `test:tools` (`dart test`); the
Flutter-only `analyze`/`test` scripts skip it. `melos run ci` runs all of them.

## Goldens

Catalog stories are rendered under every brand theme and compared with a PNG
under `apps/forma_gallery/test/goldens/`. Stories that cannot be captured are
listed with their reason in `_skips` in
`apps/forma_gallery/test/catalog_golden_test.dart`.

- A refactor must leave the goldens untouched. If `test:golden` fails after a
  refactor, the refactor changed behaviour. The token migration is a refactor:
  it must leave every golden byte-identical.
- A green run does not prove nothing changed. Goldens capture each story with
  its default knob values, overlays closed, and no interaction, so hover,
  pressed, focused, open and error states are not covered. Keep widget tests
  for behaviour.
- For an intended visual change, run `test:golden:update`, open the changed
  images, and mention the change in the PR.
- Removing or renaming a story fails the run until you delete its old PNG.
- The comparison is exact, and only reproduces on the machine that generated
  the goldens: another Mac, including the CI runner, anti-aliases edges
  slightly differently. Do not regenerate goldens on another machine or OS
  just to make a run pass. `FORMA_GOLDEN_TOLERANCE_PERCENT` (CI sets `15`)
  accepts that share of a golden's content pixels (the ones that are not its
  background colour) plus 24 pixels. That makes CI a coarse check: it catches
  a story that renders blank or loses a sizeable part of its content, not a
  small change such as a border colour. Leave the variable unset locally.
- On a mismatch, the expected, actual and diff images are under
  `apps/forma_gallery/test/failures/`, mirroring the golden's path.
- Every brand bundles its own fonts (declared under `flutter: fonts:` in the
  brand pubspec), so nothing is fetched at runtime and the workspace no longer
  depends on `google_fonts`. The golden test loads those families from the
  app's `FontManifest.json` via `loadAppFonts`, so each theme renders in its
  real bundled fonts (there is no longer a test-only font copy).

## Git workflow

- Branch from `develop` (`feature/<name>`). Never push to `main`; only the
  release workflow updates it.
- Conventional Commits with the package as scope: `feat(ui): …`,
  `fix(foundation): …`. The squash-merge title drives the version bump of each
  package, so `feat!:` or `BREAKING CHANGE:` means a major bump.
- Do not edit versions or changelogs by hand; `melos version` does it in the
  release workflow.

## Direction: v4

The system is being re-architected. New work should move toward this, not away
from it:

- **Landed (phase 1):** tokens are defined once as DTCG JSON under `tokens/`
  and generated into Dart. Two tiers are generated today — primitives (brand
  colour palettes, core scales) and the semantic colour mapping — and they feed
  the **current** contracts (`FormaThemeExtension`). A contract file drives slot
  validation and a WCAG contrast check (with per-mode waivers).
- **Landed (phase 2a):** the v4 grouped colour contract. Each brand mode is now
  authored once in v4 groups (`bg`, `surface`, `text`, `border`, `icon`,
  `brand`, `secondary`, `accent`, `feedback`) under `tokens/`, and the pipeline
  generates both the new `FormaColors` contract (one class per group, in
  `forma_foundation`, plus a `<Prefix>SemanticColors` holder per brand) and the
  legacy `<Prefix>LegacyColors` (`FormaThemeExtension`) through a legacy→v4
  mapping in the contract file. The pipeline generates the `FormaColors`
  contract classes and each brand's `<Prefix>SemanticColors` holder; the
  `FormaThemeData` that carries the `FormaColors` is hand-written (not
  generated). Read it with `context.forma.colors`. A brand constructs a
  `FormaThemeData` with its `colors:` and runs it through the theme engine (see
  phase 2d), which registers it, so `context.forma` works for every Forma theme.
  Components read the legacy `FormaThemeExtension` until phase 3a migrated them
  to `context.forma.colors` (the legacy colour contract and `fromLegacy` were
  removed in 3b).
- **Landed (phase 2b):** typography named by role. Each brand authors its 18
  roles once in `tokens/brands/<brand>/typography.json` (DTCG `typography`
  composite tokens, with font families as `fontFamily` primitives); the
  pipeline generates the `FormaTypeScale` contract (in `forma_foundation`, with
  `fromLegacy`/`toLegacy` bridging `FormaTypographyExtension`) and a
  `<Prefix>TypeScale` holder per brand. `FormaThemeData` now carries the
  `typography`; read it with `context.forma.typography`. Every brand bundles its
  own fonts and nothing depends on `google_fonts`; `FormaTypographyExtension
  .fromFont` no longer fetches, and the static `FormaTypography` is deleted (v4
  deletes what it replaces — see the rule below). A font family opts into a
  `wght` `FontVariation` via `com.forma.weightAxis` on its `fontFamily` token
  (Gestalar's two families do, pinning the axis through `fontVariations` so a
  `fontWeight` override does not move it — though a requested weight `>= w600`
  still synthesises bold; Inter does not, so `fontWeight` maps straight to the
  weight), and into a separate `package:` argument via `com.forma.packageScoped`
  (Gestalar's two families do, so a bare family named on top of a style resolves
  inside the brand package; the Inter brands do not).
- **Landed (phase 2c-1):** shape and density as generated tokens. Each brand
  authors its corner radii and control density once in
  `tokens/brands/<brand>/shape.json` (DTCG `dimension` tokens — a radius
  aliases a core radius primitive only when the brand means to follow the core
  scale; a value that merely equals a primitive is a literal, so Gestalar and
  SpoolIQ use literals throughout while Plantão Fácil and Dominus alias — plus
  a Forma-specific `mode` string and `fullWidthButtons` bool); the pipeline
  generates the `FormaShape` and `FormaDensity` contracts and the
  `FormaDensityMode` enum (in `forma_foundation`, with `fromLegacy`/`toLegacy`
  bridging `FormaShapeExtension`: `expandButtons` ↔ `fullWidthButtons`,
  `visualDensity` ↔ `mode` — `fromLegacy` is lossy for a `VisualDensity`
  outside the contract's modes, which collapses to the default mode) and a
  `<Prefix>Shape` holder per brand carrying `shape` and `density`.
  `FormaThemeData` now carries `shape` and `density`; read them with
  `context.forma.shape` and `context.forma.density`. `mode` and
  `fullWidthButtons` are independent tokens (they coincide in every brand today,
  but components read `mode`, not `expandButtons`, since phase 3a). Phase 3a
  migrated components onto `context.forma.shape` / `context.forma.density`.
- **Landed (phase 2c-2):** elevation and motion as generated tokens. Two new v4
  contracts are generated from DTCG tokens and carried by `FormaThemeData`:
  `FormaElevation` (`level1`/`level2`/`level3`, each a `List<BoxShadow>`; level 0
  is "no shadow" and has no token) read via `context.forma.elevation`, and
  `FormaMotion` (durations `instant`/`fast`/`base`/`slow` and easing curves
  `standard`/`decelerate`/`inOut`, the latter emitted as `Cubic(...)`) read via
  `context.forma.motion`. There is no legacy foundation extension for either, so
  no `fromLegacy`/`toLegacy`: the shared defaults are authored once under
  `tokens/core/` (`elevation.json`, `motion.json`) and generated into
  `FormaElevation`/`FormaMotion` plus a `FormaEffectsDefaults` holder. A brand
  inherits those defaults for every slot and may override any slot in
  `tokens/brands/<brand>/effects.json` (Gestalar does: its two-layer ink shadows
  and 120/200/320/480 durations, inheriting the core easing). The tool gained
  the DTCG `shadow` and `cubicBezier` types; shadow colours preserve their
  authored alpha exactly (a fractional opacity emits `Color.fromRGBO`, a
  byte-exact one `Color(0x…)`). Each brand gets a generated `<Prefix>Effects`
  holder whose `elevation`/`motion` a brand passes into its `FormaThemeData`,
  falling back to `FormaEffectsDefaults` when a brand authors none. Gestalar's
  `GestalarElevation` and the `GestalarThemeExtension` motion defaults now come
  from the generated `GestalarEffects`. Components are not migrated yet; they
  still use `FormaDurations` and hard-coded shadows.
- **Landed (phase 2c-3):** the component-token tier. A component stops
  hard-coding a design decision and reads it from the theme. The contract
  `tokens/contract/forma_components_contract.json` names each component, its
  token class and its typed slots; `tokens/core/components.json` authors the
  core default (what the widget hard-codes today) and an optional
  `tokens/brands/<brand>/components.json` overrides per slot (declared in the
  brand manifest like `effects`; only Gestalar has one). Two DTCG slot types are
  supported: `fontWeight` (a number 1..1000, emitted as a Flutter `FontWeight`)
  and `dimension`. The pipeline generates the `FormaComponents` aggregate, one
  class per component (`FormaBadgeTokens`, `FormaAvatarTokens`,
  `FormaModeToggleTokens`) and the `FormaComponentDefaults` holder in
  `forma_foundation`, plus a `<Prefix>Components` holder per brand;
  `FormaThemeData` now carries `components`, read with
  `context.forma.components` (e.g. `context.forma.components.badge.labelWeight`).
  a brand passes its `<Prefix>Components.components` into its `FormaThemeData`
  (per-mode `.light`/`.dark` since 3b), falling back to `FormaComponentDefaults`
  when it authors none. The first three components' tokens are authored
  so that a component stops hard-coding a text weight or size. Each token's
  core default is what the component hard-codes today; brands may override a
  slot, but none does — Gestalar initially shipped overrides (400/400/500) on
  the false premise that its pinned `wght` axis made a component's `fontWeight`
  cosmetic. Phase 3a disproved that (a pinned axis does not move, but a
  requested weight `>= w600` still synthesises bold), so the overrides were
  removed; every brand inherits the core defaults.
  For badge and avatar (which set no font family) that 400 is the weight in the
  DEFAULT text context, not a universal truth: the rendered `wght` comes from
  the ambient `DefaultTextStyle` (400 under a Scaffold body, but e.g. 500 inside
  a `labelLarge` context), so phase 3 must apply these tokens as a plain
  `fontWeight`, never as a pinned `wght` `FontVariation`, or pixels change in
  those contexts. (The mode toggle sets explicit theme styles, so its token is
  context-independent.) A slot `type` is one of `fontWeight`, `dimension`,
  `color` or `duration` — each described once in the `componentSlotKinds` table
  that the contract, pipeline and emitter all read, so an unsupported type is a
  `TokenError`, never a silent `FontWeight`. Phase 3a wired the badge, avatar
  and mode toggle to read these tokens; nothing changed visually, as every brand
  inherits the core defaults. Adding a component, a slot or a
  slot type is a JSON (or one-table) change only; the pipeline and CLI tests run
  against frozen fixture contracts, and a single end-to-end test covers the real
  `tokens/` tree, so a real contract change never breaks the fixtures.
- **Landed (phase 2d):** one theme engine. The mapping from Forma tokens to a
  Material `ThemeData` lived in three places (`FormaTheme.build`, plus bespoke
  `copyWith`s in the SpoolIQ and Gestalar theme files, Gestalar re-implementing
  the base mapping); it now lives once as `FormaThemeData.toThemeData` in
  `forma_foundation`, the single place that builds a brand's Material
  `ThemeData`. `FormaTheme.build` (and the `fontFamily:` single-family and legacy
  `shape:` inputs) is deleted. A brand theme is thin: it assembles a
  `FormaThemeData` from its generated holders and calls the engine, passing the
  generated legacy `<Prefix>LegacyColors` (`FormaThemeExtension`) as a clearly
  named scaffolding parameter — the engine registered the legacy
  colour/typography/shape extensions in one place for phase 3 to delete (all
  removed in 3b; the engine no longer takes or registers them). A brand that
  also registers brand-only extensions (Gestalar) passes them as
  `brandExtensions`; the engine adds them through `copyWith(extensions:)`, which
  accepts a plain `List<ThemeExtension<dynamic>>` of mixed types, whereas the
  `ThemeData` constructor's `extensions` literal does not. The Material-level
  differences between brands are an explicit, typed `FormaMaterialSpec` (which
  surfaces map onto the `ColorScheme` and the secondary source, whether the Forma
  `TextTheme` is merged over Material typography or applied raw, checkbox radius,
  dialog + optional elevation, splash factory, surface overlays, focus-colour
  opacity, and the scrollbar/tooltip/menu/popup/snackbar/bottom-sheet/progress
  sub-themes), never `if (brand)` and never a per-brand `copyWith`. Plantão Fácil,
  Dominus and the `_template` shipped `FormaMaterialSpec.seedOnly` at this phase (a
  seeded `ColorScheme` + the extensions, every component theme at its Material
  default); **phase 3c (below) moved all three onto the full mapped spec.** At the
  time this bullet was written the catalog read the Forma extensions, not the
  `ColorScheme`, and captured no dialogs, so the mapping looked golden-invisible —
  but phase 3c showed it is not quite: the few catalog token stories painted a
  swatch from `ColorScheme.primary` until 3c, where they moved to read
  `colors.brand.base` directly; the new Material-widgets story is what actually
  covers the scheme mapping. SpoolIQ and Gestalar
  carry explicit specs (SpoolIQ: mapped scheme with accent as secondary, no
  splash, 4px checkbox, elevation-12 dialog, scrollbar, per-brightness tooltip,
  menu/popup surfaces; Gestalar: mapped scheme, 6px checkbox, bottom sheet, focus
  from its `border.focus` token, default splash, no tooltip/scrollbar/menu, and
  `mergeTextTheme: false` so its `TextTheme` stays raw — on 3.x Gestalar set its
  `TextTheme` twice, the second time via `copyWith`, which stored the styles
  unmerged; the merged constructor path every other brand uses would otherwise
  add Material's `decoration`/`decorationColor` and change underline colours).
  The
  engine reads the v4 `shape.dialog` and `colors.border.focus` (proven equal to
  the legacy values they replace) and the legacy `FormaThemeExtension` for the
  remaining Material colours (byte-identical to what each brand rendered today).
  The refactor left every golden byte-identical.
- **Landed (phase 3a):** components read the v4 contracts. Every component under
  `packages/core/forma_ui/lib/src/components/` reads its colours from
  `context.forma.colors`, its text styles from `context.forma.typography`, and
  its radii and control sizing from `context.forma.shape` / `context.forma
  .density`; the legacy `FormaThemeExtension`, `FormaTypographyExtension` /
  `context.formaTypography` and `FormaShapeExtension` / `context.formaShape` are
  no longer read in `forma_ui`. The one exception is `forma_alert_banner`'s
  `urgencySurface` (a `legacyOnly` slot with no v4 token), read from the legacy
  `FormaThemeExtension` until 3b moved it to the `alertBanner` component token.
  Where a component branched on
  `expandButtons` it now reads `context.forma.density.mode` (for the
  compact/desktop layout) or `context.forma.density.fullWidthButtons` (for
  buttons that stretch to full width), chosen by meaning — the two coincide in
  every brand today, so either is pixel-neutral. The migration is a pure
  refactor: all 404 catalog goldens stay byte-identical, backed by a mechanical
  check that every legacy colour slot (including the `resolved*` getters), every
  legacy text style and every legacy shape/density field equals its mapped v4
  token across all six brand modes. A guard test
  (`packages/core/forma_ui/test/no_legacy_theme_reads_test.dart`) fails if any
  `lib/` file reintroduces a legacy read, with an allow-list for the
  `urgencySurface` leftover (tightened in 3b to forbid any direct
  `ThemeExtension` lookup, with no allow-list). The three component-token
  consumers
  (badge/avatar/mode toggle) also read `context.forma.components` now, applied
  as a plain `fontWeight`; this surfaced and fixed a phase 2c-3 bug — Gestalar's
  overrides (400/400/500) were removed because a pinned `wght` axis does not
  make a component's `fontWeight` cosmetic (a requested weight `>= w600` still
  synthesises bold), so every brand inherits the core defaults and the goldens
  stay byte-identical.
- **Landed (phase 3b):** the legacy theme contracts are gone. The flat
  `FormaThemeExtension`, `FormaTypographyExtension` / `context.formaTypography`
  and `FormaShapeExtension` / `context.formaShape` are deleted, along with the
  per-brand `<Prefix>LegacyColors` holders, the `legacy`/`legacyFallbacks`
  sections of `tokens/contract/forma_contract.json`, and the
  `fromLegacy`/`toLegacy` bridges on `FormaColors` / `FormaTypeScale` /
  `FormaShape` / `FormaDensity`. The theme engine no longer takes or registers a
  `legacyColors` scaffolding extension; it maps every Material surface,
  `TextTheme` slot and component sub-theme from the v4 contracts (proven
  byte-identical to what each brand rendered). The alert banner's
  `urgencySurface` — the one domain-specific colour with no semantic slot —
  moved into the component-token tier as a per-mode `color` slot
  (`alertBanner.urgencySurface`): the core default aliases `feedback.danger
  .soft` (SpoolIQ inherits it, identical pixels in both modes) and Plantão
  Fácil, Dominus and Gestalar override it per mode with the tints they shipped.
  Colour component slots are per mode: `FormaComponentDefaults` became
  `resolve(FormaColors)` and each brand's `<Prefix>Components` exposes one
  `FormaComponents` per mode (`.light`/`.dark`), the theme passing its mode's.
  All 404 catalog goldens stayed byte-identical; the `forma_ui` guard test now
  forbids any direct `ThemeExtension` lookup (no exemption left).
- **Landed (phase 3c):** Plantão Fácil and Dominus get the full Material
  treatment. Both moved off `FormaMaterialSpec.seedOnly` onto an explicit
  `FormaMaterialSpec` modelled on SpoolIQ/Gestalar: a mapped `ColorScheme` (each
  brand's own `secondary` as the Material secondary), the surface overlays, the
  focus colour (`border.focus` at 0.12), a checkbox at the core `subtle` radius
  (4, a rounded square — `shape.input`'s 8 would round an 18px checkbox into a
  near-circle that reads as a radio), the dialog (Material-default elevation), the
  floating snackbar, the
  bottom sheet, the progress indicator, the scrollbar, the popup-menu / menu
  surfaces and an inverting tooltip (its colours from the brand's raw
  palette); both keep the default splash and merge their `TextTheme`. The `_template`
  adopts the same aligned spec so a new brand starts Material-aligned, not
  seed-only. SpoolIQ and Gestalar keep their existing specs untouched; only the
  shared snackbar fix affects them. This is an intended
  visual/behaviour change for the two brands only; a new catalog story (top-level
  `Material` folder) renders plain Material widgets — an inline `AlertDialog`,
  checked/unchecked `Checkbox`, a `BottomSheet` surface, a real `SnackBar`,
  determinate progress indicators and `ColorScheme`-driven buttons/switch — so
  the engine's Material mapping is finally visible to the goldens. No existing
  SpoolIQ/Gestalar golden changes: the only goldens affected are the new
  Material-widgets story (all six brand modes) and, for PF and Dominus only, the
  three token stories (border-radius / spacing / durations) that paint a swatch
  from the brand primary. Every Forma-component golden stays byte-identical. A
  shared engine fix also lands: every brand that enables the snackbar now paints
  its content, action and close colours from the v4 tokens (content
  `text.primary`; action `text.brand` when it clears AA on `surface.raised`, else
  `text.primary`; close `icon.base`), because Material's seeded
  `onInverseSurface`/`inversePrimary` sit at ~1–2.6:1 on that surface.
- **Landed (phase 3d):** the border contract is named by meaning. The v4
  `border` group's levels now match the design (Figma: subtle / default /
  strong) instead of the 3.x off-by-one it inherited, where every brand authored
  `subtle == base` (its light hairline) and put the DEFAULT border in `strong`
  (and Gestalar's real `border/strong`, `ink/400` in both modes, had no slot, so
  it lived in `GestalarThemeExtension.borderStrong`). Each brand mode now authors
  `subtle` = the light hairline, `base` = the default border, `strong` = the
  brand's real strong border (Gestalar's `ink/400`; brands with no designed
  strong alias their own `base`, with a `$description` saying so). Every consumer
  was remapped by meaning-preserving substitution — a read of `border.base`
  became `border.subtle` and a read of `border.strong` became `border.base`
  (`forma_ui`, the theme engine's `_mapScheme` outline/outlineVariant, dividers,
  checkbox and menu/popup surfaces, the brand packages, the gallery and the
  tests) — so the colour each widget renders is byte-identical. The proof has two
  independent parts. The goldens (all 410 stay unchanged, no `--update`, no
  changed PNG) cover only each story's default resting state, with overlays
  closed and no pointer — they do NOT exercise hover, focus, error or disabled
  borders. Those states were proven separately by a one-off mechanical
  comparison: resolving the border holder expression at the old source under the
  `base→subtle` / `strong→base` mapping against the new source, for all six brand
  modes, and confirming each maps to the identical primitive (plus the
  hover/off-state widget tests below). The now-redundant
  `GestalarThemeExtension.borderStrong` was removed (v4 deletes what it
  replaces). Pick a level by meaning now: `border.subtle` for a faint hairline,
  `border.base` for the default control/divider edge, `border.strong` for an
  emphasised edge.
- **Landed (phase 3e):** every DECLARED contrast pair — a token foreground on a
  token background, at its resting colour — reaches WCAG 4.5:1 with no waivers
  (hover/pressed fills and status colours used as text are a later slice), and
  the foregrounds on brand/secondary/accent/danger fills are tokens. The colour contract gained four `text` slots —
  `onSecondary`, `onAccent`, `onDanger` (the foregrounds on those fills, named
  like `onBrand`) and `interactive` (the brand-coloured interactive label
  colour) — and ten contrast pairs: `text.brand` on `bg.canvas`, `surface.base`
  and `surface.raised` (3); `text.onSecondary-on-secondary.base`,
  `text.onAccent-on-accent.base` and `text.onDanger-on-feedback.danger.solid`
  (3); and `text.interactive` on `bg.canvas`, `surface.base`, `surface.raised`
  and `brand.soft` (4). The engine's `_mapScheme` now maps `onError` from
  `text.onDanger` and `onSecondary` from `text.onSecondary` (or `text.onAccent`
  when the brand's Material secondary is its accent, as SpoolIQ's is), instead
  of leaving them seeded. Gestalar and Plantão Fácil authored these new slots to
  the exact values the engine seeded before, and their `text.interactive`
  equals `brand.base`, so their full resolved `ThemeData` — the mapped
  `colorScheme`, every Material sub-theme and the interactive-label themes
  (which stay null) — is byte-identical to before (verified with a
  `toDiagnosticsNode().toStringDeep` diff against develop, not just the
  `colorScheme`). **SpoolIQ and Dominus change on
  purpose:** SpoolIQ pairs its coral fill with dark text (`text.onBrand`/`icon
  .onBrand` = neutral/900, 5.73:1), a new `neutral/550` secondary text
  (5.33:1 on white), a `#006B6F` success text (5.08:1), `text.brand` =
  primary/800 (6.00:1, since primary/700 only reached 4.45:1), and its light
  `brand.pressed` moved primary/700 → primary/600 (the darkest coral step that
  keeps dark-text AA); Dominus gained a lighter-wine `brand.primaryText`
  (#CF6E87, 4.97:1 on the elevated surface) for `text.brand` while the brand
  FILL stays #9B2242. All four SpoolIQ waivers and the Dominus/SpoolIQ brand-text
  gaps are gone; there are no contrast waivers left in the repo.
  Brand-coloured interactive text is a slot, `text.interactive` (not a runtime
  rule): "brand-coloured interactive text and its paired icon on neutral or
  brand.soft surfaces", equal to `brand.base` where that clears AA as text
  (Gestalar, PF, SpoolIQ dark — so those keep today's colour) and to the brand
  text colour where it does not (SpoolIQ light `primary.800`, Dominus
  `primaryText`). Four contract pairs enforce it at 4.5 on `bg.canvas`,
  `surface.base`, `surface.raised` and `brand.soft`. The engine reads
  `text.interactive` for the text/outlined buttons and the floating field label
  (the old runtime `_legibleBrandText` contrast helper is deleted), and every
  `forma_ui` component that painted a LABEL or its paired icon with the fill
  colour `brand.base` now reads `text.interactive` instead (ghost & primary text
  buttons, primary badge, selected tab/sidebar/pagination/bottom-nav,
  dropdown-selected option + its check, select-chip icon). Fills, borders, focus
  rings, cursors, dots, indicators and overlays stay on `brand.base`; the kanban
  drop borders, the menu-button hover overlay and the push-notification icon
  fill are brand fills and stay. A guard test renders the affected components
  under every brand and asserts each painted label clears AA (the filled primary
  button's white-on-terracotta in Gestalar dark, 2.78:1, is the documented
  exception). Because the contract also guarantees `text.brand` is legible on
  `surface
  .raised`, the snackbar action's old fallback to `text.primary` is dead and
  was removed (it is always `text.brand` now). The component-token tier gained
  colour slots so the `forma_ui` components that hard-coded white on a brand or
  danger fill follow the tokens: `button.primaryForeground` /
  `button.dangerForeground`, `modeToggle.selectedLabelColor`,
  `checkbox.checkColor` and `pushNotification.iconForeground`, each a per-mode
  `color` slot whose core default aliases the semantic foreground
  (`text.onBrand` / `text.onDanger` / `icon.onBrand`). Gestalar dark pins all
  five to white (its on-brand foreground is warm ink, but those widgets rendered
  white before the tier and must stay byte-identical), following the
  `alertBanner.urgencySurface` per-mode override pattern. The avatar's initial
  stays `Colors.white`: it sits on an arbitrary caller-supplied person colour,
  not a brand fill. The gallery colour-palette story now labels swatches with
  the v4 slot names, shows all three border levels and the new slots (its only
  golden change, in every theme). The `onDanger-on-feedback.danger.solid` pair
  is declared and passes in every mode with no waiver: the danger reds are dark
  enough for white in the light brands (4.57–5.44:1) and the dark-theme danger
  tints take a dark foreground (SpoolIQ dark neutral/1000 5.28:1, Gestalar dark
  #690005 6.09:1, Dominus its own `bg.canvas` 5.0:1). The Forma danger button
  follows that token (so SpoolIQ dark and Dominus render a legible dark label);
  Gestalar dark pins it white to stay byte-identical. Gestalar dark's
  white-on-terracotta primary button is 2.78:1 (unchanged by design — flagged,
  not touched).
- **Still to come:** `FormaThemeData` is still hand-written (the `FormaColors`,
  `FormaTypeScale`, `FormaShape`, `FormaDensity`, `FormaElevation`,
  `FormaMotion` and `FormaComponents` contracts and the per-brand holders are
  generated), and the Gestalar-only styles (`numericXl`, `numericL`, `callout`)
  still need to move into the pipeline (and join `FormaThemeData`).
- Each brand becomes a brand kit (`forma_brand_<brand>`): theme, brand-only
  tokens and brand-only components.

New code reads the v4 contracts: `context.forma.colors`,
`context.forma.typography`, `context.forma.shape`, `context.forma.density`,
`context.forma.elevation`, `context.forma.motion` and
`context.forma.components`. There are no legacy theme extensions left in v4: the
flat `FormaThemeExtension`, `FormaTypographyExtension` and `FormaShapeExtension`
were **removed**, not deprecated.

**v4 deletes what it replaces.** This is a guided major (v4) break: when a v4
API supersedes an old one, the old one is removed in the same release, not kept
as an `@Deprecated` alias. There are no deprecated aliases in v4. Apps stay on
3.x and are unaffected until they choose to upgrade to 4.0.0.
