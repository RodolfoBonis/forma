import 'package:material_ui/material_ui.dart';

/// Which v4 colour slot feeds `ColorScheme.secondary` when a theme maps
/// Forma surfaces onto the Material [ColorScheme].
///
/// Brands differ: some treat the Forma `secondaryColor` as the Material
/// secondary, others promote the decorative `accentColor`.
enum FormaSchemeSecondarySource {
  /// Use `FormaColors.secondary.base` as `ColorScheme.secondary`.
  secondaryColor,

  /// Use `FormaColors.accent.base` as `ColorScheme.secondary`.
  accentColor,
}

/// Typed options for mapping the Forma colour contract onto the Material
/// [ColorScheme] (primary, surfaces, outline, containers).
///
/// Presence of this spec (vs `null`) is what turns the mapping on, so the
/// secondary source can never be set without the mapping it configures.
@immutable
class FormaColorSchemeSpec {
  /// Creates a [FormaColorSchemeSpec].
  const new({this.secondarySource = FormaSchemeSecondarySource.secondaryColor});

  /// Which v4 colour slot feeds `ColorScheme.secondary`.
  final FormaSchemeSecondarySource secondarySource;
}

/// Typed options for the Material dialog theme a brand turns on (card
/// background, transparent tint, the dialog corner radius).
///
/// Presence of this spec (vs `null`) is what turns the dialog theme on, so an
/// [elevation] can never be set without the dialog theme it belongs to.
@immutable
class FormaDialogSpec {
  /// Creates a [FormaDialogSpec].
  const new({this.elevation});

  /// Dialog elevation, or `null` to keep the Material default elevation.
  final double? elevation;
}

/// Typed options for the Material scrollbar theme a brand turns on.
///
/// The thumb is painted from the theme's muted text colour at [thumbAlpha];
/// the engine owns that colour so the brand only states the geometry and
/// opacity.
@immutable
class FormaScrollbarSpec {
  /// Creates a [FormaScrollbarSpec].
  const new({this.thickness = 8, this.radius = 8, this.thumbAlpha = 0.35});

  /// Scrollbar thumb thickness, in logical pixels.
  final double thickness;

  /// Scrollbar thumb corner radius, in logical pixels.
  final double radius;

  /// Opacity applied to the muted text colour to paint the thumb.
  final double thumbAlpha;
}

/// Typed options for the Material tooltip theme a brand turns on.
///
/// [background] and [foreground] are passed by the brand because they come
/// from the brand's raw palette (they vary per brightness and have no Forma
/// semantic slot). The text style itself is the theme's `caption` role, which
/// the engine owns.
@immutable
class FormaTooltipSpec {
  /// Creates a [FormaTooltipSpec].
  const new({
    required this.background,
    required this.foreground,
    this.radius = 6,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    this.waitDuration = const Duration(milliseconds: 400),
  });

  /// Tooltip surface colour.
  final Color background;

  /// Tooltip label colour (applied to the `caption` role).
  final Color foreground;

  /// Tooltip corner radius, in logical pixels.
  final double radius;

  /// Tooltip content padding.
  final EdgeInsetsGeometry padding;

  /// Delay before the tooltip appears on hover.
  final Duration waitDuration;
}

/// Typed options for the Material popup-menu and menu-anchor surfaces a brand
/// turns on. Both surfaces share the elevated surface colour and base border
/// (owned by the engine); the brand states only the geometry.
@immutable
class FormaMenuSurfaceSpec {
  /// Creates a [FormaMenuSurfaceSpec].
  const new({this.radius = 10, this.popupElevation = 8});

  /// Corner radius of the popup-menu and menu surfaces, in logical pixels.
  final double radius;

  /// Elevation of the popup-menu surface.
  final double popupElevation;
}

/// The explicit, typed description of the Material-level choices that differ
/// between Forma brands — everything the single theme engine
/// (`FormaThemeData.toThemeData`) layers on top of the shared base.
///
/// Every brand gets the same base: Material 3, a seeded [ColorScheme], the
/// Forma density and scaffold background, the role-mapped `TextTheme`, and the
/// registered theme extensions. A brand that wants more than that — a
/// customised [ColorScheme], component themes, a different splash — states it
/// here as data, never as `if (brand)` branches inside the engine and never as
/// a `copyWith` after the engine. Two brands with the same spec and the same
/// Forma colours produce the same Material styling.
///
/// The default, [seedOnly], turns everything off: the produced theme is just
/// `ColorScheme.fromSeed` plus the Forma extensions, with every component theme
/// at its Material default. Use it for a brand that wants no Material-level
/// customisation.
@immutable
class FormaMaterialSpec {
  /// Creates a [FormaMaterialSpec]. Every option defaults to "off", so a bare
  /// `FormaMaterialSpec()` is equivalent to [seedOnly].
  const new({
    this.colorScheme,
    this.mergeTextTheme = true,
    this.surfaceOverlays = false,
    this.focusAlpha,
    this.removeSplash = false,
    this.checkboxRadius,
    this.dialog,
    this.snackBar = false,
    this.bottomSheet = false,
    this.progressIndicator = false,
    this.scrollbar,
    this.tooltip,
    this.menuSurface,
  });

  /// The seed-only spec: no Material-level customisation at all.
  ///
  /// The produced theme is a seeded [ColorScheme] plus the Forma extensions,
  /// with every component theme at its Material default.
  static const FormaMaterialSpec seedOnly = FormaMaterialSpec();

  /// Maps the Forma colour contract onto the Material [ColorScheme], or `null`
  /// to leave the seeded scheme untouched.
  ///
  /// When non-null, it also enables the engine's interactive-label theming:
  /// the Material widgets whose label defaults to `colorScheme.primary` (text /
  /// outlined / elevated buttons, the floating field label, the selected tab
  /// and list-tile) are repainted with the legible `text.interactive` slot —
  /// but ONLY for a brand whose `text.interactive` differs from `brand.base`
  /// (SpoolIQ light, Dominus). Where they are equal the themes stay null, so
  /// the ThemeData is byte-identical to Material's defaults.
  final FormaColorSchemeSpec? colorScheme;

  /// How the Forma `TextTheme` is applied.
  ///
  /// When `true` (the default), the Forma text styles are merged over
  /// Material's default typography: each slot gains `decoration:
  /// TextDecoration.none` and a `decorationColor` derived from the seeded
  /// `onSurface`, so a `bodyMedium.copyWith(decoration: underline)` underlines
  /// in that `onSurface` colour, and bare `Text` outside a Material ancestor
  /// still resolves these styles.
  ///
  /// When `false`, the Forma text styles are applied as-is (unmerged): each
  /// slot keeps `decoration == null` and `decorationColor == null`, so an
  /// `underline` added later paints in the text's own colour. Use it for a
  /// brand whose text styles must stay exactly what the brand authored.
  final bool mergeTextTheme;

  /// Whether to paint the shared surface overlays from the Forma colours:
  /// `canvasColor`, `dividerColor`, the divider theme, the hover colour and
  /// the text-selection theme.
  final bool surfaceOverlays;

  /// Opacity of the focus colour, taken from the Forma focus-border colour
  /// (`colors.border.focus`). `null` leaves the Material default focus colour.
  final double? focusAlpha;

  /// Whether to replace the splash factory with [NoSplash.splashFactory].
  final bool removeSplash;

  /// Corner radius of the checkbox, in logical pixels. `null` leaves the
  /// Material default checkbox theme.
  final double? checkboxRadius;

  /// Dialog theme options, or `null` to leave the Material default dialog.
  final FormaDialogSpec? dialog;

  /// Whether to theme the floating snackbar.
  ///
  /// When on, the engine sets the floating behaviour, the raised-surface
  /// background and the dialog corner radius, plus — because Material's M3
  /// defaults seed these for the dark inverse surface and leave them
  /// near-invisible on the raised surface — the content text style
  /// (`text.primary`), the action colour (the brand text colour when it clears
  /// AA on the raised surface, else `text.primary`), the disabled-action colour
  /// (`text.disabled`) and the close-icon colour (`icon.base`), all from the v4
  /// tokens.
  ///
  /// An app that overrides a single `SnackBar`'s `backgroundColor` must also
  /// override its content, action and close colours, or they are no longer
  /// guaranteed legible against that background.
  final bool snackBar;

  /// Whether to theme the bottom sheet (elevated surface, top dialog radius).
  final bool bottomSheet;

  /// Whether to theme the progress indicator (primary colour, primary-surface
  /// track).
  final bool progressIndicator;

  /// Scrollbar options, or `null` to leave the Material default scrollbar.
  final FormaScrollbarSpec? scrollbar;

  /// Tooltip options, or `null` to leave the Material default tooltip.
  final FormaTooltipSpec? tooltip;

  /// Popup-menu / menu surface options, or `null` to leave the Material
  /// defaults.
  final FormaMenuSurfaceSpec? menuSurface;
}
