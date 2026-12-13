import 'package:forma_foundation/src/theme/forma_colors.g.dart';
import 'package:forma_foundation/src/theme/forma_shape_extension.dart';
import 'package:forma_foundation/src/theme/forma_theme_data.dart';
import 'package:forma_foundation/src/theme/forma_theme_extension.dart';
import 'package:forma_foundation/src/theme/forma_typography_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a complete [ThemeData] for Forma-based applications.
///
/// Combines Material 3 defaults with a [FormaThemeExtension] color contract
/// and the specified font family.
class FormaTheme {
  /// Builds a [ThemeData] configured with Material 3, a seed-based
  /// [ColorScheme], the provided [extension], and the given [fontFamily].
  ///
  /// Pass [brightness] to produce a dark theme (defaults to
  /// [Brightness.light] to preserve existing light-only themes).
  ///
  /// Pass [shape] to tune radii and control sizes (e.g.
  /// [FormaShapeExtension.desktop]); defaults to [FormaShapeExtension.mobile].
  ///
  /// Pass [colors] (the v4 [FormaColors] contract) to register a
  /// [FormaThemeData], which components read via `context.forma`. When omitted,
  /// a [FormaThemeData] is still registered, derived from [extension] via
  /// [FormaColors.fromLegacy], so `context.forma` works for every Forma theme
  /// even while components still read the legacy [extension].
  static ThemeData build({
    required FormaThemeExtension extension,
    required String fontFamily,
    required Color seedColor,
    Brightness brightness = Brightness.light,
    FormaShapeExtension shape = FormaShapeExtension.mobile,
    FormaColors? colors,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    // Build the brand typography scale once: it both feeds the Material
    // [TextTheme] (so bare `Text` widgets render with DS fonts/sizes/colors)
    // and is registered as an extension (so components can read named styles).
    final typography = FormaTypographyExtension.fromFont(fontFamily);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      visualDensity: shape.visualDensity,
      scaffoldBackgroundColor: extension.appBackground,
      textTheme: _buildTextTheme(typography, extension),
      extensions: <ThemeExtension<dynamic>>[
        extension,
        typography,
        shape,
        // Always register a FormaThemeData so `context.forma` works for every
        // Forma theme. When no v4 [colors] are supplied, derive them from the
        // legacy [extension] so components see what they render today.
        FormaThemeData(colors: colors ?? FormaColors.fromLegacy(extension)),
      ],
    );
  }

  /// Maps the Forma typography scale onto Material's [TextTheme] slots and
  /// paints them with the brand's semantic text colors.
  ///
  /// Display and heading slots use [FormaThemeExtension.textPrimary]; muted
  /// label/overline slots use [FormaThemeExtension.textMuted]. This makes a
  /// plain `Text` widget render in the right brand color on any background,
  /// instead of falling back to Material's default (which is tuned for the
  /// opposite brightness and produces low-contrast text on dark themes).
  static TextTheme _buildTextTheme(
    FormaTypographyExtension t,
    FormaThemeExtension colors,
  ) {
    final primary = colors.textPrimary;
    final muted = colors.textMuted;

    return TextTheme(
      // Display — hero / large marketing headings.
      displayLarge: t.displayHero.copyWith(color: primary),
      displayMedium: t.h1.copyWith(color: primary),
      displaySmall: t.h2.copyWith(color: primary),
      // Headline — page and section headings.
      headlineLarge: t.h2.copyWith(color: primary),
      headlineMedium: t.h3.copyWith(color: primary),
      headlineSmall: t.h4.copyWith(color: primary),
      // Title — card titles, dialog headers, list headers.
      titleLarge: t.title18.copyWith(color: primary),
      titleMedium: t.title16.copyWith(color: primary),
      titleSmall: t.title15.copyWith(color: primary),
      // Body — primary copy.
      bodyLarge: t.body16.copyWith(color: primary),
      bodyMedium: t.body14.copyWith(color: primary),
      bodySmall: t.body13.copyWith(color: primary),
      // Label — buttons, captions, overlines (secondary emphasis).
      labelLarge: t.body14Medium.copyWith(color: primary),
      labelMedium: t.caption12Med.copyWith(color: muted),
      labelSmall: t.overline10.copyWith(color: muted),
    );
  }
}
