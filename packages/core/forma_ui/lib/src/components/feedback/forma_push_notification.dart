import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A push notification preview banner following Forma Design System specs.
///
/// Resembles an iOS/Android system push notification with app icon,
/// app name, timestamp, and message body.
class FormaPushNotification extends StatelessWidget {
  /// Creates a [FormaPushNotification].
  const new({
    super.key,
    required this.appName,
    required this.body,
    this.appIcon,
    this.timestamp = 'agora',
  });

  /// The name of the app displayed in the header.
  final String appName;

  /// The notification message body.
  final String body;

  /// Optional app icon widget. Defaults to a colored circle with the
  /// first letter of [appName].
  final Widget? appIcon;

  /// Timestamp label displayed next to the app name.
  final String timestamp;

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;
    final typo = forma.typography;

    return Container(
      padding: const EdgeInsets.all(FormaSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface.base,
        borderRadius: BorderRadius.circular(FormaRadius.cardLg),
        border: Border.all(color: colors.border.subtle, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _buildAppIcon(
                colors,
                typo,
                forma.components.pushNotification.iconForeground,
              ),
              const SizedBox(width: FormaSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appName,
                      style: typo.bodyMdStrong.copyWith(
                        color: colors.text.primary,
                      ),
                    ),
                    Text(
                      timestamp,
                      style: typo.caption.copyWith(
                        color: colors.text.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FormaSpacing.sm),
          Text(body, style: typo.bodySm.copyWith(color: colors.text.primary)),
        ],
      ),
    );
  }

  Widget _buildAppIcon(
    FormaColors colors,
    FormaTypeScale typo,
    Color iconForeground,
  ) {
    if (appIcon != null) return SizedBox(width: 44, height: 44, child: appIcon);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colors.brand.base,
        borderRadius: BorderRadius.circular(FormaRadius.small),
      ),
      alignment: Alignment.center,
      child: Text(
        appName.isNotEmpty ? appName[0].toUpperCase() : '',
        style: typo.titleLg.copyWith(color: iconForeground),
      ),
    );
  }
}
