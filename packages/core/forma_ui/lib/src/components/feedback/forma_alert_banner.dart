import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Alert severity variant for [FormaAlertBanner].
enum FormaAlertVariant {
  /// Positive confirmation — green tones.
  success,

  /// Non-blocking caution — yellow tones.
  warning,

  /// Destructive / error state — red tones.
  error,

  /// Neutral informational — indigo tones.
  info,

  /// High-priority urgency — warm tones.
  urgency,
}

/// An alert banner following Forma Design System specs.
///
/// Displays a tinted message strip with an optional leading [icon].
class FormaAlertBanner extends StatelessWidget {
  /// Creates a [FormaAlertBanner].
  const new({
    super.key,
    required this.message,
    required this.variant,
    this.icon,
  });

  /// The alert message text.
  final String message;

  /// The severity variant controlling colors.
  final FormaAlertVariant variant;

  /// Optional leading icon widget.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    // The `urgency` variant reads `urgencySurface`, a domain-specific legacy
    // slot with no v4 equivalent (marked `legacyOnly` in the contract). Every
    // other colour comes from the v4 `FormaColors`; this one slot keeps the
    // legacy extension until it is retired in v5.
    final legacy = Theme.of(context).extension<FormaThemeExtension>()!;
    final colors = _resolveColors(forma.colors, legacy);

    return Semantics(
      label: message,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: colors.background,
          border: Border.all(color: colors.border, width: 1),
          borderRadius: BorderRadius.circular(FormaRadius.small),
        ),
        child: Row(
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 12)],
            Expanded(
              child: Text(
                message,
                style: forma.typography.bodyMd.copyWith(color: colors.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _AlertColors _resolveColors(FormaColors colors, FormaThemeExtension legacy) {
    return switch (variant) {
      FormaAlertVariant.success => _AlertColors(
        background: colors.feedback.success.soft,
        border: colors.feedback.success.solid.withValues(alpha: 0.5),
        text: colors.feedback.success.onSoft,
      ),
      FormaAlertVariant.warning => _AlertColors(
        background: colors.feedback.warning.soft,
        border: colors.feedback.warning.solid.withValues(alpha: 0.5),
        text: colors.feedback.warning.onSoft,
      ),
      FormaAlertVariant.error => _AlertColors(
        background: colors.feedback.danger.soft,
        border: colors.feedback.danger.solid.withValues(alpha: 0.5),
        text: colors.feedback.danger.onSoft,
      ),
      FormaAlertVariant.info => _AlertColors(
        background: colors.feedback.info.soft,
        border: colors.feedback.info.onSoft.withValues(alpha: 0.3),
        text: colors.feedback.info.onSoft,
      ),
      FormaAlertVariant.urgency => _AlertColors(
        background: legacy.urgencySurface,
        border: colors.feedback.warning.solid.withValues(alpha: 0.5),
        text: colors.feedback.warning.onSoft,
      ),
    };
  }
}

class _AlertColors {
  const new({
    required this.background,
    required this.border,
    required this.text,
  });

  final Color background;
  final Color border;
  final Color text;
}
