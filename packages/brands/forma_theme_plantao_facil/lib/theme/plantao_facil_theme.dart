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
/// Uses [FormaTheme.build] to produce a [ThemeData] seeded with
/// Verde Floresta primary, Indigo secondary, and Terracota accent.
///
/// The legacy colour contract comes from the generated [PfLegacyColors]; the
/// v4 [FormaColors] contract (read via `context.forma.colors`) comes from
/// [PfSemanticColors]. Shape & density come from the generated [PfShape] (read
/// via `context.forma.shape` / `context.forma.density`). Source of truth for
/// all: `tokens/`.
class PlantaoFacilTheme {
  /// Light theme for Plantao Facil.
  static ThemeData get light => FormaTheme.build(
    extension: PfLegacyColors.light,
    colors: PfSemanticColors.light,
    typography: PfTypeScale.scale,
    formaShape: PfShape.shape,
    formaDensity: PfShape.density,
    formaElevation: PfEffects.elevation,
    formaMotion: PfEffects.motion,
    formaComponents: PfComponents.components,
    seedColor: PfColors.primary700,
  );
}
