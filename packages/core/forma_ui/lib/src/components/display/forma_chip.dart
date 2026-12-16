import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A small read-only tag chip with an optional leading icon.
///
/// Neutral by default (muted text, subtle border). Pass [color] to tint the
/// icon, label, and border for emphasis (e.g. a high-priority tag).
///
/// For a selectable / toggleable chip, use `FormaSelectChip` instead.
class FormaChip extends StatelessWidget {
  /// Creates a [FormaChip].
  const new({required this.label, this.icon, this.color, super.key});

  /// Text shown in the chip.
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Optional tint for the icon, label, and border. When null, the chip
  /// uses neutral muted colors.
  final Color? color;

  static const double _height = 30;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final foreground = color ?? colors.text.secondary;
    final borderColor = color ?? colors.border.subtle;

    return Semantics(
      label: label,
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: FormaSpacing.md),
        decoration: BoxDecoration(
          color: colors.surface.base,
          borderRadius: const BorderRadius.all(
            Radius.circular(FormaRadius.chip),
          ),
          border: Border.all(color: borderColor, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: FormaSpacing.xs),
            ],
            Text(
              label,
              style: forma.typography.captionStrong.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
