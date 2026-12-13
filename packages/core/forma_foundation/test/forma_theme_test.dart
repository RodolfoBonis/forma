import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

const _extension = FormaThemeExtension(
  appBackground: Color(0xFF0E0B0F),
  cardBackground: Color(0xFF17131A),
  primaryColor: Color(0xFF9B2242),
  primarySurface: Color(0xFF2A121A),
  primaryBorder: Color(0xFF5A2334),
  secondaryColor: Color(0xFFC77A93),
  secondarySurface: Color(0xFF2A171D),
  accentColor: Color(0xFFC9A66B),
  accentSurface: Color(0xFF2A2417),
  textPrimary: Color(0xFFF5F1F4),
  textMuted: Color(0xFFB6ABB8),
  textHint: Color(0xFF7C7280),
  border: Color(0xFF2A2430),
  borderStrong: Color(0xFF3A3340),
  successColor: Color(0xFF4E9A6B),
  successSurface: Color(0xFF15271C),
  successText: Color(0xFF8FD9AB),
  warningColor: Color(0xFFD89A3F),
  warningSurface: Color(0xFF2A2113),
  warningText: Color(0xFFEEC07A),
  urgencySurface: Color(0xFF2E1413),
  errorColor: Color(0xFFE5484D),
  errorSurface: Color(0xFF2E1517),
  errorText: Color(0xFFF2999B),
  infoSurface: Color(0xFF15203A),
  infoText: Color(0xFFA8C2F7),
);

void main() {
  group('FormaTheme.build', () {
    test('registers the color and typography extensions', () {
      final theme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Inter',
        seedColor: const Color(0xFF9B2242),
      );

      expect(theme.extension<FormaThemeExtension>(), isNotNull);
      expect(theme.extension<FormaTypographyExtension>(), isNotNull);
      expect(theme.scaffoldBackgroundColor, _extension.appBackground);
    });

    test('uses the brand font family for the typography scale', () {
      final theme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Roboto',
        seedColor: const Color(0xFF9B2242),
      );

      final typography = theme.extension<FormaTypographyExtension>()!;
      // Sizes stay constant; only the family changes per brand.
      expect(typography.body16.fontSize, 16);
      expect(typography.h1.fontWeight, FontWeight.w700);
    });

    test('maps the Forma typography scale onto Material text slots', () {
      final textTheme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Inter',
        seedColor: const Color(0xFF9B2242),
      ).textTheme;

      // Display / heading sizes follow the DS scale.
      expect(textTheme.displayLarge?.fontSize, 52);
      expect(textTheme.displayMedium?.fontSize, 34);
      expect(textTheme.displaySmall?.fontSize, 26);
      expect(textTheme.headlineMedium?.fontSize, 22);
      expect(textTheme.headlineSmall?.fontSize, 20);
      // Title / body / label sizes follow the DS scale.
      expect(textTheme.titleLarge?.fontSize, 18);
      expect(textTheme.titleMedium?.fontSize, 16);
      expect(textTheme.titleSmall?.fontSize, 15);
      expect(textTheme.bodyLarge?.fontSize, 16);
      expect(textTheme.bodyMedium?.fontSize, 14);
      expect(textTheme.bodySmall?.fontSize, 13);
      expect(textTheme.labelLarge?.fontSize, 14);
      expect(textTheme.labelMedium?.fontSize, 12);
      expect(textTheme.labelSmall?.fontSize, 10);
    });

    test('paints primary text slots with the brand textPrimary color', () {
      final textTheme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Inter',
        seedColor: const Color(0xFF9B2242),
      ).textTheme;

      // A bare `Text` widget resolves to bodyMedium — it must be readable
      // (textPrimary), not Material's default low-contrast fallback.
      expect(textTheme.bodyMedium?.color, _extension.textPrimary);
      expect(textTheme.bodyLarge?.color, _extension.textPrimary);
      expect(textTheme.displayLarge?.color, _extension.textPrimary);
      expect(textTheme.headlineMedium?.color, _extension.textPrimary);
      expect(textTheme.titleLarge?.color, _extension.textPrimary);
      expect(textTheme.labelLarge?.color, _extension.textPrimary);
    });

    test('paints muted label slots with the brand textMuted color', () {
      final textTheme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Inter',
        seedColor: const Color(0xFF9B2242),
      ).textTheme;

      expect(textTheme.labelMedium?.color, _extension.textMuted);
      expect(textTheme.labelSmall?.color, _extension.textMuted);
    });
  });

  group('FormaTheme.build registers a FormaThemeData', () {
    test('without colors, derives one from the legacy extension', () {
      final theme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Inter',
        seedColor: const Color(0xFF9B2242),
      );
      final forma = theme.extension<FormaThemeData>();
      expect(forma, isNotNull);
      // The derived v4 colours are exactly FormaColors.fromLegacy(extension).
      expect(forma!.colors, FormaColors.fromLegacy(_extension));
      expect(forma.colors.bg.canvas, _extension.appBackground);
    });

    test('with colors, registers exactly the ones passed', () {
      final colors = FormaColors.fromLegacy(_extension).copyWith(
        bg: const FormaBgColors(
          canvas: Color(0xFF123456),
          subtle: Color(0xFF123456),
        ),
      );
      final theme = FormaTheme.build(
        extension: _extension,
        fontFamily: 'Inter',
        seedColor: const Color(0xFF9B2242),
        colors: colors,
      );
      expect(theme.extension<FormaThemeData>()!.colors, colors);
    });

    testWidgets('context.forma resolves for a build without colors', (
      tester,
    ) async {
      late FormaColors read;
      await tester.pumpWidget(
        MaterialApp(
          theme: FormaTheme.build(
            extension: _extension,
            fontFamily: 'Inter',
            seedColor: const Color(0xFF9B2242),
          ),
          home: Builder(
            builder: (context) {
              read = context.forma.colors;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read, FormaColors.fromLegacy(_extension));
    });
  });

  group('FormaTypographyExtension', () {
    test('lerp interpolates between two scales', () {
      final a = FormaTypographyExtension.fromFont('Inter');
      final b = FormaTypographyExtension.fromFont('Roboto');

      expect(a.lerp(b, 0).body16.fontSize, 16);
      expect(a.lerp(null, 0.5), same(a));
    });

    test('fromFont carries a package-resolved family on every slot', () {
      // A font bundled in a package registers as `packages/<package>/<family>`.
      // fromFont must pass that name straight through on all 18 slots, so a
      // brand/app can name its bundled font and have text actually resolve.
      const family = 'packages/forma_theme_x/Inter';
      final ext = FormaTypographyExtension.fromFont(family);
      final slots = <TextStyle>[
        ext.displayHero,
        ext.h1,
        ext.h2,
        ext.h3,
        ext.h4,
        ext.title18,
        ext.title16,
        ext.title15,
        ext.body16,
        ext.body14,
        ext.body14Medium,
        ext.body13,
        ext.body13Bold,
        ext.caption12,
        ext.caption12Med,
        ext.overline10,
        ext.nav10,
        ext.nav10Bold,
      ];
      expect(slots, hasLength(18));
      for (final style in slots) {
        expect(style.fontFamily, family);
      }
    });
  });
}
