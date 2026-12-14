import 'package:forma_foundation/forma_foundation.dart';

import 'package:forma_theme_spooliq/theme/spooliq_components.g.dart';
import 'package:forma_theme_spooliq/theme/spooliq_effects.g.dart';
import 'package:forma_theme_spooliq/theme/spooliq_legacy_colors.g.dart';
import 'package:forma_theme_spooliq/theme/spooliq_semantic_colors.g.dart';
import 'package:forma_theme_spooliq/theme/spooliq_shape.g.dart';
import 'package:forma_theme_spooliq/theme/spooliq_type_scale.g.dart';
import 'package:forma_theme_spooliq/tokens/spooliq_colors.dart';
import 'package:material_ui/material_ui.dart';

/// SpoolIQ themes built on the Forma Design System.
///
/// Desktop-first: both variants use the generated [SpooliqShape] (compact
/// controls, tight radii — the Forma desktop preset). Apply with
/// `MaterialApp(theme: SpooliqTheme.light, darkTheme: SpooliqTheme.dark)`.
///
/// The legacy colour contract comes from the generated [SpooliqLegacyColors];
/// the v4 [FormaColors] contract (read via `context.forma.colors`) comes from
/// [SpooliqSemanticColors]. Shape & density come from the generated
/// [SpooliqShape] (read via `context.forma.shape` / `context.forma.density`),
/// and the legacy [FormaShapeExtension] is `SpooliqShape.shape.toLegacy`.
/// Source of truth for all: `tokens/`.
abstract final class SpooliqTheme {
  /// Semantic colors for the light variant (legacy contract).
  static const FormaThemeExtension lightColors = SpooliqLegacyColors.light;

  /// Semantic colors for the dark variant (legacy contract).
  static const FormaThemeExtension darkColors = SpooliqLegacyColors.dark;

  /// SpoolIQ light theme.
  static ThemeData get light =>
      _build(lightColors, SpooliqSemanticColors.light, Brightness.light);

  /// SpoolIQ dark theme.
  static ThemeData get dark =>
      _build(darkColors, SpooliqSemanticColors.dark, Brightness.dark);

  static ThemeData _build(
    FormaThemeExtension c,
    FormaColors colors,
    Brightness brightness,
  ) {
    final shape = SpooliqShape.shape.toLegacy(SpooliqShape.density);
    final base = FormaTheme.build(
      extension: c,
      colors: colors,
      typography: SpooliqTypeScale.scale,
      seedColor: SpooliqColors.primary500,
      brightness: brightness,
      formaShape: SpooliqShape.shape,
      formaDensity: SpooliqShape.density,
      formaElevation: SpooliqEffects.elevation,
      formaMotion: SpooliqEffects.motion,
      formaComponents: SpooliqComponents.components,
    );
    final scheme = base.colorScheme.copyWith(
      primary: c.primaryColor,
      onPrimary: c.onPrimary,
      secondary: c.accentColor,
      error: c.errorColor,
      surface: c.cardBackground,
      onSurface: c.textPrimary,
      outline: c.borderStrong,
      outlineVariant: c.border,
      surfaceContainerLowest: c.cardBackground,
      surfaceContainerLow: c.cardBackground,
      surfaceContainer: c.surfaceElevated,
      surfaceContainerHigh: c.surfaceElevated,
      surfaceContainerHighest: c.appBackground,
    );
    final radius = BorderRadius.circular(shape.dialogRadius);

    return base.copyWith(
      colorScheme: scheme,
      canvasColor: c.appBackground,
      dividerColor: c.border,
      splashFactory: NoSplash.splashFactory,
      hoverColor: c.textPrimary.withValues(alpha: 0.04),
      focusColor: c.primaryColor.withValues(alpha: 0.12),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primaryColor,
        selectionColor: c.primaryColor.withValues(alpha: 0.25),
        selectionHandleColor: c.primaryColor,
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll<double>(8),
        radius: const Radius.circular(8),
        thumbColor: WidgetStatePropertyAll<Color>(
          c.textMuted.withValues(alpha: 0.35),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        // Built from the generated scale so the tooltip renders in the
        // bundled Inter (a bare `fontFamily: 'Inter'` resolves to the platform
        // fallback, since the font registers as `packages/forma_theme_spooliq/
        // Inter`). `caption` is 12/regular, matching the previous size and
        // weight; only the colour changes per brightness.
        textStyle: SpooliqTypeScale.scale.caption.copyWith(
          color: brightness == Brightness.light
              ? SpooliqColors.neutral0
              : SpooliqColors.neutral900,
        ),
        decoration: BoxDecoration(
          color: brightness == Brightness.light
              ? SpooliqColors.neutral900
              : SpooliqColors.neutral100,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius),
        elevation: 12,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: c.border),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color?>(c.surfaceElevated),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(
            Colors.transparent,
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: c.border),
            ),
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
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
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    );
  }
}
