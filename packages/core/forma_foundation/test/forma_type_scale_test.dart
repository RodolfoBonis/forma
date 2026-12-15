import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A scale whose every role carries a unique [TextStyle] (size = index+1, with
/// a distinct letterSpacing too), so any mis-wiring fails loudly.
FormaTypeScale _distinct() {
  TextStyle s(int i) =>
      TextStyle(fontSize: (i + 1).toDouble(), letterSpacing: (i + 1) / 100);
  return FormaTypeScale(
    display: s(0),
    headingXl: s(1),
    headingLg: s(2),
    headingMd: s(3),
    headingSm: s(4),
    titleLg: s(5),
    titleMd: s(6),
    titleSm: s(7),
    bodyLg: s(8),
    bodyMd: s(9),
    bodyMdStrong: s(10),
    bodySm: s(11),
    bodySmStrong: s(12),
    caption: s(13),
    captionStrong: s(14),
    overline: s(15),
    navLabel: s(16),
    navLabelStrong: s(17),
  );
}

/// A scale whose every role has font size [size].
FormaTypeScale _uniform(double size) {
  final style = TextStyle(fontSize: size);
  return FormaTypeScale(
    display: style,
    headingXl: style,
    headingLg: style,
    headingMd: style,
    headingSm: style,
    titleLg: style,
    titleMd: style,
    titleSm: style,
    bodyLg: style,
    bodyMd: style,
    bodyMdStrong: style,
    bodySm: style,
    bodySmStrong: style,
    caption: style,
    captionStrong: style,
    overline: style,
    navLabel: style,
    navLabelStrong: style,
  );
}

List<TextStyle> _styles(FormaTypeScale t) => <TextStyle>[
  t.display,
  t.headingXl,
  t.headingLg,
  t.headingMd,
  t.headingSm,
  t.titleLg,
  t.titleMd,
  t.titleSm,
  t.bodyLg,
  t.bodyMd,
  t.bodyMdStrong,
  t.bodySm,
  t.bodySmStrong,
  t.caption,
  t.captionStrong,
  t.overline,
  t.navLabel,
  t.navLabelStrong,
];

void main() {
  group('FormaTypeScale', () {
    test('equality and copyWith', () {
      final a = _distinct();
      expect(a, _distinct());
      expect(a.hashCode, _distinct().hashCode);
      final b = a.copyWith(bodyMd: const TextStyle(fontSize: 99));
      expect(b.bodyMd.fontSize, 99);
      expect(b.display, a.display);
      expect(b, isNot(a));
    });

    test('lerp at 0, 0.5 and 1', () {
      final a = _uniform(10);
      final b = _uniform(20);
      expect(FormaTypeScale.lerp(a, b, 0), a);
      expect(FormaTypeScale.lerp(a, b, 1), b);
      final mid = FormaTypeScale.lerp(a, b, 0.5);
      for (final style in _styles(mid)) {
        expect(style.fontSize, 15);
      }
    });

    test('lerp blends every role independently', () {
      final mid = FormaTypeScale.lerp(_distinct(), _uniform(100), 0.5);
      // display (size 1) -> (1 + 100) / 2 = 50.5; bodyMd (size 10) -> 55.
      expect(mid.display.fontSize, 50.5);
      expect(mid.bodyMd.fontSize, 55);
    });
  });
}
