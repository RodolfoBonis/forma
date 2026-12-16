import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A single step in a [FormaTimeline].
class FormaTimelineStep {
  /// Creates a [FormaTimelineStep].
  const new({required this.label, required this.timing});

  /// Description of what happens at this step.
  final String label;

  /// When this step occurs (e.g. "Imediato", "Em segundos").
  final String timing;
}

/// An event timeline widget following Forma Design System specs.
///
/// Displays a titled list of [steps] with bullet indicators and
/// timing labels aligned to the right.
class FormaTimeline extends StatelessWidget {
  /// Creates a [FormaTimeline].
  const new({super.key, required this.title, required this.steps});

  /// The title displayed above the step list.
  final String title;

  /// The timeline steps to display.
  final List<FormaTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;

    return Container(
      padding: const EdgeInsets.all(FormaSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface.base,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.subtle, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: typo.titleMd.copyWith(color: colors.text.primary)),
          const SizedBox(height: FormaSpacing.md),
          for (int i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: FormaSpacing.sm),
            _buildStep(steps[i], colors, typo),
          ],
        ],
      ),
    );
  }

  Widget _buildStep(
    FormaTimelineStep step,
    FormaColors colors,
    FormaTypeScale typo,
  ) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: colors.brand.base,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: FormaSpacing.sm),
        Expanded(
          child: Text(
            step.label,
            style: typo.bodyMd.copyWith(color: colors.text.primary),
          ),
        ),
        Text(
          step.timing,
          style: typo.caption.copyWith(color: colors.text.secondary),
          textAlign: TextAlign.right,
        ),
      ],
    );
  }
}
