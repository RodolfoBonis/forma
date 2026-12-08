import 'package:flutter/painting.dart';

/// Gestalar brand palette — the full colour primitives extracted from the
/// Gestalar Figma file.
///
/// These are the raw ramps only (`terracotta`, `peach`, `sage`, `sand`,
/// `ink`, `berry`, `honey`, `sky`). The semantic Light/Dark mapping onto the
/// Forma slots and the Gestalar-specific tokens lives in `GestalarTheme` and
/// `GestalarThemeExtension` — see the package README for the full table.
///
/// Gestalar is a warm, intimate brand for an expecting couple: terracotta is
/// the primary (and the `role/gestante` colour), sage the accent (and the
/// `role/parceiro` colour), peach a warm secondary surface, and the dark theme
/// is a warm dark brown built on the `ink` ramp (never pure black).
abstract final class GestalarColors {
  // ---------------------------------------------------------------------------
  // Terracotta — primary brand / role: gestante.
  // ---------------------------------------------------------------------------
  /// Terracotta 50 — lightest tint.
  static const Color terracotta50 = Color(0xFFFDF4F0);

  /// Terracotta 100.
  static const Color terracotta100 = Color(0xFFFAE5DC);

  /// Terracotta 200.
  static const Color terracotta200 = Color(0xFFF4C9B8);

  /// Terracotta 300.
  static const Color terracotta300 = Color(0xFFEBA88F);

  /// Terracotta 400.
  static const Color terracotta400 = Color(0xFFDC8468);

  /// Terracotta 500.
  static const Color terracotta500 = Color(0xFFC8674B);

  /// Terracotta 600 — primary brand colour (light).
  static const Color terracotta600 = Color(0xFFAE5239);

  /// Terracotta 700.
  static const Color terracotta700 = Color(0xFF8E412D);

  /// Terracotta 800.
  static const Color terracotta800 = Color(0xFF6F3425);

  /// Terracotta 900.
  static const Color terracotta900 = Color(0xFF52281D);

  /// Terracotta 950 — darkest shade.
  static const Color terracotta950 = Color(0xFF331710);

  // ---------------------------------------------------------------------------
  // Peach — warm secondary surface accent.
  // ---------------------------------------------------------------------------
  /// Peach 50.
  static const Color peach50 = Color(0xFFFFF7F1);

  /// Peach 100.
  static const Color peach100 = Color(0xFFFFEBDD);

  /// Peach 200.
  static const Color peach200 = Color(0xFFFFD6BB);

  /// Peach 300.
  static const Color peach300 = Color(0xFFFDBE96);

  /// Peach 400.
  static const Color peach400 = Color(0xFFF7A373);

  /// Peach 500.
  static const Color peach500 = Color(0xFFEC8A57);

  // ---------------------------------------------------------------------------
  // Sage — accent brand / role: parceiro / success.
  // ---------------------------------------------------------------------------
  /// Sage 50.
  static const Color sage50 = Color(0xFFF3F7F3);

  /// Sage 100.
  static const Color sage100 = Color(0xFFE3ECE4);

  /// Sage 200.
  static const Color sage200 = Color(0xFFC8D9CA);

  /// Sage 300.
  static const Color sage300 = Color(0xFFA7C1AB);

  /// Sage 400.
  static const Color sage400 = Color(0xFF8FAC93);

  /// Sage 500.
  static const Color sage500 = Color(0xFF7D9A82);

  /// Sage 600 — accent brand colour (light).
  static const Color sage600 = Color(0xFF5F7C65);

  /// Sage 700.
  static const Color sage700 = Color(0xFF4B6350);

  /// Sage 800.
  static const Color sage800 = Color(0xFF3B4E3F);

  /// Sage 900.
  static const Color sage900 = Color(0xFF2C3A2F);

  /// Sage 950.
  static const Color sage950 = Color(0xFF18211A);

  // ---------------------------------------------------------------------------
  // Sand — warm neutral canvas (light surfaces).
  // ---------------------------------------------------------------------------
  /// Sand 50.
  static const Color sand50 = Color(0xFFFDFAF6);

  /// Sand 100 — app canvas (light).
  static const Color sand100 = Color(0xFFFBF6EF);

  /// Sand 200.
  static const Color sand200 = Color(0xFFF4ECE0);

  /// Sand 300.
  static const Color sand300 = Color(0xFFEADFCE);

  /// Sand 400.
  static const Color sand400 = Color(0xFFD9CAB4);

  /// Sand 500.
  static const Color sand500 = Color(0xFFC2B099);

  // ---------------------------------------------------------------------------
  // Ink — warm dark brown neutral (text + dark surfaces).
  // ---------------------------------------------------------------------------
  /// Ink 50.
  static const Color ink50 = Color(0xFFF6F3F1);

  /// Ink 100.
  static const Color ink100 = Color(0xFFE9E3DF);

  /// Ink 200.
  static const Color ink200 = Color(0xFFD3C9C3);

  /// Ink 300.
  static const Color ink300 = Color(0xFFB5A8A0);

  /// Ink 400.
  static const Color ink400 = Color(0xFF93857C);

  /// Ink 500.
  static const Color ink500 = Color(0xFF75675F);

  /// Ink 600.
  static const Color ink600 = Color(0xFF5C504A);

  /// Ink 700.
  static const Color ink700 = Color(0xFF473D38);

  /// Ink 800.
  static const Color ink800 = Color(0xFF362D29);

  /// Ink 900 — warm dark surface / primary text (light). Shadow colour.
  static const Color ink900 = Color(0xFF2B2320);

  /// Ink 950 — app canvas (dark). Warm dark brown, never pure black.
  static const Color ink950 = Color(0xFF1A1513);

  // ---------------------------------------------------------------------------
  // Berry — error / destructive feedback.
  // ---------------------------------------------------------------------------
  /// Berry 100.
  static const Color berry100 = Color(0xFFFBE3E4);

  /// Berry 300.
  static const Color berry300 = Color(0xFFEE9AA0);

  /// Berry 500.
  static const Color berry500 = Color(0xFFC94A55);

  /// Berry 700.
  static const Color berry700 = Color(0xFF8F2C36);

  /// Berry 900.
  static const Color berry900 = Color(0xFF4B161C);

  // ---------------------------------------------------------------------------
  // Honey — warning feedback.
  // ---------------------------------------------------------------------------
  /// Honey 100.
  static const Color honey100 = Color(0xFFFCEFCF);

  /// Honey 300.
  static const Color honey300 = Color(0xFFF2CD73);

  /// Honey 500.
  static const Color honey500 = Color(0xFFD9A228);

  /// Honey 700.
  static const Color honey700 = Color(0xFF94690F);

  /// Honey 900.
  static const Color honey900 = Color(0xFF4A3508);

  // ---------------------------------------------------------------------------
  // Sky — info / public feedback.
  // ---------------------------------------------------------------------------
  /// Sky 100.
  static const Color sky100 = Color(0xFFE0EEF5);

  /// Sky 300.
  static const Color sky300 = Color(0xFF9CC6DA);

  /// Sky 500.
  static const Color sky500 = Color(0xFF4F8FAE);

  /// Sky 700.
  static const Color sky700 = Color(0xFF2F627C);

  /// Sky 900.
  static const Color sky900 = Color(0xFF173340);

  // ---------------------------------------------------------------------------
  // Base.
  // ---------------------------------------------------------------------------
  /// Pure white — raised/default surfaces in the light theme.
  static const Color white = Color(0xFFFFFFFF);
}
