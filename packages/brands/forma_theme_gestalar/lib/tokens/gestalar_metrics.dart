import 'package:forma_theme_gestalar/theme/gestalar_effects.g.dart';
import 'package:material_ui/material_ui.dart';

/// Gestalar spacing scale (logical pixels), from the design spec.
///
/// `0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64`. Use these for padding,
/// margins and gaps so layout rhythm stays on the brand scale. Forma's own
/// `FormaSpacing` covers the common subset; this exposes the full Gestalar
/// scale (including the `2` and `64` steps Forma has no slot for).
abstract final class GestalarSpacing {
  /// 0 — no space.
  static const double none = 0;

  /// 2 — hairline gap (icon ↔ label, dense chips).
  static const double xxs = 2;

  /// 4 — extra-small inner padding.
  static const double xs = 4;

  /// 8 — small spacing for compact layouts.
  static const double sm = 8;

  /// 12 — medium spacing between related elements.
  static const double md = 12;

  /// 16 — base unit; default padding / gap.
  static const double base = 16;

  /// 20 — large spacing for section separation.
  static const double lg = 20;

  /// 24 — extra-large spacing (screen content padding).
  static const double xl = 24;

  /// 32 — double-extra-large spacing for major sections.
  static const double xxl = 32;

  /// 40 — triple-extra-large spacing.
  static const double xxxl = 40;

  /// 48 — huge spacing for prominent visual breaks.
  static const double huge = 48;

  /// 64 — giant spacing for hero / empty-state framing.
  static const double giant = 64;
}

/// Gestalar corner-radius scale (logical pixels), from the design spec.
///
/// `sm 8, md 12, lg 16, xl 24, 2xl 32, full 999`. The theme's
/// `FormaShapeExtension` wires the component radii (buttons 16, inputs 12,
/// cards 16, pills/chips 999, sheets/dialogs 24) onto this scale.
abstract final class GestalarRadius {
  /// 8 — small rounding (inputs, small controls).
  static const double sm = 8;

  /// 12 — medium rounding (compact cards, selects).
  static const double md = 12;

  /// 16 — large rounding (buttons, cards).
  static const double lg = 16;

  /// 24 — extra-large rounding (sheets, dialogs).
  static const double xl = 24;

  /// 32 — 2xl rounding (large containers).
  static const double xxl = 32;

  /// 999 — fully rounded (pills, chips, avatars).
  static const double full = 999;
}

/// Gestalar elevation shadow sets, from the design spec.
///
/// The shadow colour for every level is `ink/900` (= rgb 43, 35, 32) at a low
/// opacity, inlined via [Color.fromRGBO] (a `const` [BoxShadow] cannot
/// reference another colour `const` with an applied opacity). These values are
/// generated from `tokens/brands/gestalar/effects.json`; this class re-exposes
/// the generated [GestalarEffects] level lists under their historical names, so
/// the numbers live in one place. Read them through the
/// `GestalarThemeExtension` (`elevation1/2/3`) so the app never hard-codes a
/// shadow.
abstract final class GestalarElevation {
  /// Level 1 — subtle lift (small cards, chips): `y1 blur2 @6%` +
  /// `y2 blur8 @5%`.
  static const List<BoxShadow> level1 = GestalarEffects.level1;

  /// Level 2 — raised surfaces (sheets, menus, FAB): `y2 blur4 @6%` +
  /// `y8 blur24 @8%`.
  static const List<BoxShadow> level2 = GestalarEffects.level2;

  /// Level 3 — overlays (dialogs, popovers): `y4 blur8 @8%` +
  /// `y16 blur48 @14%`.
  static const List<BoxShadow> level3 = GestalarEffects.level3;
}
