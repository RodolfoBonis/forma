/// Parsing and validation of DTCG concrete values (colour, dimension,
/// duration), including the colour hex/components round-trip check.
library;

import 'package:forma_tokens/src/model.dart';

/// Parses a DTCG colour `$value` object and verifies its round-trip.
///
/// The `hex` is authoritative for the 8-bit channels; the `components` floats
/// must round (× 255) to the same bytes, otherwise a [TokenError] is thrown so
/// a value cannot silently carry two different colours.
ColorValue parseColorValue(Object? raw, {required String file, String? path}) {
  if (raw is! Map) {
    throw TokenError(
      r'colour $value must be an object',
      file: file,
      path: path,
    );
  }
  final space = raw['colorSpace'];
  if (space != 'srgb') {
    throw TokenError(
      'colour colorSpace must be "srgb" (got ${space ?? 'none'})',
      file: file,
      path: path,
    );
  }
  final hex = raw['hex'];
  if (hex is! String) {
    throw TokenError(
      r'colour $value must carry a "hex"',
      file: file,
      path: path,
    );
  }
  final bytes = _parseHex(hex, file: file, path: path);
  final componentsRaw = raw['components'];
  if (componentsRaw is! List || componentsRaw.length != 3) {
    throw TokenError(
      'colour "components" must be a 3-element array',
      file: file,
      path: path,
    );
  }
  final components = <double>[
    for (final c in componentsRaw) _asDouble(c, file: file, path: path),
  ];
  for (var i = 0; i < 3; i++) {
    final c = components[i];
    if (c < 0 || c > 1) {
      throw TokenError(
        'colour component #$i must be within 0..1 (got $c)',
        file: file,
        path: path,
      );
    }
    final fromComponent = (c * 255).round();
    if (fromComponent != bytes[i]) {
      throw TokenError(
        'colour components and hex disagree on channel #$i: '
        'component $c → $fromComponent, hex $hex → ${bytes[i]}',
        file: file,
        path: path,
      );
    }
  }

  final alphaRaw = raw['alpha'];
  final alphaComponent = alphaRaw == null
      ? 1.0
      : _asDouble(alphaRaw, file: file, path: path);
  if (alphaComponent < 0 || alphaComponent > 1) {
    throw TokenError(
      'colour alpha must be within 0..1 (got $alphaComponent)',
      file: file,
      path: path,
    );
  }
  final alphaByte = bytes.length == 4
      ? bytes[3]
      : (alphaComponent * 255).round();
  if (bytes.length == 4 && (alphaComponent * 255).round() != alphaByte) {
    throw TokenError(
      'colour alpha and hex alpha disagree: alpha $alphaComponent vs hex $hex',
      file: file,
      path: path,
    );
  }

  return ColorValue(
    red: bytes[0],
    green: bytes[1],
    blue: bytes[2],
    alpha: alphaByte,
    components: components,
    alphaComponent: alphaComponent,
  );
}

/// Builds a [ColorValue] from a hex string (`#RRGGBB`, `RRGGBB`, `#RRGGBBAA`).
///
/// Used by the `hex` helper subcommand and by tests. The components are the
/// exact `byte / 255` floats so the value round-trips to the same hex.
ColorValue colorValueFromHex(String input) {
  final bytes = _parseHex(input, file: '<hex>');
  final alphaByte = bytes.length == 4 ? bytes[3] : 0xFF;
  return ColorValue(
    red: bytes[0],
    green: bytes[1],
    blue: bytes[2],
    alpha: alphaByte,
    components: <double>[bytes[0] / 255, bytes[1] / 255, bytes[2] / 255],
    alphaComponent: alphaByte / 255,
  );
}

/// Linearly interpolates between [a] and [b] by [t] (0..1), reproducing
/// Flutter's `Color.lerp(a, b, t)` byte-for-byte — the value a
/// `com.forma.mix` slot's generated `Color.lerp(...)` expression produces at
/// runtime.
///
/// Flutter does **not** interpolate the 8-bit channels directly. A `Color`
/// stores each channel as a normalised 0..1 double (`byte / 255`); `Color.lerp`
/// computes `a * (1 - t) + b * t` on those doubles (`dart:ui`'s `lerpDouble`),
/// clamps to 0..1, and `Color.toARGB32` maps each back with
/// `(channel * 255.0).round().clamp(0, 255)`. Interpolating the ints directly
/// can land one unit off at a `.5` boundary (e.g. terracotta 400→300 at
/// t = 0.5 rounds to `#E3…`, not `#E4…`), so the tool's value would disagree
/// with what the app renders. See `Color.lerp` and `toARGB32` in the SDK's
/// `sky_engine` `painting.dart`.
///
/// The returned value's `components` are the exact `byte / 255` floats so it
/// round-trips to the same hex.
ColorValue lerpColorValue(ColorValue a, ColorValue b, double t) {
  int mix(int x, int y) {
    // _lerpDouble: a * (1 - t) + b * t on the normalised 0..1 channels.
    final lerped = (x / 255.0) * (1.0 - t) + (y / 255.0) * t;
    // clampDouble(..., 0, 1), then _floatToInt8: (v * 255).round().clamp.
    final clamped = lerped.clamp(0.0, 1.0);
    return (clamped * 255.0).round().clamp(0, 255);
  }

  final r = mix(a.red, b.red);
  final g = mix(a.green, b.green);
  final blue = mix(a.blue, b.blue);
  final alpha = mix(a.alpha, b.alpha);
  return ColorValue(
    red: r,
    green: g,
    blue: blue,
    alpha: alpha,
    components: <double>[r / 255, g / 255, blue / 255],
    alphaComponent: alpha / 255,
  );
}

/// Parses a DTCG dimension `$value` object.
DimensionValue parseDimensionValue(
  Object? raw, {
  required String file,
  String? path,
}) {
  if (raw is! Map) {
    throw TokenError(
      r'dimension $value must be an object',
      file: file,
      path: path,
    );
  }
  final value = raw['value'];
  final unit = raw['unit'];
  if (value is! num) {
    throw TokenError(
      'dimension "value" must be a number',
      file: file,
      path: path,
    );
  }
  if (!value.isFinite) {
    throw TokenError(
      'dimension "value" must be a finite number (got $value)',
      file: file,
      path: path,
    );
  }
  if (unit != 'px' && unit != 'rem') {
    throw TokenError(
      'dimension "unit" must be "px" or "rem" (got ${unit ?? 'none'})',
      file: file,
      path: path,
    );
  }
  if (unit == 'rem') {
    throw TokenError(
      'Forma dimensions are authored in px, not rem',
      file: file,
      path: path,
    );
  }
  return DimensionValue(value, unit as String);
}

/// Parses a DTCG duration `$value` object.
DurationValue parseDurationValue(
  Object? raw, {
  required String file,
  String? path,
}) {
  if (raw is! Map) {
    throw TokenError(
      r'duration $value must be an object',
      file: file,
      path: path,
    );
  }
  final value = raw['value'];
  final unit = raw['unit'];
  if (value is! num) {
    throw TokenError(
      'duration "value" must be a number',
      file: file,
      path: path,
    );
  }

  if (!value.isFinite) {
    throw TokenError(
      'duration "value" must be a finite number (got $value)',
      file: file,
      path: path,
    );
  }
  if (unit != 'ms' && unit != 's') {
    throw TokenError(
      'duration "unit" must be "ms" or "s" (got ${unit ?? 'none'})',
      file: file,
      path: path,
    );
  }
  if (value < 0) {
    throw TokenError(
      'duration "value" must not be negative (got $value)',
      file: file,
      path: path,
    );
  }
  return DurationValue(value, unit as String);
}

/// Parses a DTCG `fontWeight` `$value` — a bare number in 1..1000 (DTCG
/// 2025.10 §8.3).
///
/// Forma authors integers, so a non-integer (e.g. `450.5`) or a value outside
/// 1..1000 is a [TokenError] naming the file and token. The DTCG well-known
/// weight-name aliases (`"bold"`, `"regular"`, …) are not supported: author
/// the number.
FontWeightValue parseFontWeightValue(
  Object? raw, {
  required String file,
  String? path,
}) {
  if (raw is num && !raw.isFinite) {
    // A non-finite number (e.g. a JSON `1e400`, which decodes to Infinity)
    // would reach `toInt()` and throw an UnsupportedError instead of a
    // TokenError, so reject it here with a located message.
    throw TokenError(
      'fontWeight must be a finite integer in 1..1000 (got $raw)',
      file: file,
      path: path,
    );
  }
  if (raw is! num || raw is double && raw != raw.truncateToDouble()) {
    throw TokenError(
      'fontWeight must be an integer in 1..1000 (got ${raw ?? 'none'})',
      file: file,
      path: path,
    );
  }
  final weight = raw.toInt();
  if (weight < 1 || weight > 1000) {
    throw TokenError(
      'fontWeight must be within 1..1000 (got $weight)',
      file: file,
      path: path,
    );
  }
  return FontWeightValue(weight);
}

/// The keys a DTCG `shadow` layer object may carry; anything else is a typo and
/// rejected so a misspelt key cannot silently drop a property.
const _shadowKeys = <String>{'color', 'offsetX', 'offsetY', 'blur', 'spread'};

/// Parses a DTCG `shadow` `$value` — a single layer object or an array of them
/// — into a [ShadowValue].
///
/// Each layer needs a `color` (a colour `$value`), `offsetX`/`offsetY`, `blur`
/// and `spread` (px dimensions). A missing field, an unknown field, a
/// non-colour colour, a non-px dimension, a negative blur, or an empty array is
/// a [TokenError] naming the file and token.
ShadowValue parseShadowValue(
  Object? raw, {
  required String file,
  String? path,
}) {
  final layersRaw = raw is List ? raw : <Object?>[raw];
  if (layersRaw.isEmpty) {
    throw TokenError(
      'shadow must have at least one layer (got an empty array)',
      file: file,
      path: path,
    );
  }
  final layers = <ShadowLayer>[
    for (final layer in layersRaw)
      _parseShadowLayer(layer, file: file, path: path),
  ];
  return ShadowValue(layers);
}

ShadowLayer _parseShadowLayer(
  Object? raw, {
  required String file,
  String? path,
}) {
  if (raw is! Map) {
    throw TokenError(
      'a shadow layer must be an object with color, offsetX, offsetY, blur '
      'and spread',
      file: file,
      path: path,
    );
  }
  for (final key in raw.keys) {
    // A shadow layer is a plain property bag, not a DTCG token, so it carries
    // no $-prefixed metadata; reject any key outside [_shadowKeys], a
    // $-prefixed one included, rather than silently dropping it.
    if (!_shadowKeys.contains(key)) {
      throw TokenError(
        'shadow layer has unknown property "$key" (allowed: '
        '${_shadowKeys.join(', ')})',
        file: file,
        path: path,
      );
    }
  }
  for (final key in _shadowKeys) {
    if (!raw.containsKey(key)) {
      throw TokenError(
        'shadow layer is missing "$key"',
        file: file,
        path: path,
      );
    }
  }
  final color = parseColorValue(raw['color'], file: file, path: path);
  double px(String key) =>
      parseDimensionValue(raw[key], file: file, path: path).value.toDouble();
  final blur = px('blur');
  if (blur < 0) {
    throw TokenError(
      'shadow "blur" must not be negative (got $blur)',
      file: file,
      path: path,
    );
  }
  return ShadowLayer(
    color: color,
    offsetX: px('offsetX'),
    offsetY: px('offsetY'),
    blur: blur,
    spread: px('spread'),
  );
}

/// Parses a DTCG `cubicBezier` `$value` — an array of exactly four numbers
/// `[x1, y1, x2, y2]` — into a [CubicBezierValue].
///
/// The spec constrains the control-point x coordinates (x1, x2) to 0..1; an
/// array of the wrong length, a non-number element, or an x coordinate outside
/// 0..1 is a [TokenError] naming the file and token.
CubicBezierValue parseCubicBezierValue(
  Object? raw, {
  required String file,
  String? path,
}) {
  if (raw is! List || raw.length != 4) {
    throw TokenError(
      'cubicBezier must be an array of exactly four numbers [x1, y1, x2, y2]',
      file: file,
      path: path,
    );
  }
  final nums = <double>[
    for (final n in raw) _asDouble(n, file: file, path: path),
  ];
  for (final i in <int>[0, 2]) {
    if (nums[i] < 0 || nums[i] > 1) {
      throw TokenError(
        'cubicBezier control-point x coordinate #$i must be within 0..1 '
        '(got ${nums[i]})',
        file: file,
        path: path,
      );
    }
  }
  return CubicBezierValue(x1: nums[0], y1: nums[1], x2: nums[2], y2: nums[3]);
}

/// The keys a DTCG `typography` composite `$value` may carry; anything else is
/// a typo and rejected so a misspelt key cannot silently drop a property.
const _typographyKeys = <String>{
  'fontFamily',
  'fontSize',
  'fontWeight',
  'letterSpacing',
  'lineHeight',
};

/// Parses a DTCG `typography` composite `$value` object.
///
/// Forma authors `fontSize`, `letterSpacing` and `lineHeight` as px dimensions
/// (`{ "value": 16, "unit": "px" }`); `lineHeight` is the line box height in px
/// (the generator divides it by `fontSize` to get `TextStyle.height`).
/// `fontFamily` must be a `"{group.token}"` alias to a brand `fontFamily`
/// token, and `fontWeight` an integer in 100..900 (a multiple of 100, so it
/// maps onto a Flutter `FontWeight`).
TypographyValue parseTypographyValue(
  Object? raw, {
  required String file,
  String? path,
}) {
  if (raw is! Map) {
    throw TokenError(
      r'typography $value must be an object',
      file: file,
      path: path,
    );
  }
  for (final key in raw.keys) {
    if (key is String && key.startsWith(r'$')) continue;
    if (!_typographyKeys.contains(key)) {
      throw TokenError(
        'typography token has unknown property "$key" (allowed: '
        '${_typographyKeys.join(', ')})',
        file: file,
        path: path,
      );
    }
  }

  final familyRaw = raw['fontFamily'];
  if (familyRaw is! String) {
    throw TokenError(
      'typography "fontFamily" must be a "{group.token}" alias to a brand '
      'fontFamily token',
      file: file,
      path: path,
    );
  }
  final familyTrimmed = familyRaw.trim();
  if (!familyTrimmed.startsWith('{') || !familyTrimmed.endsWith('}')) {
    throw TokenError(
      'typography "fontFamily" must be an alias wrapped in "{...}" (got '
      '"$familyRaw")',
      file: file,
      path: path,
    );
  }
  final familyRef = familyTrimmed.substring(1, familyTrimmed.length - 1).trim();
  if (familyRef.isEmpty) {
    throw TokenError(
      'typography "fontFamily" alias is empty',
      file: file,
      path: path,
    );
  }

  final size = parseDimensionValue(raw['fontSize'], file: file, path: path);
  if (size.value <= 0) {
    throw TokenError(
      'typography "fontSize" must be positive (got ${size.value})',
      file: file,
      path: path,
    );
  }

  final weightRaw = raw['fontWeight'];
  if (weightRaw is! int) {
    throw TokenError(
      'typography "fontWeight" must be an integer in 100..900',
      file: file,
      path: path,
    );
  }
  if (weightRaw < 100 || weightRaw > 900 || weightRaw % 100 != 0) {
    throw TokenError(
      'typography "fontWeight" must be a multiple of 100 within 100..900 '
      '(got $weightRaw)',
      file: file,
      path: path,
    );
  }

  double? optionalPx(String key) {
    if (!raw.containsKey(key)) return null;
    return parseDimensionValue(
      raw[key],
      file: file,
      path: path,
    ).value.toDouble();
  }

  // DTCG `lineHeight` is a unitless number (a multiple of the font size), not a
  // dimension; reject an object/dimension so files stay conformant. The px line
  // box height, when authored, lives in the token's `com.forma.lineHeightPx`
  // extension (read by the pipeline).
  double? lineHeightMultiple;
  if (raw.containsKey('lineHeight')) {
    final lh = raw['lineHeight'];
    if (lh is! num) {
      throw TokenError(
        'typography "lineHeight" must be a number (a multiple of the font '
        'size); put the px line box height in the "com.forma.lineHeightPx" '
        'extension instead',
        file: file,
        path: path,
      );
    }
    if (lh <= 0) {
      throw TokenError(
        'typography "lineHeight" must be positive (got $lh)',
        file: file,
        path: path,
      );
    }
    lineHeightMultiple = lh.toDouble();
  }

  return TypographyValue(
    familyRef: familyRef,
    fontSize: size.value.toDouble(),
    fontWeight: weightRaw,
    letterSpacing: optionalPx('letterSpacing'),
    lineHeightMultiple: lineHeightMultiple,
  );
}

List<int> _parseHex(String input, {required String file, String? path}) {
  var hex = input.trim();
  if (hex.startsWith('#')) hex = hex.substring(1);
  if (hex.length != 6 && hex.length != 8) {
    throw TokenError(
      'hex must be 6 or 8 digits (got "$input")',
      file: file,
      path: path,
    );
  }
  if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(hex)) {
    throw TokenError(
      'hex has non-hex digits: "$input"',
      file: file,
      path: path,
    );
  }
  return <int>[
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];
}

double _asDouble(Object? raw, {required String file, String? path}) {
  if (raw is num) {
    if (!raw.isFinite) {
      throw TokenError(
        'expected a finite number (got $raw)',
        file: file,
        path: path,
      );
    }
    return raw.toDouble();
  }
  throw TokenError('expected a number (got $raw)', file: file, path: path);
}

/// Emits a [num] as a Dart double literal without a needless `.0`.
String numLiteral(num value) {
  if (value is int) return value.toString();
  if (value == value.truncateToDouble()) return value.toInt().toString();
  return value.toString();
}

/// The `Color(0x........)` literal for [value].
String colorLiteral(ColorValue value) {
  final hex = value.argb.toRadixString(16).padLeft(8, '0').toUpperCase();
  return 'Color(0x$hex)';
}

/// The `Duration(milliseconds: N)` literal for a [value].
String durationLiteral(DurationValue value) =>
    'Duration(milliseconds: ${value.milliseconds})';
