## 0.1.1

 - **FEAT**(theme_gestalar): add the Gestalar theme (#25).

## 0.1.0

 - **FEAT**(theme_gestalar): initial Gestalar theme — terracotta + sage brand,
   warm light and warm dark-brown variants filling every `FormaThemeExtension`
   slot, Fraunces + DM Sans typography on `FormaTypographyExtension`, a mobile
   touch-first `FormaShapeExtension`, and a `GestalarThemeExtension` carrying
   the Gestalar-only tokens (couple roles, public tone, peach surface,
   `bg/subtle`, `surface/sunken`, brand & disabled text, strong & focus
   borders, the `icon/*` tones, three elevation sets and the motion durations).
 - **FEAT**(theme_gestalar): bundle the Fraunces and DM Sans fonts with the
   package (variable TTFs under `fonts/`, each with its `OFL.txt`) and resolve
   them offline — no `google_fonts` runtime fetch; ≈ 0.59 MB of font assets.
 - **FEAT**(theme_gestalar): expose the spec's `GestalarSpacing`,
   `GestalarRadius` and `GestalarElevation` scales, plus `GestalarTypography`
   getters `callout` (DM Sans Regular 15/22), `numericL` and `numericXl`.
 - **FIX**(theme_gestalar): darken light `warningText` to `honey/900` and set
   `primaryPress` to the design's `brand/pressed`, deriving `primaryHover` as
   the midpoint of `brand/default`↔`brand/pressed`, so every text-on-surface
   pair meets WCAG small-text AA (4.5:1) except the documented dark `textHint`
   hint colour.
