import 'package:forma_foundation/forma_foundation.dart';

import 'package:forma_theme_plantao_facil/theme/pf_components.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_effects.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_legacy_colors.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_semantic_colors.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_shape.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_type_scale.g.dart';
import 'package:forma_theme_plantao_facil/tokens/pf_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Plantao Facil light theme built on the Forma Design System.
///
/// Assembles a [FormaThemeData] from the generated holders and runs it through
/// the shared theme engine (`FormaThemeData.toThemeData`) with the seed-only
/// spec: a seeded [ColorScheme] and the Forma extensions, no Material-level
/// customisation.
///
/// The legacy colour contract comes from the generated [PfLegacyColors]; the
/// v4 [FormaColors] contract (read via `context.forma.colors`) comes from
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
        components: PfComponents.components,
      ).toThemeData(
        legacyColors: PfLegacyColors.light,
        seedColor: PfColors.primary700,
      );
}
