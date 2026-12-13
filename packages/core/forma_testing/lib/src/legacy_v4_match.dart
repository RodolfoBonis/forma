import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';

/// Asserts that every legacy [FormaThemeExtension] slot equals the v4
/// [FormaColors] token it maps to, per the Forma v4 legacy mapping.
///
/// The legacy holder is generated from the same v4 values, so this pins the
/// two contracts together for each brand × mode. The five optional legacy
/// slots are compared through their `resolved*` getters (the effective value a
/// component sees). The domain-specific `urgencySurface` has no v4 token and is
/// not checked.
void expectLegacyMatchesV4(FormaThemeExtension legacy, FormaColors v4) {
  // Backgrounds & surfaces.
  expect(legacy.appBackground, v4.bg.canvas, reason: 'appBackground');
  expect(legacy.cardBackground, v4.surface.base, reason: 'cardBackground');
  expect(
    legacy.resolvedSurfaceElevated,
    v4.surface.raised,
    reason: 'surfaceElevated',
  );

  // Brand.
  expect(legacy.primaryColor, v4.brand.base, reason: 'primaryColor');
  expect(legacy.resolvedPrimaryHover, v4.brand.hover, reason: 'primaryHover');
  expect(legacy.resolvedPrimaryPress, v4.brand.pressed, reason: 'primaryPress');
  expect(legacy.primarySurface, v4.brand.soft, reason: 'primarySurface');
  expect(legacy.primaryBorder, v4.brand.softBorder, reason: 'primaryBorder');
  expect(
    legacy.resolvedPrimarySubtle,
    v4.brand.subtle,
    reason: 'primarySubtle',
  );
  expect(legacy.resolvedOnPrimary, v4.text.onBrand, reason: 'onPrimary');

  // Secondary & accent.
  expect(legacy.secondaryColor, v4.secondary.base, reason: 'secondaryColor');
  expect(
    legacy.secondarySurface,
    v4.secondary.soft,
    reason: 'secondarySurface',
  );
  expect(legacy.accentColor, v4.accent.base, reason: 'accentColor');
  expect(legacy.accentSurface, v4.accent.soft, reason: 'accentSurface');

  // Text.
  expect(legacy.textPrimary, v4.text.primary, reason: 'textPrimary');
  expect(legacy.textMuted, v4.text.secondary, reason: 'textMuted');
  expect(legacy.textHint, v4.text.tertiary, reason: 'textHint');

  // Borders.
  expect(legacy.border, v4.border.base, reason: 'border');
  expect(legacy.borderStrong, v4.border.strong, reason: 'borderStrong');

  // Feedback.
  expect(
    legacy.successColor,
    v4.feedback.success.solid,
    reason: 'successColor',
  );
  expect(
    legacy.successSurface,
    v4.feedback.success.soft,
    reason: 'successSurface',
  );
  expect(legacy.successText, v4.feedback.success.onSoft, reason: 'successText');
  expect(
    legacy.warningColor,
    v4.feedback.warning.solid,
    reason: 'warningColor',
  );
  expect(
    legacy.warningSurface,
    v4.feedback.warning.soft,
    reason: 'warningSurface',
  );
  expect(legacy.warningText, v4.feedback.warning.onSoft, reason: 'warningText');
  expect(legacy.errorColor, v4.feedback.danger.solid, reason: 'errorColor');
  expect(legacy.errorSurface, v4.feedback.danger.soft, reason: 'errorSurface');
  expect(legacy.errorText, v4.feedback.danger.onSoft, reason: 'errorText');
  expect(legacy.infoSurface, v4.feedback.info.soft, reason: 'infoSurface');
  expect(legacy.infoText, v4.feedback.info.onSoft, reason: 'infoText');
}
