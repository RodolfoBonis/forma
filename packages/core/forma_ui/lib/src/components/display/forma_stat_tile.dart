import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A compact metric tile: a colored icon, a large value, and a label.
///
/// Used for dashboard stats (streaks, completed counts, pending items).
/// The surface and text colours come from the theme's `FormaColors`; [color]
/// tints the icon and defaults to the primary brand color.
class FormaStatTile extends StatelessWidget {
  /// Creates a [FormaStatTile].
  const new({
    required this.value,
    required this.label,
    required this.icon,
    this.color,
    this.width,
    super.key,
  });

  /// The prominent metric value (e.g. "12").
  final String value;

  /// Caption shown beneath the value.
  final String label;

  /// Leading icon.
  final IconData icon;

  /// Icon tint. Defaults to the primary brand colour.
  final Color? color;

  /// Fixed width. When null, the tile sizes to its parent.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;
    final iconColor = color ?? colors.text.interactive;

    return Container(
      width: width,
      padding: const EdgeInsets.all(FormaSpacing.base),
      decoration: BoxDecoration(
        color: colors.surface.base,
        borderRadius: const BorderRadius.all(Radius.circular(FormaRadius.card)),
        border: Border.all(color: colors.border.subtle, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: FormaSpacing.sm),
              Text(
                value,
                style: typo.titleLg.copyWith(color: colors.text.primary),
              ),
            ],
          ),
          const SizedBox(height: FormaSpacing.xs),
          Text(
            label,
            style: typo.caption.copyWith(color: colors.text.secondary),
          ),
        ],
      ),
    );
  }
}
