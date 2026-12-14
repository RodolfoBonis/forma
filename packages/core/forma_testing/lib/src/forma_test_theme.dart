import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The canonical fake theme used across Forma widget and golden tests.
///
/// Centralises the colour contract and `ThemeData` assembly that used to be
/// duplicated in each package's `test/test_theme.dart`. Tests should build a
/// theme through [data] (or wrap a widget with [wrapWithTestTheme]) rather than
/// hand-rolling a [FormaThemeExtension].
abstract final class FormaTestTheme {
  const new _();

  /// The canonical fake [FormaThemeExtension] (a dark, plum-tinted palette).
  ///
  /// The exact values are arbitrary but fixed: tests assert against rendered
  /// output, so stability matters more than realism.
  static const FormaThemeExtension colors = FormaThemeExtension(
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
    primaryHover: Color(0xFFB12C50),
    primaryPress: Color(0xFF7E1A36),
    primarySubtle: Color(0xFF2A121A),
    onPrimary: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFF221B28),
  );

  /// The canonical fake v4 [FormaColors].
  ///
  /// Derived from [colors] through [FormaColors.fromLegacy] — the same legacy
  /// -> v4 mapping the generator and `FormaTheme.build` use — so a test that
  /// reads `context.forma.colors.<group>.<token>` sees the same colours the
  /// legacy [FormaThemeExtension] exposes. `final`, not `const`, because
  /// `fromLegacy` composes the holder at runtime.
  static final FormaColors v4Colors = FormaColors.fromLegacy(colors);

  /// The canonical fake v4 [FormaTypeScale].
  ///
  /// Derived from the Inter-based legacy fake typography
  /// ([FormaTypographyExtension.fromFont]) through [FormaTypeScale.fromLegacy],
  /// so `context.forma.typography` is consistent with the legacy
  /// [FormaTypographyExtension] the test theme registers. `final`, not `const`,
  /// because `fromLegacy` composes it at runtime.
  static final FormaTypeScale v4Typography = FormaTypeScale.fromLegacy(
    FormaTypographyExtension.fromFont('Inter'),
  );

  /// Builds a [ThemeData] carrying [colors], a [FormaThemeData] (the fake
  /// [v4Colors] and [v4Typography]), an Inter-based
  /// [FormaTypographyExtension], and—when [shape] is supplied—a
  /// [FormaShapeExtension] (pass [FormaShapeExtension.desktop] for the compact,
  /// pointer-first form).
  ///
  /// `FormaTypographyExtension.fromFont('Inter')` returns plain `Inter`
  /// [TextStyle]s; it performs no network fetch.
  static ThemeData data({FormaShapeExtension? shape}) {
    // The v4 shape/density mirror whichever legacy FormaShapeExtension the
    // theme registers (mobile when none), so `context.forma.shape`/`.density`
    // stay consistent with `context.formaShape`.
    final shapeExt = shape ?? FormaShapeExtension.mobile;
    return ThemeData(
      extensions: <ThemeExtension<dynamic>>[
        colors,
        FormaThemeData(
          colors: v4Colors,
          typography: v4Typography,
          shape: FormaShape.fromLegacy(shapeExt),
          density: FormaDensity.fromLegacy(shapeExt),
          // Elevation and motion have no legacy contract, so the fake theme
          // carries the generated shared core defaults.
          elevation: FormaEffectsDefaults.elevation,
          motion: FormaEffectsDefaults.motion,
          // Component tokens likewise carry the generated shared core defaults.
          components: FormaComponentDefaults.components,
        ),
        FormaTypographyExtension.fromFont('Inter'),
        ?shape,
      ],
    );
  }
}

/// Wraps [child] in a [MaterialApp] carrying the Forma test theme so components
/// that read `Theme.of(context).extension<…>()` (colours, typography, shape)
/// resolve.
///
/// By default the mobile shape is used and [child] is centred. Pass
/// `desktop: true` to register [FormaShapeExtension.desktop], or
/// `center: false` to render [child] flush at the top-left of the [Scaffold]
/// body.
Widget wrapWithTestTheme(
  Widget child, {
  bool desktop = false,
  bool center = true,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: FormaTestTheme.data(
      shape: desktop ? FormaShapeExtension.desktop : null,
    ),
    home: Scaffold(body: center ? Center(child: child) : child),
  );
}
