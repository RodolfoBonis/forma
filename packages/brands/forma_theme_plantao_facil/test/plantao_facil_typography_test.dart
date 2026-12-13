import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_plantao_facil/theme/pf_type_scale.g.dart';
import 'package:material_ui/material_ui.dart';

/// The Inter type scale `FormaTypographyExtension.fromFont('Inter')` produced
/// on develop (size, weight, tracking). Kept as an explicit table here so a
/// drift in the generated scale is caught, rather than derived from the code
/// under test.
void main() {
  const scale = PfTypeScale.scale;

  group('plantao_facil typography', () {
    final expected = <(String, TextStyle, double, FontWeight, double?)>[
      ('display', scale.display, 52, FontWeight.w700, null),
      ('headingXl', scale.headingXl, 34, FontWeight.w700, null),
      ('headingLg', scale.headingLg, 26, FontWeight.w700, null),
      ('headingMd', scale.headingMd, 22, FontWeight.w700, null),
      ('headingSm', scale.headingSm, 20, FontWeight.w700, null),
      ('titleLg', scale.titleLg, 18, FontWeight.w700, null),
      ('titleMd', scale.titleMd, 16, FontWeight.w700, null),
      ('titleSm', scale.titleSm, 15, FontWeight.w600, null),
      ('bodyLg', scale.bodyLg, 16, FontWeight.w400, null),
      ('bodyMd', scale.bodyMd, 14, FontWeight.w400, null),
      ('bodyMdStrong', scale.bodyMdStrong, 14, FontWeight.w500, null),
      ('bodySm', scale.bodySm, 13, FontWeight.w400, null),
      ('bodySmStrong', scale.bodySmStrong, 13, FontWeight.w600, null),
      ('caption', scale.caption, 12, FontWeight.w400, null),
      ('captionStrong', scale.captionStrong, 12, FontWeight.w500, null),
      ('overline', scale.overline, 10, FontWeight.w500, 0.8),
      ('navLabel', scale.navLabel, 10, FontWeight.w400, null),
      ('navLabelStrong', scale.navLabelStrong, 10, FontWeight.w600, null),
    ];

    for (final (name, style, size, weight, tracking) in expected) {
      test('$name = Inter ${size.toInt()} w${weight.value}', () {
        expect(
          style.fontFamily,
          'packages/forma_theme_plantao_facil/Inter',
          reason: '$name family',
        );
        expect(style.fontSize, size, reason: '$name size');
        expect(style.fontWeight, weight, reason: '$name weight');
        expect(style.letterSpacing, tracking, reason: '$name tracking');
        // No line height (fromFont produced none for Inter).
        expect(style.height, isNull, reason: '$name height');
        // Inter does not opt into a wght axis (com.forma.weightAxis), so
        // fontWeight overrides keep working; no FontVariation is emitted.
        expect(style.fontVariations, isNull, reason: '$name no wght axis');
      });
    }

    test('each legacy slot equals its mapped role', () {
      final legacy = scale.toLegacy();
      expect(legacy.displayHero, scale.display, reason: 'displayHero');
      expect(legacy.h1, scale.headingXl, reason: 'h1');
      expect(legacy.h2, scale.headingLg, reason: 'h2');
      expect(legacy.h3, scale.headingMd, reason: 'h3');
      expect(legacy.h4, scale.headingSm, reason: 'h4');
      expect(legacy.title18, scale.titleLg, reason: 'title18');
      expect(legacy.title16, scale.titleMd, reason: 'title16');
      expect(legacy.title15, scale.titleSm, reason: 'title15');
      expect(legacy.body16, scale.bodyLg, reason: 'body16');
      expect(legacy.body14, scale.bodyMd, reason: 'body14');
      expect(legacy.body14Medium, scale.bodyMdStrong, reason: 'body14Medium');
      expect(legacy.body13, scale.bodySm, reason: 'body13');
      expect(legacy.body13Bold, scale.bodySmStrong, reason: 'body13Bold');
      expect(legacy.caption12, scale.caption, reason: 'caption12');
      expect(legacy.caption12Med, scale.captionStrong, reason: 'caption12Med');
      expect(legacy.overline10, scale.overline, reason: 'overline10');
      expect(legacy.nav10, scale.navLabel, reason: 'nav10');
      expect(legacy.nav10Bold, scale.navLabelStrong, reason: 'nav10Bold');
    });

    testWidgets('theme exposes context.forma.typography', (tester) async {
      late FormaTypeScale read;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlantaoFacilTheme.light,
          home: Builder(
            builder: (context) {
              read = context.forma.typography;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read, scale);
    });

    testWidgets('a fontWeight override wins — Inter sets no wght axis', (
      tester,
    ) async {
      // Regression guard: if Inter ever opts into com.forma.weightAxis, the
      // theme's text styles would carry a wght FontVariation that beats an
      // explicit fontWeight, silently ignoring every `copyWith(fontWeight:)`
      // and raw `TextStyle(fontWeight:)` override in components and app code.
      late TextStyle base;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlantaoFacilTheme.light,
          home: Builder(
            builder: (context) {
              base = Theme.of(context).textTheme.bodyMedium!;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(base.fontVariations ?? const <FontVariation>[], isEmpty);
      final overridden = base.merge(
        const TextStyle(fontWeight: FontWeight.w600),
      );
      expect(overridden.fontWeight, FontWeight.w600);
      expect(overridden.fontVariations ?? const <FontVariation>[], isEmpty);
    });

    test('copyWith(fontFamily:) replaces the family cleanly (no package '
        'prefix)', () {
      // Regression: a stored `package:` would re-prefix an overridden family to
      // `packages/forma_theme_plantao_facil/monospace`. The resolved family string carries no separate
      // package, so a `copyWith(fontFamily:)` lands exactly as written — this
      // is what keeps FormaKbd's monospace keycap working on the Inter brands.
      expect(
        scale.bodyMd.copyWith(fontFamily: 'monospace').fontFamily,
        'monospace',
      );
    });

    testWidgets('a family override survives a merge under the theme', (
      tester,
    ) async {
      late TextStyle resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlantaoFacilTheme.light,
          home: Builder(
            builder: (context) {
              final base = context.forma.typography.bodyMd;
              resolved = base.merge(const TextStyle(fontFamily: 'monospace'));
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved.fontFamily, 'monospace');
    });
  });
}
