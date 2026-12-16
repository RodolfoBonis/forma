import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_template/tokens/template_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Template light theme built on the Forma Design System.
///
/// Replace [TemplateColors] values with your brand palette. A real brand
/// authors its tokens under `tokens/` and uses the generated holders
/// (`<Prefix>SemanticColors`, `<Prefix>TypeScale`, …); this skeleton has no
/// token pipeline yet, so it hand-assembles the v4 contracts ([FormaColors],
/// [FormaTypeScale], [FormaShape], [FormaDensity]) and runs them through the
/// shared theme engine (`FormaThemeData.toThemeData`).
///
/// It ships the same aligned [FormaMaterialSpec] shape as Plantão Fácil and
/// Dominus (a mapped [ColorScheme], the surface overlays, the focus colour, the
/// checkbox, dialog, snackbar, bottom sheet, progress, scrollbar, menu and
/// tooltip sub-themes) so a new brand starts fully Material-aligned rather than
/// seed-only.
class TemplateTheme {
  /// Light theme using placeholder Material colors.
  static ThemeData get light =>
      FormaThemeData(
        colors: _colors,
        typography: _typography,
        shape: _shape,
        density: _density,
        elevation: FormaEffectsDefaults.elevation,
        motion: FormaEffectsDefaults.motion,
        // The component tokens resolve against the theme's colours (the core
        // `alertBanner.urgencySurface` default aliases `feedback.danger.soft`).
        components: FormaComponentDefaults.resolve(_colors),
      ).toThemeData(
        seedColor: TemplateColors.primary700,
        spec: const FormaMaterialSpec(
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
          // Light-only skeleton: the tooltip inverts once (darkest neutral
          // surface, white label). A multi-mode brand flips these per mode.
          tooltip: FormaTooltipSpec(
            background: TemplateColors.neutral900,
            foreground: TemplateColors.white,
          ),
        ),
      );

  /// The v4 semantic colours, authored directly from the placeholder palette.
  static const FormaColors _colors = FormaColors(
    bg: FormaBgColors(
      canvas: TemplateColors.neutral50,
      subtle: TemplateColors.neutral50,
    ),
    surface: FormaSurfaceColors(
      base: TemplateColors.white,
      raised: TemplateColors.white,
      sunken: TemplateColors.neutral50,
    ),
    text: FormaTextColors(
      primary: TemplateColors.neutral900,
      secondary: TemplateColors.neutral600,
      tertiary: TemplateColors.neutral400,
      disabled: TemplateColors.neutral400,
      brand: TemplateColors.primary900,
      onBrand: TemplateColors.white,
      onSecondary: TemplateColors.white,
      onAccent: TemplateColors.neutral900,
      onDanger: TemplateColors.white,
      interactive: TemplateColors.primary900,
    ),
    border: FormaBorderColors(
      subtle: TemplateColors.neutral200,
      base: TemplateColors.neutral400,
      // No designed strong border; aliases the same value as `base`.
      strong: TemplateColors.neutral400,
      focus: TemplateColors.primary700,
    ),
    icon: FormaIconColors(
      base: TemplateColors.neutral900,
      muted: TemplateColors.neutral400,
      onBrand: TemplateColors.white,
    ),
    brand: FormaBrandColors(
      base: TemplateColors.primary700,
      hover: TemplateColors.primary700,
      pressed: TemplateColors.primary700,
      soft: TemplateColors.primary50,
      softBorder: TemplateColors.primary200,
      subtle: TemplateColors.primary50,
    ),
    secondary: FormaSecondaryColors(
      base: TemplateColors.secondary500,
      soft: TemplateColors.secondary50,
    ),
    accent: FormaAccentColors(
      base: TemplateColors.accent500,
      soft: TemplateColors.accent50,
    ),
    feedback: FormaFeedbackColors(
      success: FormaFeedbackTone(
        solid: TemplateColors.success,
        soft: TemplateColors.successSurface,
        onSoft: TemplateColors.successText,
      ),
      warning: FormaFeedbackTone(
        solid: TemplateColors.warning,
        soft: TemplateColors.warningSurface,
        onSoft: TemplateColors.warningText,
      ),
      danger: FormaFeedbackTone(
        solid: TemplateColors.error,
        soft: TemplateColors.errorSurface,
        onSoft: TemplateColors.errorText,
      ),
      info: FormaFeedbackTone(
        solid: TemplateColors.infoText,
        soft: TemplateColors.infoSurface,
        onSoft: TemplateColors.infoText,
      ),
    ),
  );

  /// The fully-resolved family of the font bundled in this package. A font
  /// declared under `flutter: fonts:` registers as
  /// `packages/<package>/<family>`, so a bare `'Inter'` would fall back to the
  /// platform font. The new:theme script rewrites `template` to the new slug,
  /// so this points at the new package's bundled Inter.
  static const String _fontFamily = 'packages/forma_theme_template/Inter';

  static TextStyle _style(
    double size,
    FontWeight weight, {
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
  );

  /// The template type scale — plain Inter at the Forma role sizes/weights.
  static final FormaTypeScale _typography = FormaTypeScale(
    display: _style(52, FontWeight.w700),
    headingXl: _style(34, FontWeight.w700),
    headingLg: _style(26, FontWeight.w700),
    headingMd: _style(22, FontWeight.w700),
    headingSm: _style(20, FontWeight.w700),
    titleLg: _style(18, FontWeight.w700),
    titleMd: _style(16, FontWeight.w700),
    titleSm: _style(15, FontWeight.w600),
    bodyLg: _style(16, FontWeight.w400),
    bodyMd: _style(14, FontWeight.w400),
    bodyMdStrong: _style(14, FontWeight.w500),
    bodySm: _style(13, FontWeight.w400),
    bodySmStrong: _style(13, FontWeight.w600),
    caption: _style(12, FontWeight.w400),
    captionStrong: _style(12, FontWeight.w500),
    overline: _style(10, FontWeight.w500, letterSpacing: 0.8),
    navLabel: _style(10, FontWeight.w400),
    navLabelStrong: _style(10, FontWeight.w600),
  );

  /// The template shape — the touch-first Forma radius scale.
  static const FormaShape _shape = FormaShape(
    button: FormaRadius.button,
    input: FormaRadius.input,
    card: FormaRadius.card,
    chip: FormaRadius.chip,
    dialog: FormaRadius.cardLg,
  );

  /// The template density — touch-first, roomy controls.
  static const FormaDensity _density = FormaDensity(
    mode: FormaDensityMode.comfortable,
    buttonHeight: 56,
    buttonHeightSm: 44,
    inputHeight: 56,
    minTouchTarget: 48,
    fullWidthButtons: true,
  );
}
