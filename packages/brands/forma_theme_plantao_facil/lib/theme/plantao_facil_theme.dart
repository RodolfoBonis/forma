import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/theme/pf_semantic_colors.g.dart';
import 'package:forma_theme_plantao_facil/tokens/pf_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Plantao Facil light theme built on the Forma Design System.
///
/// Uses [FormaTheme.build] to produce a [ThemeData] seeded with
/// Verde Floresta primary, Indigo secondary, and Terracota accent.
///
/// The semantic colour mapping comes from the generated
/// [PfSemanticColors] (source of truth: `tokens/`).
class PlantaoFacilTheme {
  /// Light theme for Plantao Facil.
  static ThemeData get light => FormaTheme.build(
    extension: PfSemanticColors.light,
    fontFamily: 'Inter',
    seedColor: PfColors.primary700,
  );
}
