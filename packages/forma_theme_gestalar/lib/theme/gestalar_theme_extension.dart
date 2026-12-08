import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Gestalar-specific design tokens that the Forma contracts have no slot for,
/// exposed as a [ThemeExtension] so the app reads them from the active theme
/// (never from a const on the brand package directly).
///
/// This covers the Gestalar semantic tokens that are intentionally *not* added
/// to `forma_foundation` (which stays brand-agnostic):
///
/// * the couple **role** colours — `role/gestante`, `role/parceiro` and their
///   soft surface variants — used by avatars, chips and role-aware accents;
/// * the **public** tone (`public/*`) for the "Público" badge / shared items;
/// * the warm `surface/peach-soft` surface;
/// * `text/brand` (brand-coloured text on soft surfaces);
/// * `border/focus` (the focus-ring colour);
/// * the three **elevation** shadow sets;
/// * the **motion** durations (and the list-stagger step).
///
/// Register one in both [ThemeData.extensions] (done by `GestalarTheme`). Read
/// it via `Theme.of(context).extension<GestalarThemeExtension>()!` or the
/// [BuildContextGestalarTokens.gestalar] shortcut.
@immutable
class GestalarThemeExtension extends ThemeExtension<GestalarThemeExtension> {
  /// Creates a [GestalarThemeExtension] with every Gestalar-specific token.
  const GestalarThemeExtension({
    required this.roleGestante,
    required this.roleGestanteSoft,
    required this.roleParceiro,
    required this.roleParceiroSoft,
    required this.publicColor,
    required this.publicSoft,
    required this.surfacePeachSoft,
    required this.textBrand,
    required this.borderFocus,
    required this.elevation1,
    required this.elevation2,
    required this.elevation3,
    this.motionInstant = const Duration(milliseconds: 120),
    this.motionFast = const Duration(milliseconds: 200),
    this.motionBase = const Duration(milliseconds: 320),
    this.motionSlow = const Duration(milliseconds: 480),
    this.motionCelebrate = const Duration(milliseconds: 1200),
    this.listStagger = const Duration(milliseconds: 40),
  });

  /// `role/gestante` — the gestating person's accent (terracotta).
  final Color roleGestante;

  /// `role/gestante-soft` — soft surface for the gestante role.
  final Color roleGestanteSoft;

  /// `role/parceiro` — the partner's accent (sage).
  final Color roleParceiro;

  /// `role/parceiro-soft` — soft surface for the parceiro role.
  final Color roleParceiroSoft;

  /// `public/default` — the "Público" / shared tone (sky).
  final Color publicColor;

  /// `public/soft` — soft surface for public / shared items.
  final Color publicSoft;

  /// `surface/peach-soft` — warm peach highlight surface.
  final Color surfacePeachSoft;

  /// `text/brand` — brand-coloured text on soft/neutral surfaces.
  final Color textBrand;

  /// `border/focus` — focus-ring / active-input border colour.
  final Color borderFocus;

  /// Elevation level 1 — subtle lift (small cards, chips).
  final List<BoxShadow> elevation1;

  /// Elevation level 2 — raised surfaces (sheets, menus, FAB).
  final List<BoxShadow> elevation2;

  /// Elevation level 3 — overlays (dialogs, popovers).
  final List<BoxShadow> elevation3;

  /// 120ms — instant micro-feedback (taps, toggles).
  final Duration motionInstant;

  /// 200ms — fast transitions (chips, small reveals).
  final Duration motionFast;

  /// 320ms — base transition for most UI motion.
  final Duration motionBase;

  /// 480ms — slow, deliberate transitions (page / sheet changes).
  final Duration motionSlow;

  /// 1200ms — celebratory moments (milestones, confetti).
  final Duration motionCelebrate;

  /// 40ms — per-item delay when staggering a list reveal.
  final Duration listStagger;

  @override
  GestalarThemeExtension copyWith({
    Color? roleGestante,
    Color? roleGestanteSoft,
    Color? roleParceiro,
    Color? roleParceiroSoft,
    Color? publicColor,
    Color? publicSoft,
    Color? surfacePeachSoft,
    Color? textBrand,
    Color? borderFocus,
    List<BoxShadow>? elevation1,
    List<BoxShadow>? elevation2,
    List<BoxShadow>? elevation3,
    Duration? motionInstant,
    Duration? motionFast,
    Duration? motionBase,
    Duration? motionSlow,
    Duration? motionCelebrate,
    Duration? listStagger,
  }) {
    return GestalarThemeExtension(
      roleGestante: roleGestante ?? this.roleGestante,
      roleGestanteSoft: roleGestanteSoft ?? this.roleGestanteSoft,
      roleParceiro: roleParceiro ?? this.roleParceiro,
      roleParceiroSoft: roleParceiroSoft ?? this.roleParceiroSoft,
      publicColor: publicColor ?? this.publicColor,
      publicSoft: publicSoft ?? this.publicSoft,
      surfacePeachSoft: surfacePeachSoft ?? this.surfacePeachSoft,
      textBrand: textBrand ?? this.textBrand,
      borderFocus: borderFocus ?? this.borderFocus,
      elevation1: elevation1 ?? this.elevation1,
      elevation2: elevation2 ?? this.elevation2,
      elevation3: elevation3 ?? this.elevation3,
      motionInstant: motionInstant ?? this.motionInstant,
      motionFast: motionFast ?? this.motionFast,
      motionBase: motionBase ?? this.motionBase,
      motionSlow: motionSlow ?? this.motionSlow,
      motionCelebrate: motionCelebrate ?? this.motionCelebrate,
      listStagger: listStagger ?? this.listStagger,
    );
  }

  @override
  GestalarThemeExtension lerp(GestalarThemeExtension? other, double t) {
    if (other is! GestalarThemeExtension) return this;
    return GestalarThemeExtension(
      roleGestante: Color.lerp(roleGestante, other.roleGestante, t)!,
      roleGestanteSoft: Color.lerp(
        roleGestanteSoft,
        other.roleGestanteSoft,
        t,
      )!,
      roleParceiro: Color.lerp(roleParceiro, other.roleParceiro, t)!,
      roleParceiroSoft: Color.lerp(
        roleParceiroSoft,
        other.roleParceiroSoft,
        t,
      )!,
      publicColor: Color.lerp(publicColor, other.publicColor, t)!,
      publicSoft: Color.lerp(publicSoft, other.publicSoft, t)!,
      surfacePeachSoft: Color.lerp(
        surfacePeachSoft,
        other.surfacePeachSoft,
        t,
      )!,
      textBrand: Color.lerp(textBrand, other.textBrand, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      elevation1: BoxShadow.lerpList(elevation1, other.elevation1, t)!,
      elevation2: BoxShadow.lerpList(elevation2, other.elevation2, t)!,
      elevation3: BoxShadow.lerpList(elevation3, other.elevation3, t)!,
      motionInstant: _lerpDuration(motionInstant, other.motionInstant, t),
      motionFast: _lerpDuration(motionFast, other.motionFast, t),
      motionBase: _lerpDuration(motionBase, other.motionBase, t),
      motionSlow: _lerpDuration(motionSlow, other.motionSlow, t),
      motionCelebrate: _lerpDuration(motionCelebrate, other.motionCelebrate, t),
      listStagger: _lerpDuration(listStagger, other.listStagger, t),
    );
  }

  static Duration _lerpDuration(Duration a, Duration b, double t) {
    return Duration(
      milliseconds: lerpDouble(a.inMilliseconds, b.inMilliseconds, t)!.round(),
    );
  }
}

/// Convenience access to [GestalarThemeExtension] from a [BuildContext].
extension BuildContextGestalarTokens on BuildContext {
  /// The Gestalar-specific token set for the current theme.
  ///
  /// Throws if no [GestalarThemeExtension] is registered — both
  /// `GestalarTheme.light` and `.dark` register one.
  GestalarThemeExtension get gestalar =>
      Theme.of(this).extension<GestalarThemeExtension>()!;
}

// The shadow colour for every Gestalar elevation is `ink/900` (= rgb 43,35,32)
// per the spec; it is inlined via `Color.fromRGBO` below because a `const`
// [BoxShadow] cannot reference another colour const with an applied opacity.

/// Gestalar elevation level 1: `y1 blur2 @6%` + `y2 blur8 @5%`.
const List<BoxShadow> gestalarElevation1 = <BoxShadow>[
  BoxShadow(
    color: Color.fromRGBO(43, 35, 32, 0.06),
    offset: Offset(0, 1),
    blurRadius: 2,
  ),
  BoxShadow(
    color: Color.fromRGBO(43, 35, 32, 0.05),
    offset: Offset(0, 2),
    blurRadius: 8,
  ),
];

/// Gestalar elevation level 2: `y2 blur4 @6%` + `y8 blur24 @8%`.
const List<BoxShadow> gestalarElevation2 = <BoxShadow>[
  BoxShadow(
    color: Color.fromRGBO(43, 35, 32, 0.06),
    offset: Offset(0, 2),
    blurRadius: 4,
  ),
  BoxShadow(
    color: Color.fromRGBO(43, 35, 32, 0.08),
    offset: Offset(0, 8),
    blurRadius: 24,
  ),
];

/// Gestalar elevation level 3: `y4 blur8 @8%` + `y16 blur48 @14%`.
const List<BoxShadow> gestalarElevation3 = <BoxShadow>[
  BoxShadow(
    color: Color.fromRGBO(43, 35, 32, 0.08),
    offset: Offset(0, 4),
    blurRadius: 8,
  ),
  BoxShadow(
    color: Color.fromRGBO(43, 35, 32, 0.14),
    offset: Offset(0, 16),
    blurRadius: 48,
  ),
];
