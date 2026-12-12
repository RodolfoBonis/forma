/// WCAG 2.x relative-contrast maths over resolved colour values.
library;

import 'package:forma_tokens/src/model.dart';

/// The WCAG 2.x contrast ratio between [a] and [b], in the range 1..21.
///
/// Order-independent. Black on white (and vice versa) is 21:1; a colour on
/// itself is 1:1.
double contrastRatio(ColorValue a, ColorValue b) {
  final la = a.relativeLuminance;
  final lb = b.relativeLuminance;
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Rounds a ratio to two decimals for human-readable reporting.
double roundRatio(double ratio) => (ratio * 100).round() / 100;
