import 'package:forma_foundation/src/theme/forma_colors.g.dart';
import 'package:forma_foundation/src/theme/forma_components.g.dart';
import 'package:forma_foundation/src/theme/forma_effects.g.dart';
import 'package:forma_foundation/src/theme/forma_shape.g.dart';
import 'package:forma_foundation/src/theme/forma_type_scale.g.dart';
import 'package:material_ui/material_ui.dart';

/// The Forma v4 theme object: the single [ThemeExtension] that carries the
/// grouped Forma design decisions for a theme.
///
/// Today it holds the semantic [colors] ([FormaColors]), the [typography]
/// ([FormaTypeScale]), the [shape] ([FormaShape]), the [density]
/// ([FormaDensity]), the [elevation] ([FormaElevation]), the [motion]
/// ([FormaMotion]) and the component tokens [components] ([FormaComponents]).
/// The rest join in later phases.
///
/// A brand constructs one from its generated holders and turns it into a
/// Material [ThemeData] with the theme engine (the `toThemeData` extension
/// method). Adding a field is a minor-version
/// change that requires every direct constructor call to pass it, so prefer
/// starting from a brand theme and using [copyWith] over calling the
/// constructor.
///
/// The engine registers one with [ThemeData.extensions]; read it from a widget
/// with `context.forma`:
///
/// ```dart
/// final color = context.forma.colors.text.primary;
/// final style = context.forma.typography.bodyMd;
/// final radius = context.forma.shape.button;
/// final height = context.forma.density.buttonHeight;
/// final shadow = context.forma.elevation.level2;
/// final duration = context.forma.motion.base;
/// ```
@immutable
class FormaThemeData extends ThemeExtension<FormaThemeData> {
  /// Creates a [FormaThemeData].
  const new({
    required this.colors,
    required this.typography,
    required this.shape,
    required this.density,
    required this.elevation,
    required this.motion,
    required this.components,
  });

  /// The semantic colour contract for this theme.
  final FormaColors colors;

  /// The role-named type scale for this theme.
  final FormaTypeScale typography;

  /// The shape (corner radii by role) contract for this theme.
  final FormaShape shape;

  /// The density (control sizing and mode) contract for this theme.
  final FormaDensity density;

  /// The elevation (shadow sets by level) contract for this theme.
  final FormaElevation elevation;

  /// The motion (durations and easing curves) contract for this theme.
  final FormaMotion motion;

  /// The component tokens for this theme.
  final FormaComponents components;

  @override
  FormaThemeData copyWith({
    FormaColors? colors,
    FormaTypeScale? typography,
    FormaShape? shape,
    FormaDensity? density,
    FormaElevation? elevation,
    FormaMotion? motion,
    FormaComponents? components,
  }) {
    return FormaThemeData(
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      shape: shape ?? this.shape,
      density: density ?? this.density,
      elevation: elevation ?? this.elevation,
      motion: motion ?? this.motion,
      components: components ?? this.components,
    );
  }

  @override
  FormaThemeData lerp(
    covariant ThemeExtension<FormaThemeData>? other,
    double t,
  ) {
    if (other is! FormaThemeData) return this;
    return FormaThemeData(
      colors: FormaColors.lerp(colors, other.colors, t),
      typography: FormaTypeScale.lerp(typography, other.typography, t),
      shape: FormaShape.lerp(shape, other.shape, t),
      density: FormaDensity.lerp(density, other.density, t),
      elevation: FormaElevation.lerp(elevation, other.elevation, t),
      motion: FormaMotion.lerp(motion, other.motion, t),
      components: FormaComponents.lerp(components, other.components, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FormaThemeData &&
        other.colors == colors &&
        other.typography == typography &&
        other.shape == shape &&
        other.density == density &&
        other.elevation == elevation &&
        other.motion == motion &&
        other.components == components;
  }

  @override
  int get hashCode => Object.hash(
    colors,
    typography,
    shape,
    density,
    elevation,
    motion,
    components,
  );
}

/// Reads the [FormaThemeData] registered on the active theme.
extension FormaThemeContext on BuildContext {
  /// The [FormaThemeData] for the current theme.
  ///
  /// Throws a [FlutterError] with an actionable message when no
  /// [FormaThemeData] is registered — build the theme with the theme engine
  /// (`FormaThemeData.toThemeData`, via a brand theme), which registers one.
  FormaThemeData get forma {
    final data = Theme.of(this).extension<FormaThemeData>();
    if (data == null) {
      throw FlutterError(
        'No FormaThemeData found in the current theme.\n'
        'Every Forma component reads its design tokens from `context.forma`, '
        'so the app must be wrapped in a Forma brand theme. Pass one to your '
        'MaterialApp, e.g. `MaterialApp(theme: GestalarTheme.light)` (or '
        'PlantaoFacilTheme / DominusTheme / SpooliqTheme), each of which '
        'registers a FormaThemeData in ThemeData.extensions. A plain '
        '`ThemeData()` does not, so a component rendered under it throws this '
        'error. To build a theme by hand, assemble a FormaThemeData and call '
        '`FormaThemeData.toThemeData`.',
      );
    }
    return data;
  }
}
