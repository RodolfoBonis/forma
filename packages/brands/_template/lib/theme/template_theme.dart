import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_template/tokens/template_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Template light theme built on the Forma Design System.
///
/// Replace [TemplateColors] values with your brand palette. A real brand
/// authors its tokens under `tokens/` and uses the generated holders
/// (`<Prefix>SemanticColors`, `<Prefix>TypeScale`, …); this skeleton has no
/// token pipeline yet, so it derives the v4 contracts from a hand-written
/// legacy [FormaThemeExtension] and the shared defaults, then runs them
/// through the shared theme engine (`FormaThemeData.toThemeData`).
class TemplateTheme {
  /// Light theme using placeholder Material colors.
  static ThemeData get light {
    const legacy = FormaThemeExtension(
      appBackground: TemplateColors.neutral50,
      cardBackground: TemplateColors.white,
      primaryColor: TemplateColors.primary700,
      primarySurface: TemplateColors.primary50,
      primaryBorder: TemplateColors.primary200,
      secondaryColor: TemplateColors.secondary500,
      secondarySurface: TemplateColors.secondary50,
      accentColor: TemplateColors.accent500,
      accentSurface: TemplateColors.accent50,
      textPrimary: TemplateColors.neutral900,
      textMuted: TemplateColors.neutral600,
      textHint: TemplateColors.neutral400,
      border: TemplateColors.neutral200,
      borderStrong: TemplateColors.neutral400,
      successColor: TemplateColors.success,
      successSurface: TemplateColors.successSurface,
      successText: TemplateColors.successText,
      warningColor: TemplateColors.warning,
      warningSurface: TemplateColors.warningSurface,
      warningText: TemplateColors.warningText,
      urgencySurface: TemplateColors.urgencySurface,
      errorColor: TemplateColors.error,
      errorSurface: TemplateColors.errorSurface,
      errorText: TemplateColors.errorText,
      infoSurface: TemplateColors.infoSurface,
      infoText: TemplateColors.infoText,
    );

    // The fully-resolved family of the font bundled in this package. A font
    // declared under `flutter: fonts:` registers as
    // `packages/<package>/<family>`, so a bare `'Inter'` would fall back to the
    // platform font. The new:theme script rewrites `template` to the new
    // slug, so this points at the new package's bundled Inter.
    final typography = FormaTypographyExtension.fromFont(
      'packages/forma_theme_template/Inter',
    );

    return FormaThemeData(
      colors: FormaColors.fromLegacy(legacy),
      typography: FormaTypeScale.fromLegacy(typography),
      shape: FormaShape.fromLegacy(FormaShapeExtension.mobile),
      density: FormaDensity.fromLegacy(FormaShapeExtension.mobile),
      elevation: FormaEffectsDefaults.elevation,
      motion: FormaEffectsDefaults.motion,
      components: FormaComponentDefaults.components,
    ).toThemeData(legacyColors: legacy, seedColor: TemplateColors.primary700);
  }
}
