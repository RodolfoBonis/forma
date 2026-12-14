/// The in-memory data model for the Forma token pipeline.
///
/// A token file is parsed into a flat map of [ParsedToken] keyed by its dot
/// path. Each token carries either a concrete [TokenValue] or an
/// [AliasReference] to another token, plus the metadata the generators need.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// A fatal error raised anywhere in the pipeline.
///
/// Always names the source file and the token path so a human can find the
/// offending token quickly.
class TokenError implements Exception {
  /// Creates a [TokenError] with a [message] and optional [file]/[path].
  new(this.message, {this.file, this.path});

  /// Human-readable description of what went wrong.
  final String message;

  /// The source file the error relates to, if known.
  final String? file;

  /// The dot path of the offending token, if known.
  final String? path;

  @override
  String toString() {
    final where = <String>[
      if (file != null) 'file: $file',
      if (path != null) 'token: $path',
    ].join(', ');
    return where.isEmpty
        ? 'TokenError: $message'
        : 'TokenError: $message ($where)';
  }
}

/// The DTCG `$type` of a token. Forma only uses this subset.
enum TokenType {
  /// A `color` token.
  color,

  /// A `dimension` token (px).
  dimension,

  /// A `duration` token (ms).
  duration,

  /// A `fontWeight` token: an OpenType weight as a number in 1..1000 (DTCG
  /// 2025.10 §8.3). Used by the component-token tier so a component reads a
  /// weight from the theme instead of hard-coding one.
  fontWeight,

  /// A `fontFamily` token (a single family name string).
  fontFamily,

  /// A `typography` composite token (family, size, weight, spacing, height).
  typography,

  /// A `shadow` composite token: one or more layers of colour + offset + blur
  /// + spread. A token's `$value` may be a single shadow object or an array of
  /// them (the layers paint back-to-front, as in a CSS `box-shadow` list).
  shadow,

  /// A `cubicBezier` token: an easing curve as four control-point numbers
  /// `[x1, y1, x2, y2]` (x1/x2 within 0..1), emitted as a Flutter `Cubic`.
  cubicBezier;

  /// Parses a DTCG `$type` string, or throws a [TokenError].
  static TokenType parse(String raw, {String? file, String? path}) {
    switch (raw) {
      case 'color':
        return TokenType.color;
      case 'dimension':
        return TokenType.dimension;
      case 'duration':
        return TokenType.duration;
      case 'fontWeight':
        return TokenType.fontWeight;
      case 'fontFamily':
        return TokenType.fontFamily;
      case 'typography':
        return TokenType.typography;
      case 'shadow':
        return TokenType.shadow;
      case 'cubicBezier':
        return TokenType.cubicBezier;
      default:
        throw TokenError('unsupported type "$raw"', file: file, path: path);
    }
  }

  /// The DTCG wire name.
  String get wire => switch (this) {
    TokenType.color => 'color',
    TokenType.dimension => 'dimension',
    TokenType.duration => 'duration',
    TokenType.fontWeight => 'fontWeight',
    TokenType.fontFamily => 'fontFamily',
    TokenType.typography => 'typography',
    TokenType.shadow => 'shadow',
    TokenType.cubicBezier => 'cubicBezier',
  };
}

/// Base type for a concrete (non-alias) token value.
@immutable
sealed class TokenValue {
  const new();

  /// The [TokenType] this value belongs to.
  TokenType get type;

  /// The DTCG JSON shape of this value (for `tokens.resolved.json`).
  Object toJson();
}

/// An sRGB colour value.
///
/// The [hex] string is authoritative for the 8-bit channels; [components] are
/// the normalised `[r, g, b]` floats and must round-trip to the same bytes.
class ColorValue extends TokenValue {
  /// Creates a [ColorValue] from 8-bit channels and a normalised float form.
  const new({
    required this.red,
    required this.green,
    required this.blue,
    required this.alpha,
    required this.components,
    required this.alphaComponent,
  });

  /// Red channel, 0–255.
  final int red;

  /// Green channel, 0–255.
  final int green;

  /// Blue channel, 0–255.
  final int blue;

  /// Alpha channel, 0–255.
  final int alpha;

  /// The normalised `[r, g, b]` floats as authored in the JSON.
  final List<double> components;

  /// The normalised alpha float as authored in the JSON (defaults to 1).
  final double alphaComponent;

  @override
  TokenType get type => TokenType.color;

  /// The `0xAARRGGBB` ARGB integer this colour maps to.
  int get argb => (alpha << 24) | (red << 16) | (green << 8) | blue;

  /// Uppercase `#RRGGBB` (or `#RRGGBBAA` when not fully opaque).
  String get hex {
    String two(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();
    final base = '#${two(red)}${two(green)}${two(blue)}';
    return alpha == 0xFF ? base : '$base${two(alpha)}';
  }

  /// Relative luminance per WCAG 2.x (ignores alpha; tokens are opaque).
  double get relativeLuminance {
    double channel(int v) {
      final s = v / 255.0;
      return s <= 0.03928
          ? s / 12.92
          : math.pow((s + 0.055) / 1.055, 2.4) as double;
    }

    return 0.2126 * channel(red) +
        0.7152 * channel(green) +
        0.0722 * channel(blue);
  }

  @override
  Object toJson() => <String, Object>{
    'colorSpace': 'srgb',
    'components': components,
    if (alphaComponent != 1) 'alpha': alphaComponent,
    'hex': hex,
  };

  @override
  bool operator ==(Object other) => other is ColorValue && other.argb == argb;

  @override
  int get hashCode => argb.hashCode;

  @override
  String toString() => hex;
}

/// A dimension value in logical pixels.
class DimensionValue extends TokenValue {
  /// Creates a [DimensionValue].
  const new(this.value, this.unit);

  /// The numeric magnitude.
  final num value;

  /// The unit (`px`).
  final String unit;

  @override
  TokenType get type => TokenType.dimension;

  @override
  Object toJson() => <String, Object>{'value': value, 'unit': unit};

  @override
  bool operator ==(Object other) =>
      other is DimensionValue && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);
}

/// A duration value.
class DurationValue extends TokenValue {
  /// Creates a [DurationValue].
  const new(this.value, this.unit);

  /// The numeric magnitude.
  final num value;

  /// The unit (`ms` or `s`).
  final String unit;

  @override
  TokenType get type => TokenType.duration;

  /// The duration expressed in whole milliseconds.
  int get milliseconds => unit == 's' ? (value * 1000).round() : value.round();

  @override
  Object toJson() => <String, Object>{'value': value, 'unit': unit};

  @override
  bool operator ==(Object other) =>
      other is DurationValue && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);
}

/// One layer of a [ShadowValue]: a colour, an offset, a blur radius and a
/// spread radius (logical pixels). Maps one-to-one onto a Flutter `BoxShadow`.
@immutable
class ShadowLayer {
  /// Creates a [ShadowLayer].
  const new({
    required this.color,
    required this.offsetX,
    required this.offsetY,
    required this.blur,
    required this.spread,
  });

  /// The shadow colour (alpha preserved exactly from the authored value).
  final ColorValue color;

  /// Horizontal offset in logical pixels.
  final double offsetX;

  /// Vertical offset in logical pixels.
  final double offsetY;

  /// Blur radius in logical pixels (never negative).
  final double blur;

  /// Spread radius in logical pixels (may be negative, like `BoxShadow`).
  final double spread;

  /// The DTCG JSON shape of this layer.
  Map<String, Object?> toJson() => <String, Object?>{
    'color': color.toJson(),
    'offsetX': <String, Object>{'value': offsetX, 'unit': 'px'},
    'offsetY': <String, Object>{'value': offsetY, 'unit': 'px'},
    'blur': <String, Object>{'value': blur, 'unit': 'px'},
    'spread': <String, Object>{'value': spread, 'unit': 'px'},
  };

  @override
  bool operator ==(Object other) =>
      other is ShadowLayer &&
      other.color == color &&
      other.offsetX == offsetX &&
      other.offsetY == offsetY &&
      other.blur == blur &&
      other.spread == spread;

  @override
  int get hashCode => Object.hash(color, offsetX, offsetY, blur, spread);
}

/// A `shadow` composite token value: one or more [ShadowLayer]s.
///
/// Holds at least one layer; the DTCG `$value` may be a single shadow object
/// (one layer) or an array of them.
class ShadowValue extends TokenValue {
  /// Creates a [ShadowValue] from a non-empty list of [layers].
  const new(this.layers);

  /// The shadow layers, back-to-front, as authored.
  final List<ShadowLayer> layers;

  @override
  TokenType get type => TokenType.shadow;

  @override
  Object toJson() => <Object?>[for (final l in layers) l.toJson()];

  @override
  bool operator ==(Object other) {
    if (other is! ShadowValue || other.layers.length != layers.length) {
      return false;
    }
    for (var i = 0; i < layers.length; i++) {
      if (other.layers[i] != layers[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(layers);
}

/// A `cubicBezier` token value: the four control-point numbers of an easing
/// curve, `[x1, y1, x2, y2]`, with x1/x2 constrained to 0..1.
class CubicBezierValue extends TokenValue {
  /// Creates a [CubicBezierValue].
  const new({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
  });

  /// The x coordinate of the first control point (0..1).
  final double x1;

  /// The y coordinate of the first control point.
  final double y1;

  /// The x coordinate of the second control point (0..1).
  final double x2;

  /// The y coordinate of the second control point.
  final double y2;

  @override
  TokenType get type => TokenType.cubicBezier;

  @override
  Object toJson() => <double>[x1, y1, x2, y2];

  @override
  bool operator ==(Object other) =>
      other is CubicBezierValue &&
      other.x1 == x1 &&
      other.y1 == y1 &&
      other.x2 == x2 &&
      other.y2 == y2;

  @override
  int get hashCode => Object.hash(x1, y1, x2, y2);
}

/// A `fontWeight` token value: an OpenType weight as an integer in 1..1000.
///
/// The DTCG `fontWeight` type (2025.10 §8.3) allows any number in 1..1000.
/// Forma authors integers; the component-token emitter maps a value to a
/// Flutter `FontWeight` constant, so a value that is not one of the nine
/// canonical weights (100..900, multiple of 100) is rejected there rather than
/// here (see `pipeline.dart`).
class FontWeightValue extends TokenValue {
  /// Creates a [FontWeightValue].
  const new(this.weight);

  /// The OpenType weight (1..1000).
  final int weight;

  @override
  TokenType get type => TokenType.fontWeight;

  @override
  Object toJson() => weight;

  @override
  bool operator ==(Object other) =>
      other is FontWeightValue && other.weight == weight;

  @override
  int get hashCode => weight.hashCode;

  @override
  String toString() => '$weight';
}

/// A `fontFamily` token value: a single typeface family name.
class FontFamilyValue extends TokenValue {
  /// Creates a [FontFamilyValue].
  const new(this.family);

  /// The family name (e.g. `Inter`, `DM Sans`).
  final String family;

  @override
  TokenType get type => TokenType.fontFamily;

  @override
  Object toJson() => family;

  @override
  bool operator ==(Object other) =>
      other is FontFamilyValue && other.family == family;

  @override
  int get hashCode => family.hashCode;
}

/// A `typography` composite token value.
///
/// Holds the raw, pre-resolution pieces of a DTCG typography token. The font
/// family is kept as the alias target path it references (resolved to a
/// concrete family by the pipeline against the brand's `fontFamily` tokens).
/// [fontSize] and [letterSpacing] are logical pixels. [lineHeightMultiple] is
/// the DTCG `lineHeight` number (a unitless multiple of the font size); the
/// authored px line box height, when given, lives in the token's
/// `com.forma.lineHeightPx` extension and is read by the pipeline, not here.
class TypographyValue extends TokenValue {
  /// Creates a [TypographyValue].
  const new({
    required this.familyRef,
    required this.fontSize,
    required this.fontWeight,
    this.letterSpacing,
    this.lineHeightMultiple,
  });

  /// The `{group.token}` alias target (without braces) naming the family.
  final String familyRef;

  /// Font size in logical pixels.
  final double fontSize;

  /// OpenType weight (100..900, multiple of 100).
  final int fontWeight;

  /// Optional tracking in logical pixels.
  final double? letterSpacing;

  /// Optional DTCG `lineHeight` — a unitless multiple of the font size.
  final double? lineHeightMultiple;

  @override
  TokenType get type => TokenType.typography;

  @override
  Object toJson() => <String, Object?>{
    'fontFamily': '{$familyRef}',
    'fontSize': <String, Object>{'value': fontSize, 'unit': 'px'},
    'fontWeight': fontWeight,
    if (letterSpacing != null)
      'letterSpacing': <String, Object>{'value': letterSpacing!, 'unit': 'px'},
    if (lineHeightMultiple != null) 'lineHeight': lineHeightMultiple,
  };

  @override
  bool operator ==(Object other) =>
      other is TypographyValue &&
      other.familyRef == familyRef &&
      other.fontSize == fontSize &&
      other.fontWeight == fontWeight &&
      other.letterSpacing == letterSpacing &&
      other.lineHeightMultiple == lineHeightMultiple;

  @override
  int get hashCode => Object.hash(
    familyRef,
    fontSize,
    fontWeight,
    letterSpacing,
    lineHeightMultiple,
  );
}

/// A `{group.token}` alias to another token.
@immutable
class AliasReference {
  /// Creates an [AliasReference] to the given dot [target] path.
  const new(this.target);

  /// The referenced token's dot path (without the surrounding braces).
  final String target;

  @override
  String toString() => '{$target}';

  @override
  bool operator ==(Object other) =>
      other is AliasReference && other.target == target;

  @override
  int get hashCode => target.hashCode;
}

/// A single parsed DTCG token.
class ParsedToken {
  /// Creates a [ParsedToken].
  new({
    required this.path,
    required this.type,
    required this.source,
    required this.file,
    this.value,
    this.alias,
    this.description,
    this.extensions = const <String, Object?>{},
  }) : assert(
         (value == null) != (alias == null),
         'a token has exactly one of value/alias',
       );

  /// The fully-qualified dot path (e.g. `plantao_facil.neutral.50`).
  final String path;

  /// The resolved `$type` (inherited from a group when absent on the token).
  final TokenType type;

  /// The concrete value, when this token is not an alias.
  final TokenValue? value;

  /// The alias, when this token references another token.
  final AliasReference? alias;

  /// The token's `$description`, carried into generated dartdoc.
  final String? description;

  /// The raw `$extensions` object, if any.
  final Map<String, Object?> extensions;

  /// Source file (for diagnostics).
  final String file;

  /// Raw `$value` as authored (alias string or value object), for diagnostics.
  final Object? source;

  /// Whether this token is an alias.
  bool get isAlias => alias != null;
}
