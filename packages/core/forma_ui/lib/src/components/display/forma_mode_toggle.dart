import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A two-option segmented toggle following Forma Design System specs.
///
/// Exactly two [options] must be provided.
class FormaModeToggle extends StatelessWidget {
  /// Creates a [FormaModeToggle].
  const new({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(
         options.length == 2,
         'FormaModeToggle requires exactly 2 options',
       );

  /// The two option labels.
  final List<String> options;

  /// Index of the currently selected option (0 or 1).
  final int selectedIndex;

  /// Called when the selection changes.
  final void Function(int) onChanged;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;
    final tokens = forma.components.modeToggle;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.bg.canvas,
        border: Border.all(color: colors.border.subtle),
        borderRadius: BorderRadius.circular(FormaRadius.large),
      ),
      child: Row(
        children: List.generate(options.length, (index) {
          final isSelected = index == selectedIndex;

          return Expanded(
            child: Semantics(
              label: options[index],
              selected: isSelected,
              button: true,
              child: GestureDetector(
                onTap: () => onChanged(index),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? colors.brand.base : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    options[index],
                    style: (isSelected ? typo.bodyMdStrong : typo.bodyMd)
                        .copyWith(
                          color: isSelected
                              ? tokens.selectedLabelColor
                              : colors.text.secondary,
                          // Applied as a plain fontWeight (see
                          // FormaModeToggleTokens): never a pinned `wght`
                          // FontVariation.
                          fontWeight: isSelected
                              ? tokens.selectedLabelWeight
                              : tokens.labelWeight,
                        ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
