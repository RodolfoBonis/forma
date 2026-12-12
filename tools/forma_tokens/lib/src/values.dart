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
  if (unit != 'ms' && unit != 's') {
    throw TokenError(
      'duration "unit" must be "ms" or "s" (got ${unit ?? 'none'})',
      file: file,
      path: path,
    );
  }
  return DurationValue(value, unit as String);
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
  if (raw is num) return raw.toDouble();
  throw TokenError('expected a number (got $raw)', file: file, path: path);
}
