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

  group('FormaTheme.build shape & density', () {
    // A v4 pair whose density is `compact` (so `visualDensity` is unambiguous)
    // and whose radii differ from the mobile default.
    const v4Shape = FormaShape(
      button: 2,
      input: 3,
      card: 4,
      chip: 5,
      dialog: 6,
    );
    const v4Density = FormaDensity(
      mode: FormaDensityMode.compact,
      buttonHeight: 40,
      buttonHeightSm: 32,
      inputHeight: 40,
      minTouchTarget: 36,
      fullWidthButtons: false,
    );

    test('the v4 pair is registered as-is, projected to the legacy extension, '
        'and drives visualDensity', () {
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        fontFamily: 'Inter',
        formaShape: v4Shape,
        formaDensity: v4Density,
      );
      final forma = theme.extension<FormaThemeData>()!;
      expect(forma.shape, v4Shape);
      expect(forma.density, v4Density);

      // The registered legacy extension equals toLegacy field by field.
      final registered = theme.extension<FormaShapeExtension>()!;
      final expected = v4Shape.toLegacy(v4Density);
      expect(registered.buttonRadius, expected.buttonRadius);
      expect(registered.inputRadius, expected.inputRadius);
      expect(registered.cardRadius, expected.cardRadius);
      expect(registered.chipRadius, expected.chipRadius);
      expect(registered.dialogRadius, expected.dialogRadius);
      expect(registered.buttonHeight, expected.buttonHeight);
      expect(registered.buttonHeightSmall, expected.buttonHeightSmall);
      expect(registered.inputHeight, expected.inputHeight);
      expect(registered.minTouchTarget, expected.minTouchTarget);
      expect(registered.expandButtons, expected.expandButtons);
      expect(registered.visualDensity, expected.visualDensity);

      expect(theme.visualDensity, v4Density.visualDensity);
      expect(theme.visualDensity, VisualDensity.compact);
    });

    test('no shape arguments uses the mobile values', () {
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        fontFamily: 'Inter',
      );
      final forma = theme.extension<FormaThemeData>()!;
      expect(forma.shape, FormaShape.fromLegacy(FormaShapeExtension.mobile));
      expect(
        forma.density,
        FormaDensity.fromLegacy(FormaShapeExtension.mobile),
      );
      expect(
        theme.extension<FormaShapeExtension>()!.visualDensity,
        FormaShapeExtension.mobile.visualDensity,
      );
      expect(theme.visualDensity, FormaShapeExtension.mobile.visualDensity);
    });

    test('a legacy density outside the contract modes is preserved, not '
        'collapsed by the lossy FormaDensity.fromLegacy', () {
      // A custom density that is neither standard nor compact. The lossy
      // FormaDensity.fromLegacy would map it to comfortable -> standard, so
      // reading visualDensity off the v4 density would silently drop it.
      const custom = VisualDensity(horizontal: 1, vertical: 1);
      final shape = FormaShapeExtension.mobile.copyWith(visualDensity: custom);
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        fontFamily: 'Inter',
        shape: shape,
      );
      // Both the ThemeData density and the registered legacy extension agree
      // with the input custom density.
      expect(theme.visualDensity, custom);
      expect(theme.extension<FormaShapeExtension>()!.visualDensity, custom);
    });

    test('a lone formaShape throws ArgumentError', () {
      expect(
        () => FormaTheme.build(
          extension: legacy,
          seedColor: seed,
          fontFamily: 'Inter',
          formaShape: v4Shape,
        ),
        throwsArgumentError,
      );
    });

    test('a lone formaDensity throws ArgumentError', () {
      expect(
        () => FormaTheme.build(
          extension: legacy,
          seedColor: seed,
          fontFamily: 'Inter',
          formaDensity: v4Density,
        ),
        throwsArgumentError,
      );
    });

    test('the legacy shape together with the v4 pair throws ArgumentError', () {
      expect(
        () => FormaTheme.build(
          extension: legacy,
          seedColor: seed,
          fontFamily: 'Inter',
          shape: FormaShapeExtension.mobile,
          formaShape: v4Shape,
          formaDensity: v4Density,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FormaTheme.build elevation & motion', () {
    test(
      'no elevation/motion arguments register the generated core defaults',
      () {
        final theme = FormaTheme.build(
          extension: legacy,
          seedColor: seed,
          fontFamily: 'Inter',
        );
        final forma = theme.extension<FormaThemeData>()!;
        expect(forma.elevation, FormaEffectsDefaults.elevation);
        expect(forma.motion, FormaEffectsDefaults.motion);
      },
    );

    test('formaElevation/formaMotion are registered as given', () {
      final elevation = FormaEffectsDefaults.elevation.copyWith(
        level1: const <BoxShadow>[BoxShadow(blurRadius: 99)],
      );
      final motion = FormaEffectsDefaults.motion.copyWith(
        base: const Duration(milliseconds: 777),
      );
      final theme = FormaTheme.build(
        extension: legacy,
        seedColor: seed,
        fontFamily: 'Inter',
        formaElevation: elevation,
        formaMotion: motion,
      );
      final forma = theme.extension<FormaThemeData>()!;
      expect(forma.elevation, elevation);
      expect(forma.elevation.level1.single.blurRadius, 99);
      expect(forma.motion, motion);
      expect(forma.motion.base, const Duration(milliseconds: 777));
      // The defaults are not silently used when a value is supplied.
      expect(forma.elevation, isNot(FormaEffectsDefaults.elevation));
    });
  });
}
