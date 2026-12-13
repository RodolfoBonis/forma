import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A legacy colour contract whose every slot is [c] (required slots only).
FormaThemeExtension _legacy(Color c) => FormaThemeExtension(
  appBackground: c,
  cardBackground: c,
  primaryColor: c,
  primarySurface: c,
  primaryBorder: c,
  secondaryColor: c,
  secondarySurface: c,
  accentColor: c,
  accentSurface: c,
  textPrimary: c,
  textMuted: c,
  textHint: c,
  border: c,
  borderStrong: c,
  successColor: c,
  successSurface: c,
  successText: c,
  warningColor: c,
  warningSurface: c,
  warningText: c,
  urgencySurface: c,
  errorColor: c,
  errorSurface: c,
  errorText: c,
  infoSurface: c,
  infoText: c,
);

/// A distinct type scale (every role a different size) via [FormaTypeScale].
FormaTypeScale _scale() =>
    FormaTypeScale.fromLegacy(FormaTypographyExtension.fromFont('Nunito'))
        .copyWith(bodyMd: const TextStyle(fontSize: 99, fontFamily: 'Nunito'));

void main() {
  const seed = Color(0xFF336699);
  final legacy = _legacy(const Color(0xFF112233));

  group('FormaTheme.build typography', () {
    test('with `typography`: registers the scale and its toLegacy()', () {
      final scale = _scale();
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        typography: scale,
      );
      final forma = theme.extension<FormaThemeData>()!;
      expect(forma.typography, scale);
      // The legacy extension registered is exactly the scale's projection.
      final registered = theme.extension<FormaTypographyExtension>()!;
      expect(registered.body14, scale.toLegacy().body14);
      expect(registered.body14.fontSize, 99);
    });

    test('with `fontFamily`: registers fromFont + its FormaTypeScale', () {
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        fontFamily: 'Inter',
      );
      final forma = theme.extension<FormaThemeData>()!;
      final expectedLegacy = FormaTypographyExtension.fromFont('Inter');
      expect(
        theme.extension<FormaTypographyExtension>()!.displayHero,
        expectedLegacy.displayHero,
      );
      expect(forma.typography, FormaTypeScale.fromLegacy(expectedLegacy));
      expect(forma.typography.display.fontFamily, 'Inter');
      expect(forma.typography.display.fontSize, 52);
    });

    test('requires exactly one of typography/fontFamily (ArgumentError in '
        'every build mode)', () {
      // Neither: a hard ArgumentError, not an assert that vanishes in release.
      expect(
        () => FormaTheme.build(extension: legacy, seedColor: seed),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('exactly one'),
          ),
        ),
      );
      // Both.
      expect(
        () => FormaTheme.build(
          extension: legacy,
          seedColor: seed,
          typography: _scale(),
          fontFamily: 'packages/forma_theme_x/Inter',
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('exactly one'),
          ),
        ),
      );
    });

    test('context.forma exposes colours and typography together', () {
      final scale = _scale();
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        typography: scale,
      );
      final forma = theme.extension<FormaThemeData>()!;
      // Colours derived from the legacy contract via fromLegacy.
      expect(forma.colors.text.primary, legacy.textPrimary);
      expect(forma.typography.bodyMd.fontSize, 99);
    });
  });
}
