import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A single navigation item for [FormaBottomNav].
class FormaNavItem {
  /// Creates a navigation item with the given [label] and [icon].
  ///
  /// Use [iconWidget] to provide a custom widget (e.g. avatar) instead of
  /// the default [Icon]. When [iconWidget] is set, [icon] is ignored.
  const new({required this.label, required this.icon, this.iconWidget});

  /// Display label shown below the icon.
  final String label;

  /// Icon displayed for this navigation item.
  final IconData icon;

  /// Optional custom widget to display instead of the default [Icon].
  ///
  /// When provided, [icon] is used only as a fallback. The widget receives
  /// no color tinting — the caller is responsible for active/inactive styling.
  final Widget Function(bool isActive)? iconWidget;
}

/// A bottom navigation bar following Forma Design System specs.
///
/// Displays a row of [FormaNavItem]s with an active indicator dot
/// above the selected item's icon.
class FormaBottomNav extends StatelessWidget {
  /// Creates a [FormaBottomNav].
  const new({
    super.key,
    required this.activeIndex,
    required this.onTap,
    required this.items,
    this.activeColor,
  });

  /// The index of the currently active item.
  final int activeIndex;

  /// Called when an item is tapped with the item's index.
  final void Function(int) onTap;

  /// Navigation items to display.
  final List<FormaNavItem> items;

  /// Tint for the active item's dot, icon, and label. Defaults to the theme's
  /// brand colour — override per role (e.g. brass for a Dom role, wine for a
  /// Sub role).
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;
    final activeTint = activeColor ?? colors.text.interactive;

    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: colors.surface.base,
        border: Border(
          top: BorderSide(color: colors.border.subtle, width: 0.5),
        ),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isActive = index == activeIndex;

          return Expanded(
            child: Semantics(
              label: item.label,
              selected: isActive,
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Active indicator dot
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(bottom: 5),
                      decoration: BoxDecoration(
                        color: isActive ? activeTint : Colors.transparent,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    if (item.iconWidget != null)
                      item.iconWidget!(isActive)
                    else
                      Icon(
                        item.icon,
                        color: isActive ? activeTint : colors.text.secondary,
                        size: 24,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: (isActive ? typo.navLabelStrong : typo.navLabel)
                          .copyWith(
                            color: isActive
                                ? activeTint
                                : colors.text.secondary,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
