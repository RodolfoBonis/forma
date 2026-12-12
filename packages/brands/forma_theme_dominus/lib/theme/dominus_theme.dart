import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_dominus/theme/dominus_semantic_colors.g.dart';
import 'package:forma_theme_dominus/tokens/dominus_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Dominus dark theme built on the Forma Design System.
///
/// Wine-red brand with brass accent. Dominus is dark-only — there is no
/// light variant. Apply with `MaterialApp(theme: DominusTheme.dark)` (or
/// `darkTheme:` + `themeMode: ThemeMode.dark`).
///
/// The semantic colour mapping comes from the generated
/// [DominusSemanticColors] (source of truth: `tokens/`).
class DominusTheme {
  /// Dominus dark theme.
  static ThemeData get dark => FormaTheme.build(
    brightness: Brightness.dark,
    extension: DominusSemanticColors.dark,
    fontFamily: 'Inter',
    seedColor: DominusColors.brandPrimary,
  );
}
