import 'package:forma_foundation/forma_foundation.dart';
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
/// The spec's px sizes, line-heights and tracking are preserved; they are
/// mapped onto the fixed [FormaTypographyExtension] slots (see the README
/// typography table). `letterSpacing` is in logical pixels (tracking-% × size)
/// and `height` is the line-height multiple (line-height-px ÷ size).
abstract final class GestalarTypography {
  /// The package the bundled font assets live in (used for the font prefix).
  static const String fontPackage = 'forma_theme_gestalar';

  /// Serif family used for display and title styles.
  static const String displayFamily = 'Fraunces';

  /// Sans family used for all UI and body styles.
  static const String bodyFamily = 'DM Sans';

  /// Builds the Gestalar [FormaTypographyExtension] (dual-font).
  static FormaTypographyExtension build() {
    return FormaTypographyExtension(
      // Fraunces — display & titles.
      displayHero: _style(displayFamily, 40, 44, FontWeight.w600, -0.40),
      h1: _style(displayFamily, 32, 38, FontWeight.w600, -0.16),
      h2: _style(displayFamily, 26, 32, FontWeight.w600, -0.13),
      h3: _style(displayFamily, 22, 28, FontWeight.w600),
      // DM Sans — headings, UI, body.
      h4: _style(bodyFamily, 17, 24, FontWeight.w600),
      title18: _style(bodyFamily, 17, 24, FontWeight.w600),
      title16: _style(bodyFamily, 16, 24, FontWeight.w600),
      title15: _style(bodyFamily, 15, 22, FontWeight.w600),
      body16: _style(bodyFamily, 16, 24, FontWeight.w400),
      body14: _style(bodyFamily, 14, 20, FontWeight.w400),
      body14Medium: _style(bodyFamily, 14, 20, FontWeight.w500),
      body13: _style(bodyFamily, 13, 16, FontWeight.w400),
      body13Bold: _style(bodyFamily, 13, 16, FontWeight.w600),
      caption12: _style(bodyFamily, 12, 16, FontWeight.w400),
      caption12Med: _style(bodyFamily, 12, 16, FontWeight.w600),
      overline10: _style(bodyFamily, 11, 14, FontWeight.w700, 0.88),
      nav10: _style(bodyFamily, 11, 14, FontWeight.w500),
      nav10Bold: _style(bodyFamily, 11, 14, FontWeight.w600),
    );
  }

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
