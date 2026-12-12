import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_spooliq/theme/spooliq_semantic_colors.g.dart';
import 'package:forma_theme_spooliq/tokens/spooliq_colors.dart';
import 'package:material_ui/material_ui.dart';

/// SpoolIQ themes built on the Forma Design System.
///
/// Desktop-first: both variants use [FormaShapeExtension.desktop] (compact
/// controls, 8px radii). Apply with
/// `MaterialApp(theme: SpooliqTheme.light, darkTheme: SpooliqTheme.dark)`.
///
/// The semantic colour mappings come from the generated
/// [SpooliqSemanticColors] (source of truth: `tokens/`).
abstract final class SpooliqTheme {
  /// Semantic colors for the light variant.
  static const FormaThemeExtension lightColors = SpooliqSemanticColors.light;

  /// Semantic colors for the dark variant.
  static const FormaThemeExtension darkColors = SpooliqSemanticColors.dark;

  /// SpoolIQ light theme.
  static ThemeData get light => _build(lightColors, Brightness.light);

  /// SpoolIQ dark theme.
  static ThemeData get dark => _build(darkColors, Brightness.dark);

  static ThemeData _build(FormaThemeExtension c, Brightness brightness) {
    const shape = FormaShapeExtension.desktop;
    final base = FormaTheme.build(
      extension: c,
      fontFamily: 'Inter',
      seedColor: SpooliqColors.primary500,
      brightness: brightness,
      shape: shape,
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
        textStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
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
