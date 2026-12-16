import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A styled time picker field that opens [showTimePicker] on tap.
///
/// Displays the selected [value] formatted as HH:mm, or a placeholder
/// when no time is selected.
class FormaTimePicker extends StatelessWidget {
  /// Creates a [FormaTimePicker].
  const new({this.label, this.value, this.onChanged, super.key});

  /// Overline label displayed above the field.
  final String? label;

  /// Currently selected time.
  final TimeOfDay? value;

  /// Called when the user picks a new time.
  final ValueChanged<TimeOfDay>? onChanged;

  static const double _minHeight = 56;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;
    final displayText = value != null ? value!.format(context) : '--:--';

    final field = Semantics(
      button: true,
      label: label ?? 'Time picker',
      child: GestureDetector(
        onTap: () => _pickTime(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: _minHeight),
          padding: const EdgeInsets.symmetric(horizontal: FormaSpacing.base),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(
              Radius.circular(FormaRadius.input),
            ),
            border: Border.all(color: colors.border.subtle, width: 0.5),
          ),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  displayText,
                  style: typo.bodyLg.copyWith(
                    color: value != null
                        ? colors.text.primary
                        : colors.text.tertiary,
                  ),
                ),
              ),
              Icon(Icons.access_time, color: colors.text.secondary, size: 20),
            ],
          ),
        ),
      ),
    );

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label!.toUpperCase(),
          style: typo.overline.copyWith(color: colors.text.secondary),
        ),
        const SizedBox(height: FormaSpacing.xs),
        field,
      ],
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: value ?? TimeOfDay.now(),
    );
    if (picked != null) {
      onChanged?.call(picked);
    }
  }
}
