import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FormaTypographyExtension', () {
    test('lerp interpolates between two scales', () {
      final a = FormaTypographyExtension.fromFont('Inter');
      final b = FormaTypographyExtension.fromFont('Roboto');

      expect(a.lerp(b, 0).body16.fontSize, 16);
      expect(a.lerp(null, 0.5), same(a));
    });

    test('fromFont carries a package-resolved family on every slot', () {
      // A font bundled in a package registers as `packages/<package>/<family>`.
      // fromFont must pass that name straight through on all 18 slots, so a
      // brand/app can name its bundled font and have text actually resolve.
      const family = 'packages/forma_theme_x/Inter';
      final ext = FormaTypographyExtension.fromFont(family);
      final slots = <TextStyle>[
        ext.displayHero,
        ext.h1,
        ext.h2,
        ext.h3,
        ext.h4,
        ext.title18,
        ext.title16,
        ext.title15,
        ext.body16,
        ext.body14,
        ext.body14Medium,
        ext.body13,
        ext.body13Bold,
        ext.caption12,
        ext.caption12Med,
        ext.overline10,
        ext.nav10,
        ext.nav10Bold,
      ];
      expect(slots, hasLength(18));
      for (final style in slots) {
        expect(style.fontFamily, family);
      }
    });
  });
}
