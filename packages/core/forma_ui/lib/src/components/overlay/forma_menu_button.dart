import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_ui/src/components/display/forma_kbd.dart';
import 'package:material_ui/material_ui.dart';

/// A single entry in a [FormaMenuButton] menu, or a divider.
class FormaMenuItem {
  /// Creates a selectable menu item.
  const new({
    required this.label,
    required this.onTap,
    this.icon,
    this.destructive = false,
    this.enabled = true,
    this.shortcut,
  }) : isDivider = false;

  /// Creates a non-interactive divider between groups of items.
  const new divider()
    : label = '',
      onTap = _noop,
      icon = null,
      destructive = false,
      enabled = false,
      shortcut = null,
      isDivider = true;

  /// Item label.
  final String label;

  /// Selection callback.
  final VoidCallback onTap;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether the item uses the destructive treatment (the theme's
  /// `feedback.danger.solid`).
  final bool destructive;

  /// Whether the item can be selected.
  final bool enabled;

  /// Optional trailing shortcut hint (rendered as a [FormaKbd]).
  final String? shortcut;

  /// Whether this item is a divider rather than a selectable row.
  final bool isDivider;

  static void _noop() {}
}

/// A compact dropdown menu triggered by an icon button or a custom [builder].
///
/// Built on Material's [MenuAnchor] for free keyboard traversal and dismissal.
/// Items render at a compact 34px row height, with an optional icon, a shortcut
/// hint, and a destructive style in the theme's `feedback.danger.solid`.
class FormaMenuButton extends StatelessWidget {
  /// Creates a [FormaMenuButton].
  const new({
    required this.items,
    this.icon = Icons.more_horiz,
    this.tooltip,
    this.builder,
    super.key,
  });

  /// The menu entries (items and dividers).
  final List<FormaMenuItem> items;

  /// Icon for the default trigger button. Ignored when [builder] is provided.
  final IconData icon;

  /// Tooltip for the default trigger button.
  final String? tooltip;

  /// Builds a custom trigger. Receives an `open` callback to toggle the menu.
  final Widget Function(BuildContext context, VoidCallback open)? builder;

  @override
  Widget build(BuildContext context) {
    final colors = context.forma.colors;

    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color>(colors.surface.raised),
        surfaceTintColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        padding: const WidgetStatePropertyAll<EdgeInsets>(
          EdgeInsets.symmetric(vertical: FormaSpacing.xs),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(FormaRadius.small),
            ),
            side: BorderSide(color: colors.border.subtle),
          ),
        ),
      ),
      menuChildren: [
        for (final item in items)
          if (item.isDivider)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: FormaSpacing.xs),
              child: Divider(
                height: 1,
                thickness: 1,
                color: colors.border.subtle,
              ),
            )
          else
            _MenuRow(item: item),
      ],
      builder: (context, controller, _) {
        void toggle() {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        }

        if (builder != null) {
          return builder!(context, toggle);
        }

        return Semantics(
          button: true,
          label: tooltip ?? 'Mais opções',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: IconButton(
              icon: Icon(icon, size: 20),
              color: colors.text.secondary,
              tooltip: tooltip,
              visualDensity: VisualDensity.compact,
              onPressed: toggle,
            ),
          ),
        );
      },
    );
  }
}

class _MenuRow extends StatelessWidget {
  const new({required this.item});

  final FormaMenuItem item;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final foreground = !item.enabled
        ? colors.text.tertiary
        : item.destructive
        ? colors.feedback.danger.solid
        : colors.text.primary;

    return MenuItemButton(
      onPressed: item.enabled ? item.onTap : null,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(Size(160, 34)),
        fixedSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(34)),
        padding: const WidgetStatePropertyAll<EdgeInsets>(
          EdgeInsets.symmetric(horizontal: FormaSpacing.md),
        ),
        overlayColor: WidgetStatePropertyAll<Color>(
          (item.destructive ? colors.feedback.danger.solid : colors.brand.base)
              .withValues(alpha: 0.08),
        ),
      ),
      // No Expanded/Spacer here: MenuAnchor wraps items in an IntrinsicWidth,
      // which cannot measure flex children. A fixed gap right-pads the shortcut
      // while the row still sizes to its content.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.icon != null) ...[
            Icon(item.icon, size: 18, color: foreground),
            const SizedBox(width: FormaSpacing.md),
          ],
          Text(
            item.label,
            style: forma.typography.bodyMd.copyWith(color: foreground),
          ),
          if (item.shortcut != null) ...[
            const SizedBox(width: FormaSpacing.xl),
            FormaKbd(item.shortcut!),
          ],
        ],
      ),
    );
  }
}
