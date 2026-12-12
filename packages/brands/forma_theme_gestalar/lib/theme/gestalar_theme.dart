import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_gestalar/theme/gestalar_theme_extension.dart';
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
abstract final class GestalarTheme {
  /// Gestalar shape/density — mobile, touch-first, on the Gestalar radius
  /// scale (buttons 16, inputs 12, cards 16, pills 999, sheets/dialogs 24)
  /// with a 44pt minimum touch target per the spec.
  static const FormaShapeExtension shape = FormaShapeExtension(
    buttonRadius: 16,
    inputRadius: 12,
    cardRadius: 16,
    chipRadius: 999,
    dialogRadius: 24,
    buttonHeight: 56,
    buttonHeightSmall: 44,
    inputHeight: 56,
    minTouchTarget: 44,
    expandButtons: true,
    visualDensity: VisualDensity.standard,
  );

  /// Semantic Forma colours for the light variant.
  ///
  /// `final` (not `const`) because `primaryHover` is a derived interaction
  /// step computed with [Color.lerp] (see below).
  static final FormaThemeExtension lightColors = FormaThemeExtension(
    appBackground: GestalarColors.sand100, // bg/canvas
    cardBackground: GestalarColors.white, // surface/default
    primaryColor: GestalarColors.terracotta600, // brand/default
    primarySurface: GestalarColors.terracotta50, // surface/brand-soft
    primaryBorder: GestalarColors.terracotta100, // brand/soft
    secondaryColor: GestalarColors.sage600, // accent/default
    secondarySurface: GestalarColors.sage100, // surface/accent-soft
    accentColor: GestalarColors.sage600, // accent/default
    accentSurface: GestalarColors.sage100, // surface/accent-soft
    textPrimary: GestalarColors.ink900, // text/primary
    textMuted: GestalarColors.ink600, // text/secondary
    textHint: GestalarColors.ink500, // text/tertiary
    border: GestalarColors.sand300, // border/subtle
    borderStrong: GestalarColors.sand400, // border/default
    successColor: GestalarColors.sage600, // feedback/success
    successSurface: GestalarColors.sage100, // feedback/success-soft
    successText: GestalarColors.sage700, // text/accent
    warningColor: GestalarColors.honey700, // feedback/warning
    warningSurface: GestalarColors.honey100, // feedback/warning-soft
    // Derived text slot: honey/700 (the fill) gives only 4.29:1 on honey/100,
    // which fails small-text AA at the sizes FormaBadge renders (11px). The
    // darkest step, honey/900, reaches 10.19:1 for readable warning labels.
    warningText: GestalarColors.honey900,
    urgencySurface: GestalarColors.peach100, // surface/peach-soft
    errorColor: GestalarColors.berry500, // feedback/error
    errorSurface: GestalarColors.berry100, // feedback/error-soft
    errorText: GestalarColors.berry700, // derived from the error ramp
    infoSurface: GestalarColors.sky100, // feedback/info-soft
    infoText: GestalarColors.sky700, // feedback/info
    // Rest = brand/default (terracotta/600); press = brand/pressed
    // (terracotta/700). Hover is the step between them (no ramp token exists
    // at 650), so it is derived as the midpoint of default↔pressed.
    primaryHover: _hover(
      GestalarColors.terracotta600,
      GestalarColors.terracotta700,
    ),
    primaryPress: GestalarColors.terracotta700, // brand/pressed
    primarySubtle: GestalarColors.terracotta100, // brand/soft
    onPrimary: GestalarColors.white, // text/on-brand
    surfaceElevated: GestalarColors.white, // surface/raised
  );

  /// Semantic Forma colours for the dark variant (warm dark brown).
  ///
  /// `final` (not `const`) because `primaryHover` is a derived interaction
  /// step computed with [Color.lerp] (see below).
  static final FormaThemeExtension darkColors = FormaThemeExtension(
    appBackground: GestalarColors.ink950, // bg/canvas
    cardBackground: GestalarColors.ink900, // surface/default
    primaryColor: GestalarColors.terracotta400, // brand/default
    primarySurface: GestalarColors.terracotta950, // surface/brand-soft
    primaryBorder: GestalarColors.terracotta900, // brand/soft
    secondaryColor: GestalarColors.sage400, // accent/default
    secondarySurface: GestalarColors.sage900, // surface/accent-soft
    accentColor: GestalarColors.sage400, // accent/default
    accentSurface: GestalarColors.sage900, // surface/accent-soft
    textPrimary: GestalarColors.sand100, // text/primary
    textMuted: GestalarColors.ink300, // text/secondary
    textHint: GestalarColors.ink400, // text/tertiary
    border: GestalarColors.ink800, // border/subtle
    borderStrong: GestalarColors.ink700, // border/default
    successColor: GestalarColors.sage400, // feedback/success
    successSurface: GestalarColors.sage900, // feedback/success-soft
    successText: GestalarColors.sage300, // text/accent
    warningColor: GestalarColors.honey300, // feedback/warning
    warningSurface: GestalarColors.honey900, // feedback/warning-soft
    // Derived: honey/300 on honey/900 is 7.63:1 (comfortably ≥ 4.5:1).
    warningText: GestalarColors.honey300,
    urgencySurface: GestalarColors.terracotta900, // surface/peach-soft (dark)
    errorColor: GestalarColors.berry300, // feedback/error
    errorSurface: GestalarColors.berry900, // feedback/error-soft
    errorText: GestalarColors.berry300, // derived
    infoSurface: GestalarColors.sky900, // feedback/info-soft
    infoText: GestalarColors.sky300, // feedback/info
    // Rest = brand/default (terracotta/400); press = brand/pressed
    // (terracotta/300). Hover is the midpoint of default↔pressed (lighter, as
    // dark-theme interaction lightens).
    primaryHover: _hover(
      GestalarColors.terracotta400,
      GestalarColors.terracotta300,
    ),
    primaryPress: GestalarColors.terracotta300, // brand/pressed
    primarySubtle: GestalarColors.terracotta900, // brand/soft
    onPrimary: GestalarColors.ink950, // text/on-brand
    surfaceElevated: GestalarColors.ink800, // surface/raised
  );

  /// Midpoint between the rest (`brand/default`) and pressed (`brand/pressed`)
  /// brand colours — the hover interaction step, derived because the ramp has
  /// no token halfway between the two.
  static Color _hover(Color rest, Color pressed) =>
      Color.lerp(rest, pressed, 0.5)!;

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
  static ThemeData get light =>
      _build(lightColors, lightTokens, Brightness.light);

  /// Gestalar dark theme (warm dark brown).
  static ThemeData get dark => _build(darkColors, darkTokens, Brightness.dark);

  static ThemeData _build(
    FormaThemeExtension c,
    GestalarThemeExtension tokens,
    Brightness brightness,
  ) {
    final typography = GestalarTypography.build();
    // We deliberately do NOT call `FormaTheme.build` here: it resolves its
    // `fontFamily` through `FormaTypographyExtension.fromFont`, which calls
    // `google_fonts` at runtime (a network fetch for the family by name).
    // Gestalar bundles its fonts in the package, so the built theme must make
    // no google_fonts call at all — in the app or in tests. We therefore
    // assemble the base `ThemeData` directly: the same seeding
    // `FormaTheme.build` does (Material 3, seeded `ColorScheme`, density,
    // scaffold background), but with the bundled dual-font typography and no
    // google_fonts dependency.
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
      extensions: <ThemeExtension<dynamic>>[c, typography, shape, tokens],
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
      extensions: <ThemeExtension<dynamic>>[c, typography, shape, tokens],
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
