import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_gestalar/theme/gestalar_type_scale.g.dart';
import 'package:material_ui/material_ui.dart';

/// Gestalar type scale — two OFL typefaces bundled with this package:
///
/// * **Fraunces** (SemiBold) for display and titles — a warm, literary serif.
/// * **DM Sans** for every UI / body style — a calm, legible humanist sans.
///
/// Both families ship as variable `.ttf` files under `fonts/` (declared in the
/// package `pubspec.yaml` and referenced with `package: '$fontPackage'`), so
/// the fonts are resolved from the bundle — never fetched from Google at
/// runtime. This keeps the app offline-first and privacy-first (no network
/// request, no third-party font CDN). Each family's `OFL.txt` is shipped
/// alongside the font file.
///
/// Weights are applied through a `wght` [FontVariation] (the files are
/// variable fonts) in addition to [TextStyle.fontWeight], so the correct
/// weight renders regardless of whether the platform maps `fontWeight` onto
/// the variable axis. Only the weights the spec uses are referenced: Fraunces
/// SemiBold (600) and DM Sans Regular (400) / Medium (500) / SemiBold (600) /
/// Bold (700).
///
/// The spec's px sizes, line-heights and tracking are generated from
/// `tokens/brands/gestalar/typography.json` into [GestalarTypeScale]; [build]
/// projects that scale onto the fixed [FormaTypographyExtension] slots.
/// `letterSpacing` is in logical pixels (tracking-% × size) and `height` is
/// the line-height multiple (line-height-px ÷ size). The extra getters below
/// ([numericXl], [numericL], [callout]) are brand-only styles not yet in the
/// token pipeline (they move to tokens in a later phase).
abstract final class GestalarTypography {
  /// The package the bundled font assets live in (used for the font prefix).
  static const String fontPackage = 'forma_theme_gestalar';

  /// Serif family used for display and title styles.
  static const String displayFamily = 'Fraunces';

  /// Sans family used for all UI and body styles.
  static const String bodyFamily = 'DM Sans';

  /// Builds the Gestalar [FormaTypographyExtension] (dual-font).
  ///
  /// The scale is generated from `tokens/brands/gestalar/typography.json` into
  /// [GestalarTypeScale]; this projects it back onto the legacy slots for the
  /// `Material` [TextTheme] and components that still read the legacy
  /// extension.
  static FormaTypographyExtension build() => GestalarTypeScale.scale.toLegacy();

  /// Numeric XL — Fraunces SemiBold 64/68 (-2%). For hero counters
  /// (e.g. KickCounter). Not a Forma slot; read it directly from the theme
  /// package where a big numeric display is needed.
  static TextStyle get numericXl =>
      _style(displayFamily, 64, 68, FontWeight.w600, -1.28);

  /// Numeric L — Fraunces SemiBold 40/44 (-1%). For large numeric displays.
  static TextStyle get numericL =>
      _style(displayFamily, 40, 44, FontWeight.w600, -0.40);

  /// Callout — DM Sans Regular 15/22. Secondary body / callout copy. Not a
  /// Forma slot (the `title15` slot carries the SemiBold 15/22 cut); read it
  /// directly from the theme package where a regular-weight callout is needed.
  static TextStyle get callout => _style(bodyFamily, 15, 22, FontWeight.w400);

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    FontWeight weight, [
    double letterSpacing = 0,
  ]) {
    // The numeric OpenType weight axis value (w400 → 400, w600 → 600, ...).
    final wght = weight.value.toDouble();
    return TextStyle(
      fontFamily: family,
      package: fontPackage,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      fontVariations: <FontVariation>[FontVariation('wght', wght)],
      letterSpacing: letterSpacing,
    );
  }
}
