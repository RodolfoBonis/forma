/// Snapshot copies of the real v4 contracts, frozen as fixtures.
///
/// The pipeline and CLI tests run against a self-contained token tree: a
/// fixture contract plus a fixture core/brand document. Freezing the contracts
/// here (instead of reading `tokens/contract/*.json`) means adding a component,
/// a slot, a radius or an effects slot to the *real* contract never breaks
/// these tests — a real token change is covered end to end by the single
/// `real tokens/ tree` test in `pipeline_test.dart`, which runs the pipeline
/// over the actual repo. Keep these snapshots small and stable; they define the
/// fixtures' world, not the shipped contract.
library;

/// A frozen snapshot of `tokens/contract/forma_components_contract.json`.
const componentsContractFixture = r'''
{
  "$description": "The Forma v4 component-token contract: the components the generator emits, each with its aggregate field, its token class and its typed slots. A component stops hard-coding a design decision and reads it from the theme; the core default (tokens/core/components.json) is what the widget hard-codes today, and a brand overrides only the slots that differ (tokens/brands/<brand>/components.json). The generator turns this into the FormaComponents aggregate, one token class per component, and the FormaComponentDefaults core-defaults holder in forma_foundation, plus a <Prefix>Components holder per brand. Adding a component or a slot is a JSON change only.",
  "root": {
    "target": "lib/src/theme/forma_components",
    "defaultsTarget": "lib/src/theme/forma_component_defaults",
    "defaultsClass": "FormaComponentDefaults",
    "class": "FormaComponents",
    "description": "The Forma v4 component-token contract.\n\nPer-component design decisions a component reads from the theme instead of hard-coding (the first slots are text weights and sizes). Read it from the active theme via `context.forma.components` (e.g. `context.forma.components.badge.labelWeight`). Immutable; combine with [copyWith] and interpolate with [FormaComponents.lerp]."
  },
  "components": [
    {
      "field": "badge",
      "class": "FormaBadgeTokens",
      "description": "Component tokens for the status badge (`FormaBadge`).",
      "slots": [
        {
          "name": "labelSize",
          "type": "dimension",
          "description": "The badge label font size, in logical pixels."
        },
        {
          "name": "labelWeight",
          "type": "fontWeight",
          "description": "The badge label font weight."
        }
      ]
    },
    {
      "field": "avatar",
      "class": "FormaAvatarTokens",
      "description": "Component tokens for the avatar (`FormaAvatar`).",
      "slots": [
        {
          "name": "initialsWeight",
          "type": "fontWeight",
          "description": "The font weight of the avatar's initial character."
        }
      ]
    },
    {
      "field": "modeToggle",
      "class": "FormaModeToggleTokens",
      "description": "Component tokens for the two-option segmented toggle (`FormaModeToggle`).",
      "slots": [
        {
          "name": "labelWeight",
          "type": "fontWeight",
          "description": "The font weight of an unselected option's label."
        },
        {
          "name": "selectedLabelWeight",
          "type": "fontWeight",
          "description": "The font weight of the selected option's label."
        }
      ]
    }
  ]
}
''';

/// A frozen snapshot of `tokens/contract/forma_shape_contract.json`.
const shapeContractFixture = r'''
{
  "$description": "The Forma v4 shape & density contract: the FormaShape radii and the FormaDensity slots every brand fills, each slot's dartdoc, and the legacy FormaShapeExtension field it replaces one-to-one. The generator turns this into the FormaShape and FormaDensity classes (plus the FormaDensityMode enum) in forma_foundation, with fromLegacy/toLegacy bridging the legacy extension; each brand authors these values in tokens/brands/<brand>/shape.json.",
  "root": {
    "target": "lib/src/theme/forma_shape",
    "foundationImport": "package:forma_foundation/src/theme/forma_shape_extension.dart"
  },
  "shape": {
    "class": "FormaShape",
    "description": "The Forma v4 shape contract.\n\nCorner radii named by role, not by pixel size. Read it from the active theme via `context.forma.shape` (e.g. `context.forma.shape.button`). Immutable; combine with [copyWith] and interpolate with [FormaShape.lerp]. Bridges the legacy `FormaShapeExtension` with [FormaShape.fromLegacy] (radii only) and [toLegacy] (which also takes a [FormaDensity], since the legacy extension spans both contracts).",
    "radii": [
      { "name": "button", "legacy": "buttonRadius", "description": "Corner radius for buttons." },
      { "name": "input", "legacy": "inputRadius", "description": "Corner radius for text inputs, selects and pickers." },
      { "name": "card", "legacy": "cardRadius", "description": "Corner radius for cards and panels." },
      { "name": "chip", "legacy": "chipRadius", "description": "Corner radius for chips and pills." },
      { "name": "dialog", "legacy": "dialogRadius", "description": "Corner radius for dialogs, popovers and sheets." }
    ]
  },
  "density": {
    "class": "FormaDensity",
    "description": "The Forma v4 density contract.\n\nControl sizing and the touch/pointer density mode. Read it from the active theme via `context.forma.density` (e.g. `context.forma.density.buttonHeight`). Immutable; combine with [copyWith] and interpolate with [FormaDensity.lerp]. Bridges the legacy `FormaShapeExtension` with [FormaDensity.fromLegacy] and (together with a [FormaShape]) [FormaShape.toLegacy].",
    "mode": {
      "name": "mode",
      "legacy": "visualDensity",
      "enum": "FormaDensityMode",
      "enumDescription": "How dense a theme's controls are.\n\nMaps to a Material [VisualDensity] via [FormaDensity.visualDensity]. An independent token from [FormaDensity.fullWidthButtons]; the two happen to coincide in every brand today, but components read each on its own.",
      "description": "The density mode (touch-first `comfortable` or pointer-first `compact`).",
      "default": "comfortable",
      "values": [
        { "name": "comfortable", "visualDensity": "standard", "description": "Touch-first, roomy controls." },
        { "name": "compact", "visualDensity": "compact", "description": "Pointer-first, dense controls." }
      ]
    },
    "fullWidthButtons": {
      "name": "fullWidthButtons",
      "legacy": "expandButtons",
      "description": "Whether buttons stretch to the available width when no width is given."
    },
    "sizes": [
      { "name": "buttonHeight", "legacy": "buttonHeight", "description": "Height of a regular button." },
      { "name": "buttonHeightSm", "legacy": "buttonHeightSmall", "description": "Height of a small button." },
      { "name": "inputHeight", "legacy": "inputHeight", "description": "Minimum height of single-line inputs." },
      { "name": "minTouchTarget", "legacy": "minTouchTarget", "description": "Minimum hit-target size for icon buttons." }
    ]
  }
}
''';

/// A frozen snapshot of `tokens/contract/forma_effects_contract.json`.
const effectsContractFixture = r'''
{
  "$description": "The Forma v4 elevation & motion contract: the FormaElevation levels and the FormaMotion durations and easing curves every brand fills, and the class names and output paths the generator emits. There is no legacy forma_foundation extension for elevation or motion, so there is no fromLegacy/toLegacy bridge; a brand inherits the shared core defaults authored under tokens/core/ and may override any slot in tokens/brands/<brand>/effects.json. The generator turns this into the FormaElevation and FormaMotion classes and the FormaEffectsDefaults core-defaults holder in forma_foundation, plus a <Prefix>Effects holder per brand.",
  "root": {
    "target": "lib/src/theme/forma_effects",
    "defaultsTarget": "lib/src/theme/forma_effects_defaults",
    "defaultsClass": "FormaEffectsDefaults"
  },
  "elevation": {
    "class": "FormaElevation",
    "description": "The Forma v4 elevation contract.\n\nShadow sets by level, from the subtle `level1` to the overlay `level3`. Level 0 is \"no shadow\" and needs no token. Read it from the active theme via `context.forma.elevation` (e.g. `context.forma.elevation.level2`). Immutable; combine with [copyWith] and interpolate with [FormaElevation.lerp].",
    "levels": [
      { "name": "level1", "description": "Subtle lift — small cards, chips, resting raised surfaces." },
      { "name": "level2", "description": "Raised surfaces — sheets, menus, floating toasts." },
      { "name": "level3", "description": "Overlays — dialogs, popovers and other focal surfaces." }
    ]
  },
  "motion": {
    "class": "FormaMotion",
    "description": "The Forma v4 motion contract.\n\nTransition durations named by role (`instant`, `fast`, `base`, `slow`) and the shared easing curves (`standard`, `decelerate`, `inOut`). Read it from the active theme via `context.forma.motion` (e.g. `context.forma.motion.base`, `context.forma.motion.standard`). Immutable; combine with [copyWith] and interpolate with [FormaMotion.lerp].",
    "durations": [
      { "name": "instant", "description": "Near-instant micro-feedback (taps, toggles, ripples)." },
      { "name": "fast", "description": "Fast transitions (fades, small reveals)." },
      { "name": "base", "description": "The default transition for most UI motion." },
      { "name": "slow", "description": "Slow, deliberate transitions (page and sheet changes)." }
    ],
    "easing": [
      { "name": "standard", "description": "The standard curve for most transitions (decelerating ease-out)." },
      { "name": "decelerate", "description": "Decelerate curve for elements entering the screen." },
      { "name": "inOut", "description": "Symmetric ease-in-out for elements that move within the screen." }
    ]
  }
}
''';
