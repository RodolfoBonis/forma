import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Visual variant for [FormaButton].
enum FormaButtonVariant {
  /// Primary action — filled with brand color.
  primary,

  /// Secondary action — outlined / neutral.
  secondary,

  /// Destructive action — filled with error color.
  danger,

  /// Ghost / subtle action — tinted primary surface.
  ghost,

  /// Visually and functionally disabled.
  disabled,
}

/// A themed action button for the Forma Design System.
///
/// Provides named constructors for each [FormaButtonVariant] and supports
/// an optional leading [icon] and [isLoading] state.
class FormaButton extends StatelessWidget {
  /// Creates a [FormaButton] with the given [variant].
  const new({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.icon,
    this.variant = FormaButtonVariant.primary,
    this.small = false,
    super.key,
  });

  /// Primary action button.
  const new primary({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.icon,
    this.small = false,
    super.key,
  }) : variant = FormaButtonVariant.primary;

  /// Secondary action button.
  const new secondary({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.icon,
    this.small = false,
    super.key,
  }) : variant = FormaButtonVariant.secondary;

  /// Destructive action button.
  const new danger({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.icon,
    this.small = false,
    super.key,
  }) : variant = FormaButtonVariant.danger;

  /// Ghost / subtle action button.
  const new ghost({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.icon,
    this.small = false,
    super.key,
  }) : variant = FormaButtonVariant.ghost;

  /// Button text.
  final String label;

  /// Tap callback. Ignored when [isLoading] is true or [variant] is
  /// [FormaButtonVariant.disabled].
  final VoidCallback? onPressed;

  /// When true, shows a spinner and hides the label.
  final bool isLoading;

  /// Fixed width. When null the button stretches to fill available width
  /// if the theme's [FormaDensity.fullWidthButtons] is true, otherwise it
  /// sizes to its content.
  final double? width;

  /// Uses [FormaDensity.buttonHeightSm] instead of the regular height.
  final bool small;

  /// Optional leading icon displayed before the label.
  final Widget? icon;

  /// Visual style of the button.
  final FormaButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final density = forma.density;
    final height = small ? density.buttonHeightSm : density.buttonHeight;
    final effectiveWidth =
        width ?? (density.fullWidthButtons ? double.infinity : null);
    final colors = _resolveColors(forma.colors, forma.components.button);
    final isDisabled = variant == FormaButtonVariant.disabled;
    final effectiveOnPressed = isDisabled || isLoading ? null : onPressed;

    final buttonStyle = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll<Color>(colors.background),
      foregroundColor: WidgetStatePropertyAll<Color>(colors.foreground),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.pressed)) {
          return colors.foreground.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return colors.foreground.withValues(alpha: 0.08);
        }
        return null;
      }),
      minimumSize: WidgetStatePropertyAll<Size>(
        Size(density.minTouchTarget, height),
      ),
      fixedSize: effectiveWidth == null
          ? WidgetStatePropertyAll<Size>(Size.fromHeight(height))
          : WidgetStatePropertyAll<Size>(Size(effectiveWidth, height)),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(forma.shape.button)),
        ),
      ),
      side: colors.borderColor != null
          ? WidgetStatePropertyAll<BorderSide>(
              BorderSide(color: colors.borderColor!),
            )
          : null,
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: FormaSpacing.base),
      ),
      elevation: const WidgetStatePropertyAll<double>(0),
    );

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator.adaptive(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
            ),
          )
        : _buildLabel(
            colors.foreground,
            forma.typography,
            compact: density.mode == FormaDensityMode.compact,
          );

    return Semantics(
      button: true,
      enabled: !isDisabled && !isLoading,
      label: label,
      child: ElevatedButton(
        onPressed: effectiveOnPressed,
        style: buttonStyle,
        child: child,
      ),
    );
  }

  Widget _buildLabel(
    Color foreground,
    FormaTypeScale typo, {
    required bool compact,
  }) {
    final textStyle = (compact ? typo.bodyMdStrong : typo.titleSm).copyWith(
      color: foreground,
    );

    if (icon == null) {
      return Text(label, style: textStyle);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon!,
        const SizedBox(width: FormaSpacing.sm),
        Text(label, style: textStyle),
      ],
    );
  }

  _ButtonColors _resolveColors(FormaColors colors, FormaButtonTokens tokens) {
    return switch (variant) {
      FormaButtonVariant.primary => _ButtonColors(
        background: colors.brand.base,
        foreground: tokens.primaryForeground,
      ),
      FormaButtonVariant.secondary => _ButtonColors(
        background: colors.surface.base,
        foreground: colors.text.secondary,
        borderColor: colors.border.subtle,
      ),
      FormaButtonVariant.danger => _ButtonColors(
        background: colors.feedback.danger.solid,
        foreground: tokens.dangerForeground,
      ),
      FormaButtonVariant.ghost => _ButtonColors(
        background: colors.brand.soft,
        foreground: colors.text.interactive,
        borderColor: colors.brand.softBorder,
      ),
      FormaButtonVariant.disabled => _ButtonColors(
        background: colors.border.subtle,
        foreground: colors.text.tertiary,
      ),
    };
  }
}

class _ButtonColors {
  const new({
    required this.background,
    required this.foreground,
    this.borderColor,
  });

  final Color background;
  final Color foreground;
  final Color? borderColor;
}
