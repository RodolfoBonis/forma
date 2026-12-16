import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A single segment within a [FormaSegmentedControl].
class FormaSegment {
  /// Creates a segment with a [label] and optional leading [icon].
  const new({required this.label, this.icon});

  /// Text shown in the segment.
  final String label;

  /// Optional leading icon.
  final IconData? icon;
}

/// A pill-shaped segmented control for switching between 2–3 options.
///
/// The active segment is highlighted with an elevated surface; inactive
/// segments use muted text. Colours are drawn from the theme's `FormaColors`.
class FormaSegmentedControl extends StatelessWidget {
  /// Creates a [FormaSegmentedControl].
  const new({
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  /// The segments to display (typically 2 or 3).
  final List<FormaSegment> segments;

  /// Index of the currently selected segment.
  final int selectedIndex;

  /// Called with the tapped segment index.
  final ValueChanged<int> onChanged;

  static const double _height = 44;
  static const double _innerPadding = 4;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;

    return Container(
      height: _height,
      padding: const EdgeInsets.all(_innerPadding),
      decoration: BoxDecoration(
        color: colors.surface.base,
        borderRadius: const BorderRadius.all(
          Radius.circular(FormaRadius.large),
        ),
        border: Border.all(color: colors.border.subtle, width: 0.5),
      ),
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++)
            Expanded(child: _buildSegment(colors, typo, i)),
        ],
      ),
    );
  }

  Widget _buildSegment(FormaColors colors, FormaTypeScale typo, int index) {
    final segment = segments[index];
    final isActive = index == selectedIndex;
    final foreground = isActive ? colors.text.primary : colors.text.secondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(index),
      child: AnimatedContainer(
        duration: FormaDurations.fade,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? colors.surface.raised : Colors.transparent,
          borderRadius: const BorderRadius.all(
            Radius.circular(FormaRadius.small),
          ),
          border: isActive
              ? Border.all(color: colors.border.subtle, width: 0.5)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (segment.icon != null) ...[
              Icon(segment.icon, size: 16, color: foreground),
              const SizedBox(width: FormaSpacing.sm),
            ],
            Flexible(
              child: Text(
                segment.label,
                overflow: TextOverflow.ellipsis,
                style: (isActive ? typo.bodyMdStrong : typo.bodyMd).copyWith(
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
