import 'package:forma_foundation/forma_foundation.dart';

import 'package:forma_theme_dominus/theme/dominus_components.g.dart';
import 'package:forma_theme_dominus/theme/dominus_effects.g.dart';
import 'package:forma_theme_dominus/theme/dominus_legacy_colors.g.dart';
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
/// The legacy colour contract comes from the generated [DominusLegacyColors];
/// the v4 [FormaColors] contract (read via `context.forma.colors`) comes from
/// [DominusSemanticColors]. Shape & density come from the generated
/// [DominusShape] (read via `context.forma.shape` / `context.forma.density`).
/// Source of truth for all: `tokens/`.
class DominusTheme {
  /// Dominus dark theme.
  static ThemeData get dark => FormaTheme.build(
    brightness: Brightness.dark,
    extension: DominusLegacyColors.dark,
    colors: DominusSemanticColors.dark,
    typography: DominusTypeScale.scale,
    formaShape: DominusShape.shape,
    formaDensity: DominusShape.density,
    formaElevation: DominusEffects.elevation,
    formaMotion: DominusEffects.motion,
    formaComponents: DominusComponents.components,
    seedColor: DominusColors.brandPrimary,
  );
}
