import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic visual variant for [FormaBadge].
///
/// Variants map to `FormaColors` semantic colour pairs so a badge follows the
/// active theme. Apps map their domain statuses (e.g. "confirmada", "ao vivo")
/// onto these generic variants.
enum FormaBadgeVariant {
  /// Green — success / confirmed status.
  success,

  /// Yellow — warning / pending status.
  warning,

  /// Red — error / cancelled status.
  error,

  /// Blue — informational / institutional status.
  info,

  /// Gray — neutral / inactive status.
  neutral,

  /// Brand — active / highlighted status.
  primary,
}

/// A small status pill showing a colored label.
///
/// Each [FormaBadgeVariant] maps to a distinct background/text color pair
/// drawn from the theme's `FormaColors` semantic colours.
class FormaBadge extends StatelessWidget {
  /// Creates a [FormaBadge].
  const new({required this.label, required this.variant, super.key});

  /// Text displayed inside the badge.
  final String label;

  /// Visual style controlling background and text color.
  final FormaBadgeVariant variant;

  static const double _height = 26;
  static const double _horizontalPadding = 10;
  static const double _borderRadius = 13;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = _resolveColors(forma.colors);
    final badge = forma.components.badge;

    return Semantics(
      label: label,
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: const BorderRadius.all(Radius.circular(_borderRadius)),
        ),
        // widthFactor 1: o badge abraça o texto em vez de ocupar a largura
        // disponível (ex.: dentro de Wrap/Column stretch).
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              color: colors.foreground,
              // Applied as a plain fontWeight, never a pinned `wght`
              // FontVariation: under Gestalar (whose fonts pin the axis) a
              // requested weight >= w600 still synthesises bold, so the token
              // carries the weight the widget renders, not the ambient axis.
              fontSize: badge.labelSize,
              fontWeight: badge.labelWeight,
            ),
          ),
        ),
      ),
    );
  }

  _BadgeColors _resolveColors(FormaColors colors) {
    return switch (variant) {
      FormaBadgeVariant.success => _BadgeColors(
        background: colors.feedback.success.soft,
        foreground: colors.feedback.success.onSoft,
      ),
      FormaBadgeVariant.warning => _BadgeColors(
        background: colors.feedback.warning.soft,
        foreground: colors.feedback.warning.onSoft,
      ),
      FormaBadgeVariant.error => _BadgeColors(
        background: colors.feedback.danger.soft,
        foreground: colors.feedback.danger.onSoft,
      ),
      FormaBadgeVariant.info => _BadgeColors(
        background: colors.feedback.info.soft,
        foreground: colors.feedback.info.onSoft,
      ),
      FormaBadgeVariant.neutral => _BadgeColors(
        background: colors.surface.base,
        foreground: colors.text.secondary,
      ),
      FormaBadgeVariant.primary => _BadgeColors(
        background: colors.brand.soft,
        foreground: colors.text.interactive,
      ),
    };
  }
}

class _BadgeColors {
  const new({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
