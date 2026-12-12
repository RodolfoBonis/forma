/// WCAG 2.x relative-contrast maths over resolved colour values.
library;

import 'package:forma_tokens/src/model.dart';

/// The WCAG 2.x contrast ratio between [a] and [b], in the range 1..21.
///
/// Order-independent. Black on white (and vice versa) is 21:1; a colour on
/// itself is 1:1. Both colours are assumed opaque: a translucent foreground
/// must be [compositeOver] its background first, and a translucent background
/// has no defined contrast (reject it upstream).
double contrastRatio(ColorValue a, ColorValue b) {
  final la = a.relativeLuminance;
  final lb = b.relativeLuminance;
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Composites a (possibly translucent) foreground [fg] over an opaque
/// background [bg] using straight-alpha "source-over", returning the opaque
/// colour a viewer actually sees.
///
/// A fully opaque [fg] is returned unchanged. The alpha used is
/// [ColorValue.alphaComponent]; the result is always fully opaque.
ColorValue compositeOver(ColorValue fg, ColorValue bg) {
  final a = fg.alphaComponent;
  if (a >= 1) return fg;
  int blend(int f, int b) => (f * a + b * (1 - a)).round();
  final r = blend(fg.red, bg.red);
  final g = blend(fg.green, bg.green);
  final b = blend(fg.blue, bg.blue);
  return ColorValue(
    red: r,
    green: g,
    blue: b,
    alpha: 0xFF,
    components: <double>[r / 255, g / 255, b / 255],
    alphaComponent: 1,
  );
}

/// Rounds a ratio to two decimals for human-readable reporting.
double roundRatio(double ratio) => (ratio * 100).round() / 100;
