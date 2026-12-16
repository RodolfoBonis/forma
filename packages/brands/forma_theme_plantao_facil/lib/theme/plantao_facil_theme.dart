import 'package:forma_foundation/forma_foundation.dart';

import 'package:forma_theme_plantao_facil/theme/pf_components.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_effects.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_semantic_colors.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_shape.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_type_scale.g.dart';
import 'package:forma_theme_plantao_facil/tokens/pf_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Plantao Facil light theme built on the Forma Design System.
///
/// Assembles a [FormaThemeData] from the generated holders and runs it through
/// the shared theme engine (`FormaThemeData.toThemeData`) with a
/// [FormaMaterialSpec] that turns on Plantão Fácil's Material-level
/// customisation: a mapped [ColorScheme] (its indigo `secondary` as the
/// Material secondary), the surface overlays, the focus colour, a checkbox at
/// the core subtle radius, the dialog (Material-default elevation), the
/// floating snackbar, the bottom sheet, the progress indicator, the scrollbar,
/// the popup-menu / menu surfaces and the tooltip (surface from the brand's
/// darkest neutral so it inverts against the light canvas). Plantão Fácil keeps
/// the default splash and merges its `TextTheme` over Material typography.
///
/// The v4 [FormaColors] contract (read via `context.forma.colors`) comes from
/// [PfSemanticColors]. Shape & density come from the generated [PfShape] (read
/// via `context.forma.shape` / `context.forma.density`). Source of truth for
/// all: `tokens/`.
class PlantaoFacilTheme {
  /// Light theme for Plantao Facil.
  static ThemeData get light =>
      const FormaThemeData(
        colors: PfSemanticColors.light,
        typography: PfTypeScale.scale,
        shape: PfShape.shape,
        density: PfShape.density,
        elevation: PfEffects.elevation,
        motion: PfEffects.motion,
        components: PfComponents.light,
      ).toThemeData(
        seedColor: PfColors.primary700,
        spec: const FormaMaterialSpec(
          // Plantão Fácil authors a real secondary (indigo), so it feeds the
          // Material `secondary` — the engine default source.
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
          // Light-only brand: the tooltip inverts once — the darkest neutral as
          // the surface, white as the label. These come from the brand's raw
          // ramp (no Forma semantic slot).
          tooltip: FormaTooltipSpec(
            background: PfColors.neutral900,
            foreground: PfColors.white,
          ),
        ),
      );
}
