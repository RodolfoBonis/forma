import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';
import 'package:forma_theme_gestalar/theme/gestalar_semantic_colors.g.dart';
import 'package:forma_theme_gestalar/theme/gestalar_type_scale.g.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.x contrast ratio between two opaque colours, using Flutter's own
/// relative-luminance computation (the same the app runs at).
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

String _pkgFamily(String family) => 'packages/forma_theme_gestalar/$family';

/// Reads the hand-written `brand.hover` hex from a Gestalar mode JSON file.
///
/// The test runs with the package root as its working directory, so `tokens/`
/// sits three levels up.
String _hoverHex(String mode) {
  final file = File('../../../tokens/brands/gestalar/modes/$mode.json');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  final brand = json['brand']! as Map<String, Object?>;
  final hover = brand['hover']! as Map<String, Object?>;
  final value = hover[r'$value']! as Map<String, Object?>;
  return value['hex']! as String;
}

/// The opaque ARGB integer a `#RRGGBB` hex maps to.
int _argbFromHex(String hex) =>
    0xFF000000 | int.parse(hex.replaceFirst('#', ''), radix: 16);

void main() {
  group('alertBanner.urgencySurface (per-mode component token)', () {
    test('light = GestalarColors.peach100 (#FFEBDD), dark = terracotta900 '
        '(#52281D)', () {
      final light = GestalarTheme.light
          .extension<FormaThemeData>()!
          .components
          .alertBanner
          .urgencySurface;
      final dark = GestalarTheme.dark
          .extension<FormaThemeData>()!
          .components
          .alertBanner
          .urgencySurface;
      expect(light, GestalarColors.peach100);
      expect(dark, GestalarColors.terracotta900);
      expect(light, const Color(0xFFFFEBDD));
      expect(dark, const Color(0xFF52281D));
      expect(light, isNot(dark));
    });
  });

  group('Gestalar Material customisation (engine spec)', () {
    final ref = ThemeData(useMaterial3: true);
    final cases = <(String, ThemeData, GestalarThemeExtension)>[
      ('light', GestalarTheme.light, GestalarTheme.lightTokens),
      ('dark', GestalarTheme.dark, GestalarTheme.darkTokens),
    ];

    for (final (name, theme, tokens) in cases) {
      final forma = theme.extension<FormaThemeData>()!;
      final colors = forma.colors;

      test('$name maps the scheme (secondaryColor as secondary)', () {
        final s = theme.colorScheme;
        expect(s.primary, colors.brand.base);
        expect(s.secondary, colors.secondary.base);
        expect(s.surface, colors.surface.base);
        expect(s.surfaceContainer, colors.surface.raised);
      });

      test('$name checkbox radius is 6 with the strong-border side', () {
        final shape = theme.checkboxTheme.shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(6));
        expect(theme.checkboxTheme.side?.color, colors.border.strong);
        expect(theme.checkboxTheme.side?.width, 1.5);
      });

      test('$name focus colour comes from the brand focus border', () {
        expect(theme.focusColor, tokens.borderFocus.withValues(alpha: 0.12));
        // The v4 focus border carries the same colour.
        expect(
          theme.focusColor,
          forma.colors.border.focus.withValues(alpha: 0.12),
        );
      });

      test('$name paints the surface overlays', () {
        expect(theme.canvasColor, colors.bg.canvas);
        expect(theme.dividerColor, colors.border.base);
        expect(theme.hoverColor, colors.text.primary.withValues(alpha: 0.04));
        expect(theme.dividerTheme.color, colors.border.base);
        expect(theme.textSelectionTheme.cursorColor, colors.brand.base);
      });

      test('$name themes the bottom sheet, snackbar and progress', () {
        expect(theme.bottomSheetTheme.backgroundColor, colors.surface.raised);
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
        expect(theme.snackBarTheme.backgroundColor, colors.surface.raised);
        expect(theme.progressIndicatorTheme.color, colors.brand.base);
      });

      test('$name dialog is themed at the default elevation', () {
        expect(theme.dialogTheme.backgroundColor, colors.surface.base);
        expect(theme.dialogTheme.elevation, isNull);
      });

      test('$name keeps the default splash and sets no '
          'tooltip/scrollbar/menu/popup theme', () {
        expect(theme.splashFactory, ref.splashFactory);
        expect(theme.tooltipTheme, const TooltipThemeData());
        expect(theme.scrollbarTheme, const ScrollbarThemeData());
        expect(theme.popupMenuTheme, const PopupMenuThemeData());
        expect(theme.menuTheme, const MenuThemeData());
      });

      test('$name keeps its TextTheme raw (unmerged)', () {
        final body = theme.textTheme.bodyMedium!;
        expect(body.decoration, isNull);
        expect(body.decorationColor, isNull);
      });
    }
  });

  final themes = <(String, ThemeData, Brightness)>[
    ('light', GestalarTheme.light, Brightness.light),
    ('dark', GestalarTheme.dark, Brightness.dark),
  ];

  group('GestalarTheme', () {
    for (final (name, theme, brightness) in themes) {
      test('$name registers all Forma + Gestalar extensions', () {
        expect(theme.brightness, brightness);
        final forma = theme.extension<FormaThemeData>()!;
        expect(forma.shape.chip, 999);
        expect(forma.shape.button, 16);
        expect(forma.density.minTouchTarget, 44);
        expect(forma.density.visualDensity, VisualDensity.standard);
        expect(theme.extension<GestalarThemeExtension>(), isNotNull);
      });

      test('$name exposes distinct v4 brand interaction states', () {
        final b = theme.extension<FormaThemeData>()!.colors.brand;
        expect(b.hover, isNot(b.base));
        expect(b.pressed, isNot(b.base));
      });

      test('$name uses the Gestalar shape (mobile, 44pt touch target)', () {
        final forma = theme.extension<FormaThemeData>()!;
        expect(forma.shape.chip, 999);
        expect(forma.shape.button, 16);
        expect(forma.density.minTouchTarget, 44);
        expect(forma.density.fullWidthButtons, isTrue);
      });
    }

    test('light maps the terracotta brand and sage accent', () {
      final c = GestalarTheme.light.extension<FormaThemeData>()!.colors;
      expect(c.brand.base, GestalarColors.terracotta600);
      expect(c.accent.base, GestalarColors.sage600);
      expect(c.bg.canvas, GestalarColors.sand100);
      expect(c.text.primary, GestalarColors.ink900);
      expect(GestalarTheme.light.colorScheme.primary, c.brand.base);
    });

    test('dark is a warm dark brown, not black', () {
      final c = GestalarTheme.dark.extension<FormaThemeData>()!.colors;
      expect(c.bg.canvas, GestalarColors.ink950);
      expect(c.surface.base, GestalarColors.ink900);
      expect(c.bg.canvas.r, greaterThan(c.bg.canvas.b));
      expect(c.bg.canvas.computeLuminance(), greaterThan(0.0));
    });

    test('brand press is brand/pressed; hover is the derived midpoint', () {
      final light = GestalarTheme.light.extension<FormaThemeData>()!.colors;
      final dark = GestalarTheme.dark.extension<FormaThemeData>()!.colors;
      expect(light.brand.pressed, GestalarColors.terracotta700);
      expect(dark.brand.pressed, GestalarColors.terracotta300);
      expect(
        light.brand.hover,
        Color.lerp(
          GestalarColors.terracotta600,
          GestalarColors.terracotta700,
          0.5,
        ),
      );
      expect(
        dark.brand.hover,
        Color.lerp(
          GestalarColors.terracotta400,
          GestalarColors.terracotta300,
          0.5,
        ),
      );
    });

    test('warning text is darkened for small-text legibility', () {
      final light = GestalarTheme.light.extension<FormaThemeData>()!.colors;
      final dark = GestalarTheme.dark.extension<FormaThemeData>()!.colors;
      expect(light.feedback.warning.onSoft, GestalarColors.honey900);
      expect(dark.feedback.warning.onSoft, GestalarColors.honey300);
    });

    test('Gestalar role / public / icon tokens map to the right ramps', () {
      final light = GestalarTheme.light.extension<GestalarThemeExtension>()!;
      final dark = GestalarTheme.dark.extension<GestalarThemeExtension>()!;
      expect(light.roleGestante, GestalarColors.terracotta500);
      expect(light.roleParceiro, GestalarColors.sage600);
      expect(light.publicColor, GestalarColors.sky700);
      expect(light.surfacePeachSoft, GestalarColors.peach100);
      // Newly exposed semantic tokens.
      expect(light.bgSubtle, GestalarColors.sand200);
      expect(light.surfaceSunken, GestalarColors.sand200);
      expect(light.textDisabled, GestalarColors.ink300);
      expect(light.borderStrong, GestalarColors.ink400);
      expect(light.iconDefault, GestalarColors.ink700);
      expect(light.iconMuted, GestalarColors.ink400);
      expect(light.iconOnBrand, GestalarColors.white);
      expect(dark.bgSubtle, GestalarColors.ink900);
      expect(dark.surfaceSunken, GestalarColors.ink950);
      expect(dark.textDisabled, GestalarColors.ink600);
      expect(dark.borderStrong, GestalarColors.ink400);
      expect(dark.iconDefault, GestalarColors.ink200);
      expect(dark.iconMuted, GestalarColors.ink500);
      expect(dark.iconOnBrand, GestalarColors.ink950);
      expect(light.elevation1, GestalarElevation.level1);
      expect(light.motionBase, const Duration(milliseconds: 320));
    });

    test('exposes the spec space, radius and elevation scales', () {
      expect(GestalarSpacing.base, 16);
      expect(GestalarSpacing.xxs, 2);
      expect(GestalarSpacing.giant, 64);
      expect(GestalarRadius.sm, 8);
      expect(GestalarRadius.xl, 24);
      expect(GestalarRadius.full, 999);
      expect(GestalarElevation.level1.length, 2);
      expect(GestalarElevation.level3.last.blurRadius, 48);
    });
  });

  group('primaryHover equals the hex authored in the mode JSON', () {
    // The mix slot's hand-written value is what contrast and
    // tokens.resolved.json use, but the app renders Color.lerp(a, b, t). This
    // pins the two together so the JSON can never drift from what ships: the
    // tool's lerp must reproduce Flutter's Color.lerp byte-for-byte (item 1).
    test('light', () {
      final hover = GestalarSemanticColors.light.brand.hover;
      expect(hover.toARGB32(), _argbFromHex(_hoverHex('light')));
    });

    test('dark', () {
      final hover = GestalarSemanticColors.dark.brand.hover;
      expect(hover.toARGB32(), _argbFromHex(_hoverHex('dark')));
    });
  });

  group('Typography', () {
    final t = GestalarTheme.light.extension<FormaThemeData>()!.typography;

    // (label, style, family, size, line-height-px, tracking-px, weight)
    final slots =
        <(String, TextStyle, String, double, double, double, FontWeight)>[
          (
            'displayHero',
            t.display,
            'Fraunces',
            40,
            44,
            -0.40,
            FontWeight.w600,
          ),
          ('h1', t.headingXl, 'Fraunces', 32, 38, -0.16, FontWeight.w600),
          ('h2', t.headingLg, 'Fraunces', 26, 32, -0.13, FontWeight.w600),
          ('h3', t.headingMd, 'Fraunces', 22, 28, 0, FontWeight.w600),
          ('h4', t.headingSm, 'DM Sans', 17, 24, 0, FontWeight.w600),
          ('title18', t.titleLg, 'DM Sans', 17, 24, 0, FontWeight.w600),
          ('title16', t.titleMd, 'DM Sans', 16, 24, 0, FontWeight.w600),
          ('title15', t.titleSm, 'DM Sans', 15, 22, 0, FontWeight.w600),
          ('body16', t.bodyLg, 'DM Sans', 16, 24, 0, FontWeight.w400),
          ('body14', t.bodyMd, 'DM Sans', 14, 20, 0, FontWeight.w400),
          (
            'body14Medium',
            t.bodyMdStrong,
            'DM Sans',
            14,
            20,
            0,
            FontWeight.w500,
          ),
          ('body13', t.bodySm, 'DM Sans', 13, 16, 0, FontWeight.w400),
          ('body13Bold', t.bodySmStrong, 'DM Sans', 13, 16, 0, FontWeight.w600),
          ('caption12', t.caption, 'DM Sans', 12, 16, 0, FontWeight.w400),
          (
            'caption12Med',
            t.captionStrong,
            'DM Sans',
            12,
            16,
            0,
            FontWeight.w600,
          ),
          ('overline10', t.overline, 'DM Sans', 11, 14, 0.88, FontWeight.w700),
          ('nav10', t.navLabel, 'DM Sans', 11, 14, 0, FontWeight.w500),
          (
            'nav10Bold',
            t.navLabelStrong,
            'DM Sans',
            11,
            14,
            0,
            FontWeight.w600,
          ),
          // Extra getters outside the Forma slots.
          (
            'numericXl',
            GestalarTypography.numericXl,
            'Fraunces',
            64,
            68,
            -1.28,
            FontWeight.w600,
          ),
          (
            'numericL',
            GestalarTypography.numericL,
            'Fraunces',
            40,
            44,
            -0.40,
            FontWeight.w600,
          ),
          (
            'callout',
            GestalarTypography.callout,
            'DM Sans',
            15,
            22,
            0,
            FontWeight.w400,
          ),
        ];

    for (final (label, style, family, size, line, tracking, weight) in slots) {
      test('$label = $family ${size.toInt()}/${line.toInt()}', () {
        expect(style.fontFamily, _pkgFamily(family), reason: '$label family');
        expect(style.fontSize, size, reason: '$label size');
        expect(
          style.height,
          closeTo(line / size, 1e-9),
          reason: '$label height',
        );
        expect(
          style.letterSpacing,
          closeTo(tracking, 1e-9),
          reason: '$label tracking',
        );
        expect(style.fontWeight, weight, reason: '$label weight');
        // Variable-font weight axis is set explicitly.
        final wght = weight.value.toDouble();
        expect(style.fontVariations, <FontVariation>[
          FontVariation('wght', wght),
        ], reason: '$label wght axis');
      });
    }

    test('callout is the regular-weight 15/22 cut (title15 is SemiBold)', () {
      expect(GestalarTypography.callout.fontWeight, FontWeight.w400);
      expect(t.titleSm.fontWeight, FontWeight.w600);
      expect(GestalarTypography.callout.fontSize, t.titleSm.fontSize);
    });

    testWidgets('a bare family set on top of a theme style resolves inside '
        'the brand package (copyWith and merge)', (tester) async {
      // Gestalar's families opt into `com.forma.packageScoped`, so every style
      // keeps its `package:` and a bare family named on top of it — through
      // `copyWith(fontFamily:)` or a `DefaultTextStyle.merge` under the theme —
      // is re-prefixed with the brand package, exactly as Gestalar rendered in
      // 3.x. The trap this documents: `monospace` (or an app's own font) does
      // not resolve, it becomes `packages/forma_theme_gestalar/<family>`.
      // Holds for both the generated scale and the hand-written extra styles.
      expect(
        GestalarTypeScale.scale.bodyMd
            .copyWith(fontFamily: 'monospace')
            .fontFamily,
        _pkgFamily('monospace'),
      );
      expect(
        GestalarTypography.numericXl
            .copyWith(fontFamily: 'monospace')
            .fontFamily,
        _pkgFamily('monospace'),
      );

      late TextStyle merged;
      await tester.pumpWidget(
        MaterialApp(
          theme: GestalarTheme.light,
          home: Builder(
            builder: (context) {
              final base = context.forma.typography.bodyMd;
              merged = base.merge(const TextStyle(fontFamily: 'monospace'));
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(merged.fontFamily, _pkgFamily('monospace'));
    });
  });

  group('WCAG AA contrast (text on surface)', () {
    // The ONE accepted exception: dark text/tertiary (ink/400) is a
    // low-emphasis hint colour. It clears the 3:1 UI / large-text floor but
    // not 4.5:1 small-text AA on the dark raised surfaces (card/bgSubtle
    // ink/900 = 4.32, surfaceElevated ink/800 = 3.76). Reserve it for
    // non-essential hints, never body copy. Every other defined text-on-surface
    // pair must meet 4.5:1, so a regression anywhere else fails this test.
    const exceptions = <String, double>{
      'dark textHint on cardBackground': 4.3,
      'dark textHint on bgSubtle': 4.3,
      'dark textHint on surfaceElevated': 3.7,
    };
    final seenExceptions = <String>{};

    for (final (name, theme, _) in themes) {
      test('$name every text-on-surface pair meets 4.5:1 (or its floor)', () {
        final colors = theme.extension<FormaThemeData>()!.colors;
        final g = theme.extension<GestalarThemeExtension>()!;

        final neutralSurfaces = <String, Color>{
          'appBackground': colors.bg.canvas,
          'cardBackground': colors.surface.base,
          'surfaceElevated': colors.surface.raised,
          'bgSubtle': g.bgSubtle,
          'surfaceSunken': g.surfaceSunken,
        };

        final pairs = <(String, Color, String, Color)>[];
        for (final text in <(String, Color)>[
          ('textPrimary', colors.text.primary),
          ('textMuted', colors.text.secondary),
          ('textHint', colors.text.tertiary),
        ]) {
          for (final s in neutralSurfaces.entries) {
            pairs.add((text.$1, text.$2, s.key, s.value));
          }
        }
        // Foreground text tokens on their own semantic surfaces.
        pairs
          ..add((
            'onPrimary',
            colors.text.onBrand,
            'primaryColor',
            colors.brand.base,
          ))
          ..add((
            'successText',
            colors.feedback.success.onSoft,
            'successSurface',
            colors.feedback.success.soft,
          ))
          ..add((
            'warningText',
            colors.feedback.warning.onSoft,
            'warningSurface',
            colors.feedback.warning.soft,
          ))
          ..add((
            'errorText',
            colors.feedback.danger.onSoft,
            'errorSurface',
            colors.feedback.danger.soft,
          ))
          ..add((
            'infoText',
            colors.feedback.info.onSoft,
            'infoSurface',
            colors.feedback.info.soft,
          ))
          ..add(('textBrand', g.textBrand, 'primarySurface', colors.brand.soft))
          ..add((
            'textBrand',
            g.textBrand,
            'cardBackground',
            colors.surface.base,
          ))
          ..add(('textBrand', g.textBrand, 'appBackground', colors.bg.canvas));

        for (final (fgName, fg, bgName, bg) in pairs) {
          final key = '$name $fgName on $bgName';
          final floor = exceptions[key] ?? 4.5;
          if (exceptions.containsKey(key)) seenExceptions.add(key);
          final ratio = _contrast(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(floor),
            reason: '$key is ${ratio.toStringAsFixed(2)}:1 (< $floor)',
          );
        }
      });
    }

    test('every declared exception is actually exercised', () {
      expect(seenExceptions, equals(exceptions.keys.toSet()));
    });
  });

  group('GestalarThemeExtension.lerp', () {
    final a = GestalarTheme.light.extension<GestalarThemeExtension>()!;
    final b = a.copyWith(
      roleGestante: const Color(0xFF112233),
      publicColor: const Color(0xFF445566),
      iconDefault: const Color(0xFF778899),
      motionBase: const Duration(milliseconds: 1000),
      elevation1: const <BoxShadow>[
        BoxShadow(offset: Offset(0, 3), blurRadius: 9),
        BoxShadow(
          color: Color(0xFF111111),
          offset: Offset(0, 5),
          blurRadius: 15,
        ),
      ],
    );

    test('copyWith overrides only the given fields', () {
      expect(b.roleGestante, const Color(0xFF112233));
      expect(b.publicColor, const Color(0xFF445566));
      expect(b.roleParceiro, a.roleParceiro);
      expect(b.motionFast, a.motionFast);
    });

    test('lerp(null) returns the receiver unchanged', () {
      expect(a.lerp(null, 0.5), same(a));
    });

    test('t=0 yields the receiver, t=1 yields the other', () {
      final mid0 = a.lerp(b, 0);
      final mid1 = a.lerp(b, 1);
      expect(mid0.roleGestante, a.roleGestante);
      expect(mid0.elevation1.first.blurRadius, a.elevation1.first.blurRadius);
      expect(mid1.roleGestante, const Color(0xFF112233));
      expect(mid1.motionBase, const Duration(milliseconds: 1000));
      expect(mid1.elevation1.first.blurRadius, 9);
    });

    test('t=0.5 blends colours, durations and shadows', () {
      final mid = a.lerp(b, 0.5);
      expect(mid.roleGestante, Color.lerp(a.roleGestante, b.roleGestante, 0.5));
      expect(mid.iconDefault, Color.lerp(a.iconDefault, b.iconDefault, 0.5));
      // 320ms ↔ 1000ms midpoint.
      expect(mid.motionBase, const Duration(milliseconds: 660));
      // level1 shadow 0 blur 2 ↔ 9 midpoint.
      expect(mid.elevation1.first.blurRadius, closeTo(5.5, 1e-9));
    });
  });

  group('Bundled fonts', () {
    test('ship as valid TrueType files and load via FontLoader', () async {
      final fonts = <(String, String)>[
        ('Fraunces', 'fonts/Fraunces.ttf'),
        ('DM Sans', 'fonts/DMSans.ttf'),
      ];
      for (final (family, path) in fonts) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: '$path is missing');
        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(10000), reason: '$path too small');
        // sfnt version 0x00010000 — TrueType-outline (variable) font.
        expect(
          bytes.sublist(0, 4),
          orderedEquals(<int>[0x00, 0x01, 0x00, 0x00]),
          reason: '$path is not a TrueType font',
        );
        final loader = FontLoader('gestalar-test-$family')
          ..addFont(Future<ByteData>.syncValue(ByteData.sublistView(bytes)));
        await loader.load();
      }
    });

    test('each bundled family ships its OFL licence', () {
      expect(File('fonts/Fraunces-OFL.txt').existsSync(), isTrue);
      expect(File('fonts/DMSans-OFL.txt').existsSync(), isTrue);
    });
  });

  group('Bundled, package-resolved typography', () {
    test('every typography slot resolves to a bundled package family (no '
        'network family)', () {
      for (final theme in <ThemeData>[
        GestalarTheme.light,
        GestalarTheme.dark,
      ]) {
        final t = theme.extension<FormaThemeData>()!.typography;
        final styles = <TextStyle>[
          t.display,
          t.headingXl,
          t.headingLg,
          t.headingMd,
          t.headingSm,
          t.titleLg,
          t.titleMd,
          t.titleSm,
          t.bodyLg,
          t.bodyMd,
          t.bodyMdStrong,
          t.bodySm,
          t.bodySmStrong,
          t.caption,
          t.captionStrong,
          t.overline,
          t.navLabel,
          t.navLabelStrong,
        ];
        for (final style in styles) {
          expect(
            style.fontFamily,
            startsWith('packages/forma_theme_gestalar/'),
            reason: 'a slot resolved outside the bundled package fonts',
          );
          // Each style pins its weight on the variable-font axis, so the
          // correct weight renders without a network-fetched static face.
          expect(style.fontVariations, isNotEmpty);
        }
      }
    });

    testWidgets('context.forma.typography is the generated scale', (
      tester,
    ) async {
      for (final theme in <ThemeData>[
        GestalarTheme.light,
        GestalarTheme.dark,
      ]) {
        late FormaTypeScale read;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Builder(
              builder: (context) {
                read = context.forma.typography;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(read, GestalarTypeScale.scale);
      }
    });
  });
}
