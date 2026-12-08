import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forma_foundation/forma_foundation.dart';

/// Gestalar type scale — two OFL Google Fonts:
///
/// * **Fraunces** (SemiBold) for display and titles — a warm, literary serif.
/// * **DM Sans** for every UI / body style — a calm, legible humanist sans.
///
/// Fonts ship the same way the other Forma brand themes ship theirs: resolved
/// at runtime through `package:google_fonts` by family name (no bundled
/// assets, so no font licence files are vendored). When runtime fetching is
/// off (tests) each style falls back to a plain [TextStyle] carrying the
/// family name, mirroring [FormaTypographyExtension.fromFont].
///
/// The spec's px sizes, line-heights and tracking are preserved; they are
/// mapped onto the fixed [FormaTypographyExtension] slots (see the README
/// typography table). `letterSpacing` is in logical pixels (tracking-% × size)
/// and `height` is the line-height multiple (line-height-px ÷ size).
abstract final class GestalarTypography {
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

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    FontWeight weight, [
    double letterSpacing = 0,
  ]) {
    final height = lineHeight / size;
    final fallback = TextStyle(
      fontFamily: family,
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
    // Mirror FormaTypographyExtension.fromFont: skip Google Fonts when runtime
    // fetching is off (tests) so no unawaited font load throws into the zone.
    if (!GoogleFonts.config.allowRuntimeFetching) return fallback;
    try {
      return GoogleFonts.getFont(
        family,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
      ).copyWith(height: height);
    } on Exception {
      return fallback;
    }
  }
}
