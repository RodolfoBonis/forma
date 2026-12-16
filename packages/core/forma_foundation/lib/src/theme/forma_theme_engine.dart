import 'package:forma_foundation/src/theme/forma_colors.g.dart';
import 'package:forma_foundation/src/theme/forma_material_spec.dart';
import 'package:forma_foundation/src/theme/forma_theme_data.dart';
import 'package:forma_foundation/src/theme/forma_type_scale.g.dart';
import 'package:material_ui/material_ui.dart';

/// Opacity applied to the primary-text colour for the hover overlay. Shared by
/// every brand that enables [FormaMaterialSpec.surfaceOverlays].
const double _hoverAlpha = 0.04;

/// Opacity applied to the primary colour for the text-selection highlight.
const double _selectionAlpha = 0.25;

/// The single Forma theme engine: turns a [FormaThemeData] (the v4 contracts)
/// plus a [FormaMaterialSpec] into a Material [ThemeData].
///
/// This is the only place in the system that builds a Material [ThemeData] for
/// a brand. A brand theme assembles a [FormaThemeData] from its generated
/// holders and calls [toThemeData]; the Material-level differences between
/// brands are the typed `spec`, not per-brand code here. Every Material
/// surface, component theme and text style is mapped from the v4 contracts the
/// [FormaThemeData] carries (its colours, typography, shape and density).
extension FormaThemeEngine on FormaThemeData {
  /// Builds the Material [ThemeData] for this [FormaThemeData].
  ///
  /// [seedColor] seeds the base [ColorScheme]; [brightness] selects the
  /// light/dark variant. [spec] describes every Material-level choice that
  /// differs between brands (defaults to [FormaMaterialSpec.seedOnly], which
  /// adds nothing). [brandExtensions] are extra [ThemeExtension]s a brand
  /// registers (e.g. a brand-only token holder); they are registered after this
  /// [FormaThemeData].
  ThemeData toThemeData({
    required Color seedColor,
    Brightness brightness = Brightness.light,
    FormaMaterialSpec spec = FormaMaterialSpec.seedOnly,
    Iterable<ThemeExtension<dynamic>> brandExtensions =
        const <ThemeExtension<dynamic>>[],
  }) {
    final seeded = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    // The role-mapped Forma TextTheme. Passed to the `ThemeData` constructor it
    // is merged over Material's default typography (gaining `decoration: none`,
    // a `decorationColor` from the seeded `onSurface`, and a debug label). A
    // brand with `spec.mergeTextTheme == false` re-applies these styles raw via
    // `copyWith` below, which stores them unmerged — see `FormaMaterialSpec`.
    final textTheme = _buildTextTheme(typography, colors);

    // The base: Material 3, the seeded scheme, the Forma density and scaffold
    // background, the role-mapped text theme, and the v4 FormaThemeData.
    // Keeping the *seeded* scheme here (not the mapped one) matters: the
    // constructor derives the legacy colour fields (`cardColor`, `hintColor`,
    // …) from it, and a brand that maps the scheme replaces only `colorScheme`
    // via `copyWith` below, leaving those derived fields on the seeded scheme
    // exactly as every brand rendered before the engine.
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: seeded,
      // Reads the v4 density directly.
      visualDensity: density.visualDensity,
      // The v4 canvas background.
      scaffoldBackgroundColor: colors.bg.canvas,
      textTheme: textTheme,
      // Only the v4 FormaThemeData (a concrete type) goes in the constructor
      // literal. The Material `extensions` list normalises its element type to
      // the unwritable F-bounded `ThemeExtension<ThemeExtension<dynamic>>`,
      // which a bare `ThemeExtension<dynamic>` (a brand extension) cannot
      // satisfy in a literal; `copyWith` below takes them as a plain
      // `List<ThemeExtension<dynamic>>` instead.
      extensions: <ThemeExtension<dynamic>>[this],
    );

    final schemeSpec = spec.colorScheme;
    final dialogSpec = spec.dialog;

    // The dialog/sheet/snackbar radius comes from the v4 shape.
    final dialogRadius = shape.dialog;

    // Several Material widgets default a LABEL to `colorScheme.primary` (text /
    // outlined / elevated buttons, a floating field label, the selected tab and
    // list-tile). That colour is the brand fill, which is not always legible as
    // text (SpoolIQ light's coral, Dominus's wine). The v4 `text.interactive`
    // slot is the legible brand label colour (build-enforced on every page
    // surface). It only differs from `brand.base` for those two brands, so
    // these themes are set ONLY when the scheme is mapped AND the slot actually
    // differs — a token comparison, not an `if (brand)`. Everywhere else
    // (Gestalar, PF, SpoolIQ dark, seed-only) they stay null so the ThemeData
    // is identical to Material's defaults (which already use `brand.base`).
    final interactiveText = colors.text.interactive;
    final themeInteractive =
        schemeSpec != null && interactiveText != colors.brand.base;

    return base.copyWith(
      // Brand extensions can only reach the `extensions` map through `copyWith`
      // (the constructor literal rejects them — see above). Pass the full
      // list
      // when there are any; `null` keeps the single-element set the
      // constructor registered.
      extensions: brandExtensions.isEmpty
          ? null
          : _registeredExtensions(this, brandExtensions),
      // When the brand opts out of merging, overwrite the constructor-merged
      // TextTheme with the raw styles; `null` keeps the merged one.
      textTheme: spec.mergeTextTheme ? null : textTheme,
      colorScheme: schemeSpec == null
          ? null
          : _mapScheme(seeded, colors, schemeSpec.secondarySource),
      canvasColor: spec.surfaceOverlays ? colors.bg.canvas : null,
      dividerColor: spec.surfaceOverlays ? colors.border.subtle : null,
      hoverColor: spec.surfaceOverlays
          ? colors.text.primary.withValues(alpha: _hoverAlpha)
          : null,
      // Focus reads the v4 focus-border colour.
      focusColor: spec.focusAlpha == null
          ? null
          : colors.border.focus.withValues(alpha: spec.focusAlpha),
      splashFactory: spec.removeSplash ? NoSplash.splashFactory : null,
      // Text / outlined / elevated buttons, the selected tab label and the
      // selected list-tile all default their label to `colorScheme.primary`;
      // repaint it with the legible interactive colour (only for the brands
      // where that differs — see `themeInteractive`). Every other property
      // stays at the Material default.
      textButtonTheme: themeInteractive
          ? TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: interactiveText),
            )
          : null,
      outlinedButtonTheme: themeInteractive
          ? OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(foregroundColor: interactiveText),
            )
          : null,
      elevatedButtonTheme: themeInteractive
          ? ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(foregroundColor: interactiveText),
            )
          : null,
      tabBarTheme: themeInteractive
          ? TabBarThemeData(labelColor: interactiveText)
          : null,
      listTileTheme: themeInteractive
          ? ListTileThemeData(selectedColor: interactiveText)
          : null,
      // A floating field label is painted with `colorScheme.primary` too, but a
      // plain style would apply in every state and tint the resting, error and
      // disabled labels — losing the error cue. Resolve it per state: the
      // interactive colour only while focused and neither error nor disabled,
      // otherwise an empty style so Material's default (incl. the error colour)
      // shows through.
      inputDecorationTheme: themeInteractive
          ? InputDecorationTheme(
              floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
                final focused =
                    states.contains(WidgetState.focused) &&
                    !states.contains(WidgetState.error) &&
                    !states.contains(WidgetState.disabled);
                return focused
                    ? TextStyle(color: interactiveText)
                    : const TextStyle();
              }),
            )
          : null,
      textSelectionTheme: spec.surfaceOverlays
          ? TextSelectionThemeData(
              cursorColor: colors.brand.base,
              selectionColor: colors.brand.base.withValues(
                alpha: _selectionAlpha,
              ),
              selectionHandleColor: colors.brand.base,
            )
          : null,
      dividerTheme: spec.surfaceOverlays
          ? DividerThemeData(
              color: colors.border.subtle,
              thickness: 1,
              space: 1,
            )
          : null,
      scrollbarTheme: _scrollbarTheme(spec.scrollbar, colors),
      tooltipTheme: _tooltipTheme(spec.tooltip, typography),
      dialogTheme: dialogSpec == null
          ? null
          : DialogThemeData(
              backgroundColor: colors.surface.base,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(dialogRadius),
              ),
              elevation: dialogSpec.elevation,
            ),
      popupMenuTheme: _popupMenuTheme(spec.menuSurface, colors),
      menuTheme: _menuTheme(spec.menuSurface, colors),
      checkboxTheme: _checkboxTheme(spec.checkboxRadius, colors),
      progressIndicatorTheme: spec.progressIndicator
          ? ProgressIndicatorThemeData(
              color: colors.brand.base,
              linearTrackColor: colors.brand.soft,
            )
          : null,
      snackBarTheme: spec.snackBar
          ? SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              backgroundColor: colors.surface.raised,
              // Material's _SnackbarDefaultsM3 leaves the content on
              // `onInverseSurface` and the action on `inversePrimary` — both
              // seeded for the DARK inverse surface, so on the raised surface
              // this theme uses they drop to ~1.0–2.6:1 (near-invisible).
              // Paint them from the v4 tokens so they stay legible.
              contentTextStyle: typography.bodyMd.copyWith(
                color: colors.text.primary,
              ),
              actionTextColor: _snackActionColor(colors),
              // The action disables itself for a moment when tapped;
              // without this it falls back to the seeded inversePrimary.
              disabledActionTextColor: colors.text.disabled,
              closeIconColor: colors.icon.base,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(dialogRadius),
              ),
            )
          : null,
      bottomSheetTheme: spec.bottomSheet
          ? BottomSheetThemeData(
              backgroundColor: colors.surface.raised,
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

/// The full extension list (the v4 FormaThemeData + brand) as a plain
/// `List<ThemeExtension<dynamic>>`.
///
/// Built here, away from the `extensions` parameter's F-bounded context, so the
/// brand extensions can be added (via [List.from], not a literal spread) and
/// the result passed to `copyWith(extensions:)` — which, unlike the
/// `ThemeData`
/// constructor, accepts a plain `List<ThemeExtension<dynamic>>` of mixed types.
List<ThemeExtension<dynamic>> _registeredExtensions(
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
  final objects = <Object>[data, ...brandExtensions];
  return List<ThemeExtension<dynamic>>.from(objects);
}

/// Maps the v4 Forma colour contract onto a seeded [ColorScheme].
ColorScheme _mapScheme(
  ColorScheme seeded,
  FormaColors colors,
  FormaSchemeSecondarySource secondarySource,
) {
  final secondary = switch (secondarySource) {
    FormaSchemeSecondarySource.secondaryColor => colors.secondary.base,
    FormaSchemeSecondarySource.accentColor => colors.accent.base,
  };
  // The foreground on the mapped secondary fill. It follows the same source as
  // the fill, so a brand whose Material secondary is its accent (SpoolIQ) pairs
  // with `text.onAccent`, not `text.onSecondary`.
  final onSecondary = switch (secondarySource) {
    FormaSchemeSecondarySource.secondaryColor => colors.text.onSecondary,
    FormaSchemeSecondarySource.accentColor => colors.text.onAccent,
  };
  return seeded.copyWith(
    primary: colors.brand.base,
    onPrimary: colors.text.onBrand,
    secondary: secondary,
    onSecondary: onSecondary,
    error: colors.feedback.danger.solid,
    onError: colors.text.onDanger,
    surface: colors.surface.base,
    onSurface: colors.text.primary,
    outline: colors.border.base,
    outlineVariant: colors.border.subtle,
    surfaceContainerLowest: colors.surface.base,
    surfaceContainerLow: colors.surface.base,
    surfaceContainer: colors.surface.raised,
    surfaceContainerHigh: colors.surface.raised,
    surfaceContainerHighest: colors.bg.canvas,
  );
}

/// The Material [TextTheme] built once from the Forma v4 type scale and painted
/// with the brand's semantic text colours.
///
/// Display/heading/title/body and the large label slot use
/// [FormaTextColors.primary]; the muted label/overline slots use
/// [FormaTextColors.secondary]. This makes a plain `Text` widget render in the
/// right brand colour on any background instead of Material's
/// opposite-brightness fallback.
TextTheme _buildTextTheme(FormaTypeScale t, FormaColors colors) {
  final primary = colors.text.primary;
  final muted = colors.text.secondary;
  return TextTheme(
    displayLarge: t.display.copyWith(color: primary),
    displayMedium: t.headingXl.copyWith(color: primary),
    displaySmall: t.headingLg.copyWith(color: primary),
    headlineLarge: t.headingLg.copyWith(color: primary),
    headlineMedium: t.headingMd.copyWith(color: primary),
    headlineSmall: t.headingSm.copyWith(color: primary),
    titleLarge: t.titleLg.copyWith(color: primary),
    titleMedium: t.titleMd.copyWith(color: primary),
    titleSmall: t.titleSm.copyWith(color: primary),
    bodyLarge: t.bodyLg.copyWith(color: primary),
    bodyMedium: t.bodyMd.copyWith(color: primary),
    bodySmall: t.bodySm.copyWith(color: primary),
    labelLarge: t.bodyMdStrong.copyWith(color: primary),
    labelMedium: t.captionStrong.copyWith(color: muted),
    labelSmall: t.overline.copyWith(color: muted),
  );
}

/// The scrollbar theme for [spec], or `null` when the brand enables none.
ScrollbarThemeData? _scrollbarTheme(FormaScrollbarSpec? spec, FormaColors c) {
  if (spec == null) return null;
  return ScrollbarThemeData(
    thickness: WidgetStatePropertyAll<double>(spec.thickness),
    radius: Radius.circular(spec.radius),
    thumbColor: WidgetStatePropertyAll<Color>(
      c.text.secondary.withValues(alpha: spec.thumbAlpha),
    ),
  );
}

/// The tooltip theme for [spec], or `null` when the brand enables none. The
/// label uses the theme's `caption` role tinted with the brand-supplied
/// foreground.
TooltipThemeData? _tooltipTheme(FormaTooltipSpec? spec, FormaTypeScale t) {
  if (spec == null) return null;
  return TooltipThemeData(
    waitDuration: spec.waitDuration,
    padding: spec.padding,
    textStyle: t.caption.copyWith(color: spec.foreground),
    decoration: BoxDecoration(
      color: spec.background,
      borderRadius: BorderRadius.circular(spec.radius),
    ),
  );
}

/// The popup-menu theme for [spec], or `null` when the brand enables none.
PopupMenuThemeData? _popupMenuTheme(FormaMenuSurfaceSpec? spec, FormaColors c) {
  if (spec == null) return null;
  return PopupMenuThemeData(
    color: c.surface.raised,
    surfaceTintColor: Colors.transparent,
    elevation: spec.popupElevation,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spec.radius),
      side: BorderSide(color: c.border.subtle),
    ),
  );
}

/// The menu-anchor theme for [spec], or `null` when the brand enables none.
MenuThemeData? _menuTheme(FormaMenuSurfaceSpec? spec, FormaColors c) {
  if (spec == null) return null;
  return MenuThemeData(
    style: MenuStyle(
      backgroundColor: WidgetStatePropertyAll<Color?>(c.surface.raised),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.radius),
          side: BorderSide(color: c.border.subtle),
        ),
      ),
    ),
  );
}

/// The checkbox theme for [radius], or `null` when the brand enables none.
CheckboxThemeData? _checkboxTheme(double? radius, FormaColors c) {
  if (radius == null) return null;
  return CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    side: BorderSide(color: c.border.base, width: 1.5),
    fillColor: WidgetStateProperty.resolveWith<Color>(
      (states) => states.contains(WidgetState.selected)
          ? c.brand.base
          : Colors.transparent,
    ),
  );
}

/// The snackbar action colour: always the brand text colour.
///
/// The v4 contract declares `text.brand-on-surface.raised` at AA and every
/// brand satisfies it, so the brand text colour is guaranteed legible on the
/// raised surface the snackbar floats on. The old fallback to `text.primary`
/// (for Dominus and SpoolIQ light, whose brand colours were then too
/// low-contrast there) is dead now that both read a legible `text.brand`.
Color _snackActionColor(FormaColors c) => c.text.brand;
