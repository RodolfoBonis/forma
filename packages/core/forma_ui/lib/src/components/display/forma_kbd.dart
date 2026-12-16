import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A small keycap chip that renders a keyboard shortcut (e.g. `⌘K`, `Esc`).
///
/// Styled like a physical key: a subtle border (`colors.border.subtle`), the
/// page-background fill (`colors.bg.canvas`) and a compact monospace-ish
/// caption. Used inside menus and the command palette to hint at shortcuts.
class FormaKbd extends StatelessWidget {
  /// Creates a [FormaKbd] showing [keys] (e.g. `'⌘K'` or `'Ctrl+S'`).
  const new(this.keys, {super.key});

  /// The shortcut text rendered inside the keycap.
  final String keys;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;

    return Semantics(
      label: keys,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: FormaSpacing.sm,
          vertical: 2,
        ),
        constraints: const BoxConstraints(minWidth: 20),
        decoration: BoxDecoration(
          color: colors.bg.canvas,
          borderRadius: const BorderRadius.all(
            Radius.circular(FormaRadius.subtle),
          ),
          border: Border.all(color: colors.border.subtle),
        ),
        child: Text(
          keys,
          textAlign: TextAlign.center,
          style: forma.typography.captionStrong.copyWith(
            color: colors.text.secondary,
            fontFamily: 'monospace',
            fontFamilyFallback: const ['Menlo', 'Courier'],
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
