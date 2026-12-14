import 'package:forma_foundation/forma_foundation.dart';

import 'package:forma_theme_gestalar/theme/gestalar_components.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_effects.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_legacy_colors.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_semantic_colors.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_shape.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_theme_extension.dart';
import 'package:forma_theme_gestalar/theme/gestalar_type_scale.g.dart';
import 'package:forma_theme_gestalar/tokens/gestalar_colors.dart';
import 'package:forma_theme_gestalar/tokens/gestalar_metrics.dart';
import 'package:material_ui/material_ui.dart';

/// Gestalar themes built on the Forma Design System.
///
/// A warm, intimate brand for an expecting couple: terracotta primary, sage
/// accent, warm sand canvas in light and a warm dark brown (never pure black)
/// in dark. Touch-first mobile density, Fraunces titles + DM Sans body.
///
/// Apply with
/// `MaterialApp(theme: GestalarTheme.light, darkTheme: GestalarTheme.dark)`.
///
/// Assembles a [FormaThemeData] from the generated holders and runs it through
/// the shared theme engine (`FormaThemeData.toThemeData`) with a
/// [FormaMaterialSpec] that turns on Gestalar's Material-level customisation: a
/// mapped [ColorScheme], the surface overlays, the focus colour, a 6px
/// checkbox, the dialog (Material-default elevation), the bottom sheet, the
/// floating snackbar and the progress indicator. Gestalar keeps the default
/// splash, applies its `TextTheme` raw (unmerged, so its styles never gain
/// Material's `decoration`/`decorationColor`) and has no tooltip/scrollbar/menu
/// themes. Both variants also register
/// a [GestalarThemeExtension] carrying the Gestalar-only tokens (couple roles,
/// public tone, peach surface, brand text, focus border, elevations, motion).
///
/// The legacy Forma colour mappings come from the generated
/// [GestalarLegacyColors]; the v4 [FormaColors] contract (read via
/// `context.forma.colors`) comes from [GestalarSemanticColors]. Source of
/// truth for both: `tokens/`.
abstract final class GestalarTheme {
  /// Gestalar shape/density — mobile, touch-first, on the Gestalar radius
  /// scale (buttons 16, inputs 12, cards 16, pills 999, sheets/dialogs 24)
  /// with a 44pt minimum touch target per the spec.
  static final FormaShapeExtension shape = GestalarShape.shape.toLegacy(
    GestalarShape.density,
  );

  /// Semantic Forma colours for the light variant (legacy contract).
  ///
  /// `final` (not `const`) because `primaryHover` is a derived interaction
  /// step computed with [Color.lerp] in the generated mapping.
  static final FormaThemeExtension lightColors = GestalarLegacyColors.light;

  /// Semantic Forma colours for the dark variant (legacy contract).
  ///
  /// `final` (not `const`) because `primaryHover` is a derived interaction
  /// step computed with [Color.lerp] in the generated mapping.
  static final FormaThemeExtension darkColors = GestalarLegacyColors.dark;

  /// Gestalar-only tokens for the light variant.
  static const GestalarThemeExtension lightTokens = GestalarThemeExtension(
    roleGestante: GestalarColors.terracotta500, // role/gestante
    roleGestanteSoft: GestalarColors.terracotta100, // role/gestante-soft
    roleParceiro: GestalarColors.sage600, // role/parceiro
    roleParceiroSoft: GestalarColors.sage100, // role/parceiro-soft
    publicColor: GestalarColors.sky700, // public/default
    publicSoft: GestalarColors.sky100, // public/soft
    surfacePeachSoft: GestalarColors.peach100, // surface/peach-soft
    bgSubtle: GestalarColors.sand200, // bg/subtle
    surfaceSunken: GestalarColors.sand200, // surface/sunken
    textBrand: GestalarColors.terracotta700, // text/brand
    textDisabled: GestalarColors.ink300, // text/disabled
    borderStrong: GestalarColors.ink400, // border/strong
    borderFocus: GestalarColors.terracotta500, // border/focus
    iconDefault: GestalarColors.ink700, // icon/default
    iconMuted: GestalarColors.ink400, // icon/muted
    iconOnBrand: GestalarColors.white, // icon/on-brand
    elevation1: GestalarElevation.level1,
    elevation2: GestalarElevation.level2,
    elevation3: GestalarElevation.level3,
  );

  /// Gestalar-only tokens for the dark variant.
  static const GestalarThemeExtension darkTokens = GestalarThemeExtension(
    roleGestante: GestalarColors.terracotta400, // role/gestante
    roleGestanteSoft: GestalarColors.terracotta900, // role/gestante-soft
    roleParceiro: GestalarColors.sage400, // role/parceiro
    roleParceiroSoft: GestalarColors.sage900, // role/parceiro-soft
    publicColor: GestalarColors.sky300, // public/default
    publicSoft: GestalarColors.sky900, // public/soft
    surfacePeachSoft: GestalarColors.terracotta900, // surface/peach-soft (dark)
    bgSubtle: GestalarColors.ink900, // bg/subtle
    surfaceSunken: GestalarColors.ink950, // surface/sunken
    textBrand: GestalarColors.terracotta300, // text/brand
    textDisabled: GestalarColors.ink600, // text/disabled
    borderStrong: GestalarColors.ink400, // border/strong
    borderFocus: GestalarColors.terracotta300, // border/focus
    iconDefault: GestalarColors.ink200, // icon/default
    iconMuted: GestalarColors.ink500, // icon/muted
    iconOnBrand: GestalarColors.ink950, // icon/on-brand
    elevation1: GestalarElevation.level1,
    elevation2: GestalarElevation.level2,
    elevation3: GestalarElevation.level3,
  );

  /// Gestalar light theme.
  static ThemeData get light => _build(
    lightColors,
    GestalarSemanticColors.light,
    lightTokens,
    Brightness.light,
  );

  /// Gestalar dark theme (warm dark brown).
  static ThemeData get dark => _build(
    darkColors,
    GestalarSemanticColors.dark,
    darkTokens,
    Brightness.dark,
  );

  static ThemeData _build(
    FormaThemeExtension legacy,
    FormaColors colors,
    GestalarThemeExtension tokens,
    Brightness brightness,
  ) {
    return FormaThemeData(
      colors: colors,
      typography: GestalarTypeScale.scale,
      shape: GestalarShape.shape,
      density: GestalarShape.density,
      elevation: GestalarEffects.elevation,
      motion: GestalarEffects.motion,
      components: GestalarComponents.components,
    ).toThemeData(
      legacyColors: legacy,
      // Gestalar seeds the base scheme from its own primary, as it did before
      // the engine; the mapped scheme then overrides the brand/surface slots.
      seedColor: legacy.primaryColor,
      brightness: brightness,
      brandExtensions: <ThemeExtension<dynamic>>[tokens],
      spec: const FormaMaterialSpec(
        colorScheme: FormaColorSchemeSpec(),
        // Gestalar keeps its TextTheme raw (unmerged), as it did on 3.x: its
        // styles must not gain Material's `decoration`/`decorationColor`.
        mergeTextTheme: false,
        surfaceOverlays: true,
        focusAlpha: 0.12,
        checkboxRadius: 6,
        dialog: FormaDialogSpec(),
        snackBar: true,
        bottomSheet: true,
        progressIndicator: true,
      ),
    );
  }
}
