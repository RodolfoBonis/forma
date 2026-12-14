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
import 'package:forma_theme_gestalar/tokens/gestalar_typography.dart';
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
/// Both variants register, in addition to the Forma contracts, a
/// [GestalarThemeExtension] carrying the Gestalar-only tokens (couple roles,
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
    FormaThemeExtension c,
    FormaColors colors,
    GestalarThemeExtension tokens,
    Brightness brightness,
  ) {
    final typography = GestalarTypography.build();

    final forma = FormaThemeData(
      colors: colors,
      typography: GestalarTypeScale.scale,
      shape: GestalarShape.shape,
      density: GestalarShape.density,
      elevation: GestalarEffects.elevation,
      motion: GestalarEffects.motion,
      components: GestalarComponents.components,
    );
    // We deliberately do NOT call `FormaTheme.build` here. Gestalar needs
    // more than the base engine produces: a heavily customised `ColorScheme`
    // and a long list of component themes (dialogs, sheets, snackbars,
    // checkboxes, progress indicators, selection colours) tuned to the warm
    // palette. The single shared engine that would absorb this is a later v4
    // phase. Until then we assemble the base `ThemeData` directly — the same
    // seeding `FormaTheme.build` does (Material 3, seeded `ColorScheme`,
    // density, scaffold background), with the bundled dual-font scale — then
    // layer the Gestalar component themes on top. (The fonts are bundled, so
    // no font is ever fetched at runtime, by this path or by
    // `FormaTheme.build`.)
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.primaryColor,
        brightness: brightness,
      ),
      visualDensity: shape.visualDensity,
      scaffoldBackgroundColor: c.appBackground,
      textTheme: _textTheme(typography, c),
      extensions: <ThemeExtension<dynamic>>[
        c,
        typography,
        shape,
        tokens,
        forma,
      ],
    );

    final scheme = base.colorScheme.copyWith(
      primary: c.primaryColor,
      onPrimary: c.resolvedOnPrimary,
      secondary: c.secondaryColor,
      error: c.errorColor,
      surface: c.cardBackground,
      onSurface: c.textPrimary,
      outline: c.borderStrong,
      outlineVariant: c.border,
      surfaceContainerLowest: c.cardBackground,
      surfaceContainerLow: c.cardBackground,
      surfaceContainer: c.resolvedSurfaceElevated,
      surfaceContainerHigh: c.resolvedSurfaceElevated,
      surfaceContainerHighest: c.appBackground,
    );
    final radius = BorderRadius.circular(shape.dialogRadius);

    return base.copyWith(
      colorScheme: scheme,
      canvasColor: c.appBackground,
      dividerColor: c.border,
      textTheme: _textTheme(typography, c),
      extensions: <ThemeExtension<dynamic>>[
        c,
        typography,
        shape,
        tokens,
        forma,
      ],
      focusColor: tokens.borderFocus.withValues(alpha: 0.12),
      hoverColor: c.textPrimary.withValues(alpha: 0.04),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primaryColor,
        selectionColor: c.primaryColor.withValues(alpha: 0.25),
        selectionHandleColor: c.primaryColor,
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: c.cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.resolvedSurfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(shape.dialogRadius),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.resolvedSurfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: c.borderStrong, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.primaryColor
              : Colors.transparent,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primaryColor,
        linearTrackColor: c.primarySurface,
      ),
    );
  }

  /// Paints the Gestalar type scale onto Material's [TextTheme] so bare `Text`
  /// widgets render with the brand fonts and the brand text colour. Mirrors
  /// `FormaTheme`'s internal mapping (which we can't call, since it is tied to
  /// a single-font scale).
  static TextTheme _textTheme(
    FormaTypographyExtension t,
    FormaThemeExtension c,
  ) {
    final primary = c.textPrimary;
    final muted = c.textMuted;
    return TextTheme(
      displayLarge: t.displayHero.copyWith(color: primary),
      displayMedium: t.h1.copyWith(color: primary),
      displaySmall: t.h2.copyWith(color: primary),
      headlineLarge: t.h2.copyWith(color: primary),
      headlineMedium: t.h3.copyWith(color: primary),
      headlineSmall: t.h4.copyWith(color: primary),
      titleLarge: t.title18.copyWith(color: primary),
      titleMedium: t.title16.copyWith(color: primary),
      titleSmall: t.title15.copyWith(color: primary),
      bodyLarge: t.body16.copyWith(color: primary),
      bodyMedium: t.body14.copyWith(color: primary),
      bodySmall: t.body13.copyWith(color: primary),
      labelLarge: t.body14Medium.copyWith(color: primary),
      labelMedium: t.caption12Med.copyWith(color: muted),
      labelSmall: t.overline10.copyWith(color: muted),
    );
  }
}
