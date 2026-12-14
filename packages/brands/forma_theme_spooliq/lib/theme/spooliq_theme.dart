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
/// Assembles a [FormaThemeData] from the generated holders and runs it through
/// the shared theme engine (`FormaThemeData.toThemeData`) with a
/// [FormaMaterialSpec] that turns on SpoolIQ's Material-level customisation: a
/// mapped [ColorScheme] (accent as secondary), the surface overlays, no
/// splash, a 4px checkbox, an elevation-12 dialog, the floating snackbar, the
/// progress indicator, the scrollbar, the per-brightness tooltip and the
/// popup-menu / menu surfaces.
///
/// The legacy colour contract comes from the generated [SpooliqLegacyColors];
/// the v4 [FormaColors] contract (read via `context.forma.colors`) comes from
/// [SpooliqSemanticColors]. Shape & density come from the generated
/// [SpooliqShape] (read via `context.forma.shape` / `context.forma.density`).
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
    FormaThemeExtension legacy,
    FormaColors colors,
    Brightness brightness,
  ) {
    final isLight = brightness == Brightness.light;
    return FormaThemeData(
      colors: colors,
      typography: SpooliqTypeScale.scale,
      shape: SpooliqShape.shape,
      density: SpooliqShape.density,
      elevation: SpooliqEffects.elevation,
      motion: SpooliqEffects.motion,
      components: SpooliqComponents.components,
    ).toThemeData(
      legacyColors: legacy,
      seedColor: SpooliqColors.primary500,
      brightness: brightness,
      spec: FormaMaterialSpec(
        colorScheme: const FormaColorSchemeSpec(
          secondarySource: FormaSchemeSecondarySource.accentColor,
        ),
        surfaceOverlays: true,
        focusAlpha: 0.12,
        removeSplash: true,
        checkboxRadius: 4,
        dialog: const FormaDialogSpec(elevation: 12),
        snackBar: true,
        progressIndicator: true,
        scrollbar: const FormaScrollbarSpec(),
        // The tooltip surface/label colours come from SpoolIQ's raw palette and
        // flip per brightness; everything else (caption text style, radius,
        // padding, wait) is the engine default.
        tooltip: FormaTooltipSpec(
          background: isLight
              ? SpooliqColors.neutral900
              : SpooliqColors.neutral100,
          foreground: isLight
              ? SpooliqColors.neutral0
              : SpooliqColors.neutral900,
        ),
        menuSurface: const FormaMenuSurfaceSpec(),
      ),
    );
  }
}
