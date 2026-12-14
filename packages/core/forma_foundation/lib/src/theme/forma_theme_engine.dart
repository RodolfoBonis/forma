import 'package:forma_foundation/src/theme/forma_material_spec.dart';
import 'package:forma_foundation/src/theme/forma_shape_extension.dart';
import 'package:forma_foundation/src/theme/forma_theme_data.dart';
import 'package:forma_foundation/src/theme/forma_theme_extension.dart';
import 'package:forma_foundation/src/theme/forma_typography_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Opacity applied to the primary-text colour for the hover overlay. Shared by
/// every brand that enables [FormaMaterialSpec.surfaceOverlays].
const double _hoverAlpha = 0.04;

/// Opacity applied to the primary colour for the text-selection highlight.
const double _selectionAlpha = 0.25;

/// The single Forma theme engine: turns a [FormaThemeData] (the v4 contracts)
/// plus the legacy scaffolding extensions and a [FormaMaterialSpec] into a
/// Material [ThemeData].
///
/// This is the only place in the system that builds a Material [ThemeData] for
/// a brand. A brand theme assembles a [FormaThemeData] from its generated
/// holders and calls [toThemeData]; the Material-level differences between
/// brands are the typed `spec`, not per-brand code here.
extension FormaThemeEngine on FormaThemeData {
  /// Builds the Material [ThemeData] for this [FormaThemeData].
  ///
  /// [legacyColors] is the generated per-brand legacy colour contract
  /// (`<Prefix>LegacyColors`, a [FormaThemeExtension]). It is kept registered
  /// as scaffolding (components no longer read it; removed in a later slice),
  /// and it is the source of the colours mapped onto the Material surfaces
  /// (byte-identical to what each brand renders today). The legacy typography
  /// and shape
  /// extensions are derived from the v4 contracts
  /// (`FormaTypeScale.toLegacy` and `FormaShape.toLegacy`) and registered
  /// alongside it.
  ///
  /// [seedColor] seeds the base [ColorScheme]; [brightness] selects the
  /// light/dark variant. [spec] describes every Material-level choice that
  /// differs between brands (defaults to [FormaMaterialSpec.seedOnly], which
  /// adds nothing). [brandExtensions] are extra [ThemeExtension]s a brand
  /// registers (e.g. a brand-only token holder); they are registered after this
  /// [FormaThemeData].
  ThemeData toThemeData({
    required FormaThemeExtension legacyColors,
    required Color seedColor,
    Brightness brightness = Brightness.light,
    FormaMaterialSpec spec = FormaMaterialSpec.seedOnly,
    Iterable<ThemeExtension<dynamic>> brandExtensions =
        const <ThemeExtension<dynamic>>[],
  }) {
    final c = legacyColors;

    // The legacy typography and shape extensions are projections of the v4
    // contracts, so there is a single source of truth even while components
    // read the legacy ones.
    final legacyTypography = typography.toLegacy();
    final legacyShape = shape.toLegacy(density);

    final seeded = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    // The role-mapped Forma TextTheme. Passed to the `ThemeData` constructor it
    // is merged over Material's default typography (gaining `decoration: none`,
    // a `decorationColor` from the seeded `onSurface`, and a debug label). A
    // brand with `spec.mergeTextTheme == false` re-applies these styles raw via
    // `copyWith` below, which stores them unmerged — see `FormaMaterialSpec`.
    final textTheme = _buildTextTheme(legacyTypography, c);

    // The base: Material 3, the seeded scheme, the Forma density and scaffold
    // background, the role-mapped text theme, and the scaffolding + v4
    // extensions. Keeping the *seeded* scheme here (not the mapped one)
    // matters:
    // the constructor derives the legacy colour fields (`cardColor`,
    // `hintColor`, …) from it, and a brand that maps the scheme replaces only
    // `colorScheme` via `copyWith` below, leaving those derived fields on the
    // seeded scheme exactly as every brand rendered before the engine.
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: seeded,
      // Reads the v4 density directly; `FormaShape.toLegacy` copies this same
      // value onto the legacy extension, so the two always agree.
      visualDensity: density.visualDensity,
      // Read from the legacy contract (not `colors.bg.canvas`): this is the
      // exact colour every brand renders today. (v4↔legacy colour equality is
      // proven for every mode; the engine keeps mapping Material surfaces
      // from the legacy contract until that scaffolding is removed in a
      // later slice.)
      scaffoldBackgroundColor: c.appBackground,
      textTheme: textTheme,
      // Only the scaffolding + v4 extensions (all concrete types) go in the
      // constructor literal. The Material `extensions` list normalises its
      // element type to the unwritable F-bounded
      // `ThemeExtension<ThemeExtension<dynamic>>`, which a bare
      // `ThemeExtension<dynamic>` (a brand extension) cannot satisfy in a
      // literal; `copyWith` below takes them as a plain
      // `List<ThemeExtension<dynamic>>` instead.
      extensions: <ThemeExtension<dynamic>>[
        c,
        legacyTypography,
        legacyShape,
        this,
      ],
    );

    final schemeSpec = spec.colorScheme;
    final dialogSpec = spec.dialog;

    // The dialog/sheet/snackbar radius. Reads the v4 shape (`shape.dialog`),
    // which `FormaShape.toLegacy` maps verbatim onto the legacy
    // `dialogRadius`.
    final dialogRadius = shape.dialog;

    return base.copyWith(
      // Brand extensions can only reach the `extensions` map through `copyWith`
      // (the constructor literal rejects them — see above). Pass the full
      // list
      // when there are any; `null` keeps the scaffolding set the constructor
      // registered.
      extensions: brandExtensions.isEmpty
          ? null
          : _registeredExtensions(
              c,
              legacyTypography,
              legacyShape,
              this,
              brandExtensions,
            ),
      // When the brand opts out of merging, overwrite the constructor-merged
      // TextTheme with the raw styles; `null` keeps the merged one.
      textTheme: spec.mergeTextTheme ? null : textTheme,
      colorScheme: schemeSpec == null
          ? null
          : _mapScheme(seeded, c, schemeSpec.secondarySource),
      canvasColor: spec.surfaceOverlays ? c.appBackground : null,
      dividerColor: spec.surfaceOverlays ? c.border : null,
      hoverColor: spec.surfaceOverlays
          ? c.textPrimary.withValues(alpha: _hoverAlpha)
          : null,
      // Focus reads the v4 focus-border colour, proven equal for every brand
      // that enables it to the legacy source it replaced (`primaryColor` /
      // the brand focus token).
      focusColor: spec.focusAlpha == null
          ? null
          : colors.border.focus.withValues(alpha: spec.focusAlpha),
      splashFactory: spec.removeSplash ? NoSplash.splashFactory : null,
      textSelectionTheme: spec.surfaceOverlays
          ? TextSelectionThemeData(
              cursorColor: c.primaryColor,
              selectionColor: c.primaryColor.withValues(alpha: _selectionAlpha),
              selectionHandleColor: c.primaryColor,
            )
          : null,
      dividerTheme: spec.surfaceOverlays
          ? DividerThemeData(color: c.border, thickness: 1, space: 1)
          : null,
      scrollbarTheme: _scrollbarTheme(spec.scrollbar, c),
      tooltipTheme: _tooltipTheme(spec.tooltip, legacyTypography),
      dialogTheme: dialogSpec == null
          ? null
          : DialogThemeData(
              backgroundColor: c.cardBackground,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(dialogRadius),
              ),
              elevation: dialogSpec.elevation,
            ),
      popupMenuTheme: _popupMenuTheme(spec.menuSurface, c),
      menuTheme: _menuTheme(spec.menuSurface, c),
      checkboxTheme: _checkboxTheme(spec.checkboxRadius, c),
      progressIndicatorTheme: spec.progressIndicator
          ? ProgressIndicatorThemeData(
              color: c.primaryColor,
              linearTrackColor: c.primarySurface,
            )
          : null,
      snackBarTheme: spec.snackBar
          ? SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              backgroundColor: c.resolvedSurfaceElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(dialogRadius),
              ),
            )
          : null,
      bottomSheetTheme: spec.bottomSheet
          ? BottomSheetThemeData(
              backgroundColor: c.resolvedSurfaceElevated,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(dialogRadius),
                ),
              ),
            )
          : null,
    );
  }
}

/// The full extension list (scaffolding + v4 + brand) as a plain
/// `List<ThemeExtension<dynamic>>`.
///
/// Built here, away from the `extensions` parameter's F-bounded context, so the
/// brand extensions can be added (via [List.addAll], not a literal spread) and
/// the result passed to `copyWith(extensions:)` — which, unlike the
/// `ThemeData`
/// constructor, accepts a plain `List<ThemeExtension<dynamic>>` of mixed types.
List<ThemeExtension<dynamic>> _registeredExtensions(
  FormaThemeExtension legacyColors,
  FormaTypographyExtension legacyTypography,
  FormaShapeExtension legacyShape,
  FormaThemeData data,
  Iterable<ThemeExtension<dynamic>> brandExtensions,
) {
  // Assemble through an `Object` list, then `List.from`. The CFE normalises
  // `ThemeExtension<dynamic>` (an F-bounded type) to the unwritable
  // `ThemeExtension<ThemeExtension<dynamic>>` wherever it is a collection
  // element or `addAll`/spread target, so a `ThemeExtension<dynamic>`-typed
  // value can never be added to a `ThemeExtension<dynamic>` collection. An
  // `Object` element type sidesteps that; `List.from` then produces the plain
  // `List<ThemeExtension<dynamic>>` that `copyWith(extensions:)` accepts.
  final objects = <Object>[
    legacyColors,
    legacyTypography,
    legacyShape,
    data,
    ...brandExtensions,
  ];
  return List<ThemeExtension<dynamic>>.from(objects);
}

/// Maps the Forma colour contract onto a seeded [ColorScheme].
///
/// Reads the `resolved*` getters for the optional slots, so a brand that sets
/// `onPrimary`/`surfaceElevated` gets exactly those and one that omits them
/// falls back the same way the legacy contract always has.
ColorScheme _mapScheme(
  ColorScheme seeded,
  FormaThemeExtension c,
  FormaSchemeSecondarySource secondarySource,
) {
  final secondary = switch (secondarySource) {
    FormaSchemeSecondarySource.secondaryColor => c.secondaryColor,
    FormaSchemeSecondarySource.accentColor => c.accentColor,
  };
  return seeded.copyWith(
    primary: c.primaryColor,
    onPrimary: c.resolvedOnPrimary,
    secondary: secondary,
    error: c.errorColor,
    surface: c.cardBackground,
    onSurface: c.textPrimary,
    outline: c.borderStrong,
    outlineVariant: c.border,
    surfaceContainerLowest: c.cardBackground,
    surfaceContainerLow: c.cardBackground,
    surfaceContainer: c.resolvedSurfaceElevated,
    surfaceContainerHigh: c.resolvedSurfaceElevated,
    surfaceContainerHighest: c.appBackground,
  );
}

/// The Material [TextTheme] built once from the Forma type scale and painted
/// with the brand's semantic text colours.
///
/// Display/heading/title/body and the large label slot use
/// [FormaThemeExtension.textPrimary]; the muted label/overline slots use
/// [FormaThemeExtension.textMuted]. This makes a plain `Text` widget render in
/// the right brand colour on any background instead of Material's
/// opposite-brightness fallback.
TextTheme _buildTextTheme(FormaTypographyExtension t, FormaThemeExtension c) {
  final primary = c.textPrimary;
  final muted = c.textMuted;
  return TextTheme(
    displayLarge: t.displayHero.copyWith(color: primary),
    displayMedium: t.h1.copyWith(color: primary),
    displaySmall: t.h2.copyWith(color: primary),
    headlineLarge: t.h2.copyWith(color: primary),
    headlineMedium: t.h3.copyWith(color: primary),
    headlineSmall: t.h4.copyWith(color: primary),
    titleLarge: t.title18.copyWith(color: primary),
    titleMedium: t.title16.copyWith(color: primary),
    titleSmall: t.title15.copyWith(color: primary),
    bodyLarge: t.body16.copyWith(color: primary),
    bodyMedium: t.body14.copyWith(color: primary),
    bodySmall: t.body13.copyWith(color: primary),
    labelLarge: t.body14Medium.copyWith(color: primary),
    labelMedium: t.caption12Med.copyWith(color: muted),
    labelSmall: t.overline10.copyWith(color: muted),
  );
}

/// The scrollbar theme for [spec], or `null` when the brand enables none.
ScrollbarThemeData? _scrollbarTheme(
  FormaScrollbarSpec? spec,
  FormaThemeExtension c,
) {
  if (spec == null) return null;
  return ScrollbarThemeData(
    thickness: WidgetStatePropertyAll<double>(spec.thickness),
    radius: Radius.circular(spec.radius),
    thumbColor: WidgetStatePropertyAll<Color>(
      c.textMuted.withValues(alpha: spec.thumbAlpha),
    ),
  );
}

/// The tooltip theme for [spec], or `null` when the brand enables none. The
/// label uses the theme's `caption` role (legacy `caption12`) tinted with the
/// brand-supplied foreground.
TooltipThemeData? _tooltipTheme(
  FormaTooltipSpec? spec,
  FormaTypographyExtension t,
) {
  if (spec == null) return null;
  return TooltipThemeData(
    waitDuration: spec.waitDuration,
    padding: spec.padding,
    textStyle: t.caption12.copyWith(color: spec.foreground),
    decoration: BoxDecoration(
      color: spec.background,
      borderRadius: BorderRadius.circular(spec.radius),
    ),
  );
}

/// The popup-menu theme for [spec], or `null` when the brand enables none.
PopupMenuThemeData? _popupMenuTheme(
  FormaMenuSurfaceSpec? spec,
  FormaThemeExtension c,
) {
  if (spec == null) return null;
  return PopupMenuThemeData(
    color: c.resolvedSurfaceElevated,
    surfaceTintColor: Colors.transparent,
    elevation: spec.popupElevation,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spec.radius),
      side: BorderSide(color: c.border),
    ),
  );
}

/// The menu-anchor theme for [spec], or `null` when the brand enables none.
MenuThemeData? _menuTheme(FormaMenuSurfaceSpec? spec, FormaThemeExtension c) {
  if (spec == null) return null;
  return MenuThemeData(
    style: MenuStyle(
      backgroundColor: WidgetStatePropertyAll<Color?>(
        c.resolvedSurfaceElevated,
      ),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.radius),
          side: BorderSide(color: c.border),
        ),
      ),
    ),
  );
}

/// The checkbox theme for [radius], or `null` when the brand enables none.
CheckboxThemeData? _checkboxTheme(double? radius, FormaThemeExtension c) {
  if (radius == null) return null;
  return CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    side: BorderSide(color: c.borderStrong, width: 1.5),
    fillColor: WidgetStateProperty.resolveWith<Color>(
      (states) => states.contains(WidgetState.selected)
          ? c.primaryColor
          : Colors.transparent,
    ),
  );
}
