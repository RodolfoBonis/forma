import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Visual variant for [FormaTextButton].
enum FormaTextButtonVariant {
  /// Primary action — brand-colored label.
  primary,

  /// Destructive action — error-colored label.
  danger,

  /// Low-emphasis action — muted label.
  neutral,
}

/// A flat, text-only button for the Forma Design System.
///
/// Unlike `FormaButton` (a filled, fixed-height action), this renders just a
/// colored label with no fill or border — for low-emphasis or secondary
/// actions, e.g. a "sign in" link beneath a primary call-to-action. It keeps a
/// 48px minimum touch target and stretches to fill its width by default; pass
/// [width] to constrain it.
class FormaTextButton extends StatelessWidget {
  /// Creates a [FormaTextButton] with the given [variant].
  const new({
    required this.label,
    this.onPressed,
    this.width,
    this.variant = FormaTextButtonVariant.primary,
    super.key,
  });

  /// Primary (brand-colored) text button.
  const new primary({
    required this.label,
    this.onPressed,
    this.width,
    super.key,
  }) : variant = FormaTextButtonVariant.primary;

  /// Destructive (error-colored) text button.
  const new danger({required this.label, this.onPressed, this.width, super.key})
    : variant = FormaTextButtonVariant.danger;

  /// Low-emphasis (muted) text button.
  const new neutral({
    required this.label,
    this.onPressed,
    this.width,
    super.key,
  }) : variant = FormaTextButtonVariant.neutral;

  /// Button text.
  final String label;

  /// Tap callback. When null the button is disabled.
  final VoidCallback? onPressed;

  /// Fixed width. When null the button stretches to fill available width.
  final double? width;

  /// Visual style of the button.
  final FormaTextButtonVariant variant;

  static const double _minHeight = 48;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final isDisabled = onPressed == null;
    final color = isDisabled ? colors.text.tertiary : _resolveColor(colors);

    return Semantics(
      button: true,
      enabled: !isDisabled,
      label: label,
      child: SizedBox(
        width: width ?? double.infinity,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: color,
            minimumSize: const Size(0, _minHeight),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(FormaRadius.small),
              ),
            ),
          ),
          child: Text(
            label,
            style: forma.typography.titleSm.copyWith(color: color),
          ),
        ),
      ),
    );
  }

  Color _resolveColor(FormaColors colors) => switch (variant) {
    FormaTextButtonVariant.primary => colors.text.interactive,
    FormaTextButtonVariant.danger => colors.feedback.danger.solid,
    FormaTextButtonVariant.neutral => colors.text.secondary,
  };
}
