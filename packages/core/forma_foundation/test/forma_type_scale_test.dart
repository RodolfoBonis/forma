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
      final a = FormaTypeScale.fromLegacy(_uniformLegacy(10));
      final b = FormaTypeScale.fromLegacy(_uniformLegacy(20));
      expect(FormaTypeScale.lerp(a, b, 0), a);
      expect(FormaTypeScale.lerp(a, b, 1), b);
      final mid = FormaTypeScale.lerp(a, b, 0.5);
      for (final style in _styles(mid)) {
        expect(style.fontSize, 15);
      }
    });

    test('fromLegacy/toLegacy round trips, role by role', () {
      final scale = _distinct();
      final legacy = scale.toLegacy();
      // Each legacy slot carries its mapped role's style.
      expect(legacy.displayHero, scale.display);
      expect(legacy.h1, scale.headingXl);
      expect(legacy.body14, scale.bodyMd);
      expect(legacy.nav10Bold, scale.navLabelStrong);
      // Round trip is lossless.
      expect(FormaTypeScale.fromLegacy(legacy), scale);
    });

    test('toLegacy wires every role to its contract legacy slot', () {
      // The full role -> legacy-slot table. Each role of `_distinct()` has a
      // unique size, so a generated mapping that swapped or dropped a pair
      // fails here on the exact slot, not as a vague inequality.
      final scale = _distinct();
      final legacy = scale.toLegacy();
      expect(legacy.displayHero, scale.display);
      expect(legacy.h1, scale.headingXl);
      expect(legacy.h2, scale.headingLg);
      expect(legacy.h3, scale.headingMd);
      expect(legacy.h4, scale.headingSm);
      expect(legacy.title18, scale.titleLg);
      expect(legacy.title16, scale.titleMd);
      expect(legacy.title15, scale.titleSm);
      expect(legacy.body16, scale.bodyLg);
      expect(legacy.body14, scale.bodyMd);
      expect(legacy.body14Medium, scale.bodyMdStrong);
      expect(legacy.body13, scale.bodySm);
      expect(legacy.body13Bold, scale.bodySmStrong);
      expect(legacy.caption12, scale.caption);
      expect(legacy.caption12Med, scale.captionStrong);
      expect(legacy.overline10, scale.overline);
      expect(legacy.nav10, scale.navLabel);
      expect(legacy.nav10Bold, scale.navLabelStrong);
    });

    test('toLegacy keeps 18 distinct roles as 18 distinct slots', () {
      // If two roles collapsed onto one legacy slot (a non-1:1 mapping), the
      // set would shrink below 18. The distinct sizes guarantee no accidental
      // equality masks a lost role.
      final legacy = _distinct().toLegacy();
      final styles = <TextStyle>{
        legacy.displayHero,
        legacy.h1,
        legacy.h2,
        legacy.h3,
        legacy.h4,
        legacy.title18,
        legacy.title16,
        legacy.title15,
        legacy.body16,
        legacy.body14,
        legacy.body14Medium,
        legacy.body13,
        legacy.body13Bold,
        legacy.caption12,
        legacy.caption12Med,
        legacy.overline10,
        legacy.nav10,
        legacy.nav10Bold,
      };
      expect(styles, hasLength(18));
    });
  });
}

/// A legacy extension whose every slot has font size [size].
FormaTypographyExtension _uniformLegacy(double size) {
  final style = TextStyle(fontSize: size);
  return FormaTypographyExtension(
    displayHero: style,
    h1: style,
    h2: style,
    h3: style,
    h4: style,
    title18: style,
    title16: style,
    title15: style,
    body16: style,
    body14: style,
    body14Medium: style,
    body13: style,
    body13Bold: style,
    caption12: style,
    caption12Med: style,
    overline10: style,
    nav10: style,
    nav10Bold: style,
  );
}
