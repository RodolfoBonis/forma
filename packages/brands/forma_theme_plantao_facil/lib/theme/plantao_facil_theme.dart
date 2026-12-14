import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/theme/pf_legacy_colors.g.dart';
import 'package:forma_theme_plantao_facil/theme/pf_semantic_colors.g.dart';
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
/// [PfSemanticColors]. Source of truth for both: `tokens/`.
class PlantaoFacilTheme {
  /// Light theme for Plantao Facil.
  static ThemeData get light => FormaTheme.build(
    extension: PfLegacyColors.light,
    colors: PfSemanticColors.light,
    typography: PfTypeScale.scale,
    seedColor: PfColors.primary700,
  );
}
