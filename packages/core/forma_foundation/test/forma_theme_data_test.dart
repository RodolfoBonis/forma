import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

FormaColors _uniform(Color c) {
  final tone = FormaFeedbackTone(solid: c, soft: c, onSoft: c);
  return FormaColors(
    bg: FormaBgColors(canvas: c, subtle: c),
    surface: FormaSurfaceColors(base: c, raised: c, sunken: c),
    text: FormaTextColors(
      primary: c,
      secondary: c,
      tertiary: c,
      disabled: c,
      brand: c,
      onBrand: c,
      onSecondary: c,
      onAccent: c,
      onDanger: c,
      interactive: c,
    ),
    border: FormaBorderColors(subtle: c, base: c, strong: c, focus: c),
    icon: FormaIconColors(base: c, muted: c, onBrand: c),
    brand: FormaBrandColors(
      base: c,
      hover: c,
      pressed: c,
      soft: c,
      softBorder: c,
      subtle: c,
    ),
    secondary: FormaSecondaryColors(base: c, soft: c),
    accent: FormaAccentColors(base: c, soft: c),
    feedback: FormaFeedbackColors(
      success: tone,
      warning: tone,
      danger: tone,
      info: tone,
    ),
  );
}

/// A uniform [FormaTypeScale] whose every role is [style].
FormaTypeScale _scale(TextStyle style) {
  return FormaTypeScale(
    display: style,
    headingXl: style,
    headingLg: style,
    headingMd: style,
    headingSm: style,
    titleLg: style,
    titleMd: style,
    titleSm: style,
    bodyLg: style,
    bodyMd: style,
    bodyMdStrong: style,
    bodySm: style,
    bodySmStrong: style,
    caption: style,
    captionStrong: style,
    overline: style,
    navLabel: style,
    navLabelStrong: style,
  );
}

/// The roomy shape/density, shared by the fixtures below.
const _shape = FormaShape(
  button: 16,
  input: 12,
  card: 16,
  chip: 999,
  dialog: 24,
);
const _density = FormaDensity(
  mode: FormaDensityMode.comfortable,
  buttonHeight: 56,
  buttonHeightSm: 44,
  inputHeight: 56,
  minTouchTarget: 48,
  fullWidthButtons: true,
);

/// Elevation/motion have no legacy contract, so the fixtures use the generated
/// core defaults.

const FormaElevation _elevation = FormaEffectsDefaults.elevation;
const FormaMotion _motion = FormaEffectsDefaults.motion;

/// Component tokens have no legacy contract, so the fixtures use the generated
/// core defaults.
final FormaComponents _components = FormaComponentDefaults.resolve(
  _uniform(const Color(0xFF000000)),
);

void main() {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);
  const s10 = TextStyle(fontSize: 10);
  const s20 = TextStyle(fontSize: 20);

  group('FormaThemeData', () {
    test('copyWith, lerp and equality carry colours, typography, shape, '
        'density, elevation and motion', () {
      // b differs from a on every field, including shape/density/elevation/
      // motion, so a lerp that ignored any field would fail the asserts.
      const shapeB = FormaShape(
        button: 8,
        input: 8,
        card: 12,
        chip: 999,
        dialog: 14,
      );
      const densityB = FormaDensity(
        mode: FormaDensityMode.compact,
        buttonHeight: 38,
        buttonHeightSm: 32,
        inputHeight: 38,
        minTouchTarget: 32,
        fullWidthButtons: false,
      );
      final elevationB = _elevation.copyWith(
        level1: const <BoxShadow>[BoxShadow(blurRadius: 99)],
      );

      final motionB = _motion.copyWith(base: const Duration(milliseconds: 480));
      final componentsB = _components.copyWith(
        badge: _components.badge.copyWith(
          labelSize: 20,
          labelWeight: FontWeight.w400,
        ),
      );
      final a = FormaThemeData(
        colors: _uniform(black),
        typography: _scale(s10),
        shape: _shape,
        density: _density,
        elevation: _elevation,
        motion: _motion,
        components: _components,
      );
      final b = FormaThemeData(
        colors: _uniform(white),
        typography: _scale(s20),
        shape: shapeB,
        density: densityB,
        elevation: elevationB,
        motion: motionB,
        components: componentsB,
      );
      expect(
        a,
        FormaThemeData(
          colors: _uniform(black),
          typography: _scale(s10),
          shape: _shape,
          density: _density,
          elevation: _elevation,
          motion: _motion,
          components: _components,
        ),
      );
      expect(
        a.copyWith(
          colors: _uniform(white),
          typography: _scale(s20),
          shape: shapeB,
          density: densityB,
          elevation: elevationB,
          motion: motionB,
          components: componentsB,
        ),
        b,
      );
      // copyWith replaces only what is given.
      expect(a.copyWith(typography: _scale(s20)).colors, _uniform(black));
      expect(a.copyWith(colors: _uniform(white)).typography, _scale(s10));
      expect(a.copyWith(shape: shapeB).density, _density);
      expect(a.copyWith(motion: motionB).elevation, _elevation);
      expect(a.copyWith(elevation: elevationB).components, _components);
      expect(a.copyWith(components: componentsB).motion, _motion);
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      // Typography lerps per role via TextStyle.lerp.
      expect(a.lerp(b, 0.5).typography.bodyMd.fontSize, 15);
      // Component tokens blend per slot: the badge label size lerps as a
      // double between the two ends.
      expect(
        a.lerp(b, 0.5).components.badge.labelSize,
        (_components.badge.labelSize + componentsB.badge.labelSize) / 2,
      );
      // Shape radii and density sizes blend between the two ends.
      expect(a.lerp(b, 0.5).shape.button, (_shape.button + shapeB.button) / 2);
      expect(
        a.lerp(b, 0.5).density.buttonHeight,
        (_density.buttonHeight + densityB.buttonHeight) / 2,
      );
      // Motion durations blend numerically; curves step at the midpoint.
      expect(
        a.lerp(b, 0.5).motion.base,
        Duration(
          milliseconds:
              (_motion.base.inMilliseconds + motionB.base.inMilliseconds) ~/ 2,
        ),
      );
      // The density mode steps at the midpoint: a's below 0.5, b's from 0.5.
      expect(a.lerp(b, 0.49).density.mode, _density.mode);
      expect(a.lerp(b, 0.5).density.mode, densityB.mode);
      expect(_density.mode, isNot(densityB.mode));
      // lerp(null) returns the receiver unchanged.
      expect(a.lerp(null, 0.5), a);
    });
  });

  group('context.forma', () {
    testWidgets('resolves when a FormaThemeData is registered', (tester) async {
      final colors = _uniform(const Color(0xFF123456));
      late FormaColors read;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: <ThemeExtension<dynamic>>[
              FormaThemeData(
                colors: colors,
                typography: _scale(s10),
                shape: _shape,
                density: _density,
                elevation: _elevation,
                motion: _motion,
                components: _components,
              ),
            ],
          ),
          home: Builder(
            builder: (context) {
              read = context.forma.colors;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read.bg.canvas, const Color(0xFF123456));
      expect(read, colors);
    });

    testWidgets('throws an actionable error when absent', (tester) async {
      Object? caught;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              try {
                context.forma;
              } on Object catch (e) {
                caught = e;
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(caught, isA<FlutterError>());
      final message = caught.toString();
      expect(message, contains('No FormaThemeData found'));
      // The message must tell the developer how to fix it: wrap the app in a
      // Forma brand theme.
      expect(message, contains('Forma brand theme'));
      expect(message, contains('MaterialApp(theme:'));
    });
  });
}
