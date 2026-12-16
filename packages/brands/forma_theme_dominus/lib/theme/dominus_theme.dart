import 'package:forma_foundation/forma_foundation.dart';

import 'package:forma_theme_dominus/theme/dominus_components.g.dart';
import 'package:forma_theme_dominus/theme/dominus_effects.g.dart';
import 'package:forma_theme_dominus/theme/dominus_semantic_colors.g.dart';
import 'package:forma_theme_dominus/theme/dominus_shape.g.dart';
import 'package:forma_theme_dominus/theme/dominus_type_scale.g.dart';
import 'package:forma_theme_dominus/tokens/dominus_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Dominus dark theme built on the Forma Design System.
///
/// Wine-red brand with brass accent. Dominus is dark-only — there is no
/// light variant. Apply with `MaterialApp(theme: DominusTheme.dark)` (or
/// `darkTheme:` + `themeMode: ThemeMode.dark`).
///
/// Assembles a [FormaThemeData] from the generated holders and runs it through
/// the shared theme engine (`FormaThemeData.toThemeData`) with a
/// [FormaMaterialSpec] that turns on Dominus's Material-level customisation: a
/// mapped [ColorScheme] (its rose `secondary` as the Material secondary), the
/// surface overlays, the focus colour, a checkbox at the core subtle
/// radius, the dialog (Material-default elevation), the floating snackbar,
/// the bottom sheet, the progress indicator, the scrollbar, the popup-menu /
/// menu
/// surfaces and the tooltip (a light surface so it inverts against the dark
/// canvas). Dominus keeps the default splash and merges its `TextTheme` over
/// Material typography.
///
/// The v4 [FormaColors] contract (read via `context.forma.colors`) comes from
/// [DominusSemanticColors]. Shape & density come from the generated
/// [DominusShape] (read via `context.forma.shape` / `context.forma.density`).
/// Source of truth for all: `tokens/`.
class DominusTheme {
  /// Dominus dark theme.
  static ThemeData get dark =>
      const FormaThemeData(
        colors: DominusSemanticColors.dark,
        typography: DominusTypeScale.scale,
        shape: DominusShape.shape,
        density: DominusShape.density,
        elevation: DominusEffects.elevation,
        motion: DominusEffects.motion,
        components: DominusComponents.dark,
      ).toThemeData(
        seedColor: DominusColors.brandPrimary,
        brightness: Brightness.dark,
        spec: const FormaMaterialSpec(
          // Dominus authors a real secondary (rose), so it feeds the Material
          // `secondary` — the engine default source.
          colorScheme: FormaColorSchemeSpec(),
          surfaceOverlays: true,
          focusAlpha: 0.12,
          // `shape.input` (8) is a field radius; on an 18px checkbox it
          // rounds into a near-circle (reads as a radio), so use the core
          // `subtle` radius (4) — a rounded square, as SpoolIQ uses.
          checkboxRadius: FormaRadius.subtle,
          // No brand token for dialog elevation, so keep the Material default.
          dialog: FormaDialogSpec(),
          snackBar: true,
          bottomSheet: true,
          progressIndicator: true,
          scrollbar: FormaScrollbarSpec(),
          menuSurface: FormaMenuSurfaceSpec(),
          // Dark-only brand: the tooltip inverts once — the lightest neutral
          // (primary text) as the surface, the canvas as the label. Dominus
          // has no numbered neutral ramp, so these use the nearest raw tokens.
          tooltip: FormaTooltipSpec(
            background: DominusColors.textPrimary,
            foreground: DominusColors.bgCanvas,
          ),
        ),
      );
}
