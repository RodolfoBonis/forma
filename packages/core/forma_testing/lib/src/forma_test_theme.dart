import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The canonical fake theme used across Forma widget and golden tests.
///
/// Centralises the v4 contract and `ThemeData` assembly that used to be
/// duplicated in each package's `test/test_theme.dart`. Tests should build a
/// theme through [data] (or wrap a widget with [wrapWithTestTheme]) rather than
/// hand-rolling the contracts.
abstract final class FormaTestTheme {
  const new _();

  /// The canonical fake v4 [FormaColors], with **every slot distinct**.
  ///
  /// The exact values are arbitrary but fixed: tests assert against rendered
  /// output, so stability matters more than realism. No two slots share a
  /// value, so a component that reads the wrong slot fails a test. Guarded by
  /// `forma_test_theme_test.dart`.
  static const FormaColors v4Colors = FormaColors(
    bg: FormaBgColors(canvas: Color(0xFF0E0B0F), subtle: Color(0xFF131017)),
    surface: FormaSurfaceColors(
      base: Color(0xFF17131A),
      raised: Color(0xFF221B28),
      sunken: Color(0xFF090709),
    ),
    text: FormaTextColors(
      primary: Color(0xFFF5F1F4),
      secondary: Color(0xFFB6ABB8),
      tertiary: Color(0xFF7C7280),
      disabled: Color(0xFF685E6B),
      brand: Color(0xFFBE4A68),
      // Distinct off-white (not pure white), so a component that hard-codes
      // `Colors.white` on a brand fill is caught instead of matching the token.
      onBrand: Color(0xFFFFF8F2),
      onSecondary: Color(0xFFFBF6EF),
      onAccent: Color(0xFF1A1513),
      onDanger: Color(0xFFFFF5F5),
      // Distinct from brand and onBrand, so a read that should be
      // `text.interactive` is not accidentally satisfied by either.
      interactive: Color(0xFFD06A86),
    ),
    border: FormaBorderColors(
      subtle: Color(0xFF221C28),
      base: Color(0xFF2A2430),
      strong: Color(0xFF3A3340),
      focus: Color(0xFFCE5C80),
    ),
    icon: FormaIconColors(
      base: Color(0xFFEDE7EE),
      muted: Color(0xFF8E8495),
      onBrand: Color(0xFFF6F1F8),
    ),
    brand: FormaBrandColors(
      base: Color(0xFF9B2242),
      hover: Color(0xFFB12C50),
      pressed: Color(0xFF7E1A36),
      soft: Color(0xFF2A121A),
      softBorder: Color(0xFF5A2334),
      subtle: Color(0xFF3A1626),
    ),
    secondary: FormaSecondaryColors(
      base: Color(0xFFC77A93),
      soft: Color(0xFF2A171D),
    ),
    accent: FormaAccentColors(base: Color(0xFFC9A66B), soft: Color(0xFF2A2417)),
    feedback: FormaFeedbackColors(
      success: FormaFeedbackTone(
        solid: Color(0xFF4E9A6B),
        soft: Color(0xFF15271C),
        onSoft: Color(0xFF8FD9AB),
      ),
      warning: FormaFeedbackTone(
        solid: Color(0xFFD89A3F),
        soft: Color(0xFF2A2113),
        onSoft: Color(0xFFEEC07A),
      ),
      danger: FormaFeedbackTone(
        solid: Color(0xFFE5484D),
        soft: Color(0xFF2E1517),
        onSoft: Color(0xFFF2999B),
      ),
      info: FormaFeedbackTone(
        solid: Color(0xFF5B84D0),
        soft: Color(0xFF15203A),
        onSoft: Color(0xFFA8C2F7),
      ),
    ),
  );

  /// The canonical fake v4 [FormaTypeScale] — plain Inter at the Forma role
  /// sizes/weights.
  ///
  /// `Inter` is a bare family name (no package prefix); it performs no network
  /// fetch and falls back to the platform font in a test where Inter is not
  /// loaded, which is fine — tests assert against the resolved styles, not the
  /// glyphs.
  static final FormaTypeScale v4Typography = FormaTypeScale(
    display: _ts(52, FontWeight.w700),
    headingXl: _ts(34, FontWeight.w700),
    headingLg: _ts(26, FontWeight.w700),
    headingMd: _ts(22, FontWeight.w700),
    headingSm: _ts(20, FontWeight.w700),
    titleLg: _ts(18, FontWeight.w700),
    titleMd: _ts(16, FontWeight.w700),
    titleSm: _ts(15, FontWeight.w600),
    bodyLg: _ts(16, FontWeight.w400),
    bodyMd: _ts(14, FontWeight.w400),
    bodyMdStrong: _ts(14, FontWeight.w500),
    bodySm: _ts(13, FontWeight.w400),
    bodySmStrong: _ts(13, FontWeight.w600),
    caption: _ts(12, FontWeight.w400),
    captionStrong: _ts(12, FontWeight.w500),
    overline: _ts(10, FontWeight.w500, letterSpacing: 0.8),
    navLabel: _ts(10, FontWeight.w400),
    navLabelStrong: _ts(10, FontWeight.w600),
  );

  static TextStyle _ts(
    double size,
    FontWeight weight, {
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
  }

  /// The roomy, touch-first fake shape (the default).
  static const FormaShape _mobileShape = FormaShape(
    button: FormaRadius.button,
    input: FormaRadius.input,
    card: FormaRadius.card,
    chip: FormaRadius.chip,
    dialog: FormaRadius.cardLg,
  );

  /// The tight, pointer-first fake shape (for `desktop: true`).
  static const FormaShape _desktopShape = FormaShape(
    button: 8,
    input: 8,
    card: 12,
    chip: 999,
    dialog: 14,
  );

  static const FormaDensity _mobileDensity = FormaDensity(
    mode: FormaDensityMode.comfortable,
    buttonHeight: 56,
    buttonHeightSm: 44,
    inputHeight: 56,
    minTouchTarget: 48,
    fullWidthButtons: true,
  );

  static const FormaDensity _desktopDensity = FormaDensity(
    mode: FormaDensityMode.compact,
    buttonHeight: 38,
    buttonHeightSm: 32,
    inputHeight: 38,
    minTouchTarget: 32,
    fullWidthButtons: false,
  );

  /// Builds a [ThemeData] carrying a v4 [FormaThemeData] (the fake [v4Colors]
  /// and [v4Typography], the mobile shape/density — or the compact,
  /// pointer-first form when [desktop] is true — and the resolved component
  /// defaults).
  static ThemeData data({bool desktop = false}) {
    final shape = desktop ? _desktopShape : _mobileShape;
    final density = desktop ? _desktopDensity : _mobileDensity;
    return ThemeData(
      extensions: <ThemeExtension<dynamic>>[
        FormaThemeData(
          colors: v4Colors,
          typography: v4Typography,
          shape: shape,
          // The fake density nudges `inputHeight` 2px off `buttonHeight` (the
          // real presets make them equal), so a test that reads
          // `context.forma.density.inputHeight` fails if it accidentally reads
          // `buttonHeight`.
          density: density.copyWith(inputHeight: density.inputHeight - 2),
          elevation: FormaEffectsDefaults.elevation,
          motion: FormaEffectsDefaults.motion,
          // Component tokens resolve from the fake v4 colours (the core
          // alertBanner.urgencySurface default aliases feedback.danger.soft).
          components: FormaComponentDefaults.resolve(v4Colors),
        ),
      ],
    );
  }
}

/// Wraps [child] in a [MaterialApp] carrying the Forma test theme so components
/// that read `context.forma` (colours, typography, shape, density) resolve.
///
/// By default the mobile shape is used and [child] is centred. Pass
/// `desktop: true` to register the compact, pointer-first shape/density, or
/// `center: false` to render [child] flush at the top-left of the [Scaffold]
/// body.
Widget wrapWithTestTheme(
  Widget child, {
  bool desktop = false,
  bool center = true,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: FormaTestTheme.data(desktop: desktop),
    home: Scaffold(body: center ? Center(child: child) : child),
  );
}
