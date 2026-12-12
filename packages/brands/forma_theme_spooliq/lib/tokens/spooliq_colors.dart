import 'package:flutter/painting.dart';

/// SpoolIQ brand palette, mirrored from the spooliq-web Tailwind config.
///
/// Coral primary, teal accent and a warm neutral scale. Light and dark
/// surfaces are split into [SpooliqColors] (raw scale) and the semantic
/// mapping done in `SpooliqTheme`.
abstract final class SpooliqColors {
  // Primary — coral.
  /// Primary 50 — lightest tint.
  static const Color primary50 = Color(0xFFFFF5F5);

  /// Primary 100.
  static const Color primary100 = Color(0xFFFFE3E3);

  /// Primary 200.
  static const Color primary200 = Color(0xFFFFC9C9);

  /// Primary 300.
  static const Color primary300 = Color(0xFFFFA8A8);

  /// Primary 400.
  static const Color primary400 = Color(0xFFFF8787);

  /// Primary 500 — primary brand colour.
  static const Color primary500 = Color(0xFFFF6B6B);

  /// Primary 600.
  static const Color primary600 = Color(0xFFE85D5D);

  /// Primary 700.
  static const Color primary700 = Color(0xFFC94F4F);

  /// Primary 800.
  static const Color primary800 = Color(0xFFA84141);

  /// Primary 900 — darkest shade.
  static const Color primary900 = Color(0xFF873434);

  // Accent — teal.
  /// Accent 50 — lightest tint.
  static const Color accent50 = Color(0xFFE6F7F7);

  /// Accent 100.
  static const Color accent100 = Color(0xFFC2EDED);

  /// Accent 300.
  static const Color accent300 = Color(0xFF74D9D9);

  /// Accent 500 — accent brand colour.
  static const Color accent500 = Color(0xFF26C5C5);

  /// Accent 600.
  static const Color accent600 = Color(0xFF20A5A5);

  /// Accent 700.
  static const Color accent700 = Color(0xFF1A8585);

  /// Accent 900 — darkest shade.
  static const Color accent900 = Color(0xFF0E4545);

  // Neutral.
  /// Neutral 0 — pure white.
  static const Color neutral0 = Color(0xFFFFFFFF);

  /// Neutral 50.
  static const Color neutral50 = Color(0xFFF7F7F7);

  /// Neutral 100.
  static const Color neutral100 = Color(0xFFE9E9E9);

  /// Neutral 150.
  static const Color neutral150 = Color(0xFFE8E8E8);

  /// Neutral 200.
  static const Color neutral200 = Color(0xFFD9D9D9);

  /// Neutral 300.
  static const Color neutral300 = Color(0xFFC4C4C4);

  /// Neutral 400.
  static const Color neutral400 = Color(0xFF9D9D9D);

  /// Neutral 500.
  static const Color neutral500 = Color(0xFF7B7B7B);

  /// Neutral 600.
  static const Color neutral600 = Color(0xFF555555);

  /// Neutral 700.
  static const Color neutral700 = Color(0xFF434343);

  /// Neutral 800.
  static const Color neutral800 = Color(0xFF2E2E2E);

  /// Neutral 850.
  static const Color neutral850 = Color(0xFF262626);

  /// Neutral 900.
  static const Color neutral900 = Color(0xFF222222);

  /// Neutral 950.
  static const Color neutral950 = Color(0xFF1A1A1A);

  /// Neutral 1000 — darkest shade.
  static const Color neutral1000 = Color(0xFF141414);

  // Semantic.
  /// Success — base status colour.
  static const Color success = Color(0xFF00A699);

  /// Success — light tint.
  static const Color successLight = Color(0xFFD4EDDA);

  /// Success — dark shade.
  static const Color successDark = Color(0xFF008489);

  /// Warning — base status colour.
  static const Color warning = Color(0xFFF4A261);

  /// Warning — light tint.
  static const Color warningLight = Color(0xFFFFF3CD);

  /// Warning — dark shade.
  static const Color warningDark = Color(0xFFB4532A);

  /// Error — base status colour.
  static const Color error = Color(0xFFD93025);

  /// Error — light tint.
  static const Color errorLight = Color(0xFFF8D7DA);

  /// Error — dark shade.
  static const Color errorDark = Color(0xFFB71C1C);

  /// Info — base status colour.
  static const Color info = Color(0xFF0288D1);

  /// Info — light tint.
  static const Color infoLight = Color(0xFFD1ECF1);

  /// Info — dark shade.
  static const Color infoDark = Color(0xFF01579B);
}
