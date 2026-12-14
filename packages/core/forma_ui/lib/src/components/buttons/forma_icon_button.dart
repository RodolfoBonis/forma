import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A simple icon button with proper touch target sizing.
///
/// Uses the theme's `text.secondary` as the default icon color.
class FormaIconButton extends StatelessWidget {
  /// Creates a [FormaIconButton].
  const new({
    required this.icon,
    this.onPressed,
    this.color,
    this.size = 24,
    super.key,
  });

  /// The icon widget to display.
  final Widget icon;

  /// Tap callback.
  final VoidCallback? onPressed;

  /// Override color for the icon. Defaults to the theme's `text.secondary`.
  final Color? color;

  /// Icon size in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final effectiveColor = color ?? forma.colors.text.secondary;
    // Hit-target size follows the theme's density: 48px on mobile (unchanged),
    // tighter on compact/desktop themes via FormaDensity.minTouchTarget.
    final minTouchTarget = forma.density.minTouchTarget;

    return Semantics(
      button: true,
      child: IconButton(
        onPressed: onPressed,
        icon: IconTheme(
          data: IconThemeData(color: effectiveColor, size: size),
          child: icon,
        ),
        constraints: BoxConstraints(
          minWidth: minTouchTarget,
          minHeight: minTouchTarget,
        ),
        padding: EdgeInsets.zero,
        splashRadius: minTouchTarget / 2,
      ),
    );
  }
}
