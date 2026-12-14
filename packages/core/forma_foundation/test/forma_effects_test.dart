import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FormaElevation', () {
    const a = FormaElevation(
      level1: <BoxShadow>[BoxShadow(blurRadius: 2)],
      level2: <BoxShadow>[BoxShadow(blurRadius: 4)],
      level3: <BoxShadow>[BoxShadow(blurRadius: 8)],
    );
    const b = FormaElevation(
      level1: <BoxShadow>[BoxShadow(blurRadius: 10), BoxShadow(blurRadius: 20)],
      level2: <BoxShadow>[BoxShadow(blurRadius: 40)],
      level3: <BoxShadow>[BoxShadow(blurRadius: 80)],
    );

    test('== and hashCode are value-based (list contents, not identity)', () {
      const aCopy = FormaElevation(
        level1: <BoxShadow>[BoxShadow(blurRadius: 2)],
        level2: <BoxShadow>[BoxShadow(blurRadius: 4)],
        level3: <BoxShadow>[BoxShadow(blurRadius: 8)],
      );
      expect(a, aCopy);
      expect(a.hashCode, aCopy.hashCode);
      expect(a, isNot(b));
    });

    test('copyWith replaces only the given level', () {
      final c = a.copyWith(
        level2: const <BoxShadow>[BoxShadow(blurRadius: 99)],
      );
      expect(c.level2.single.blurRadius, 99);
      expect(c.level1, a.level1);
    });

    test('lerp blends layers, padding when the lists differ in length', () {
      // a.level1 has one layer, b.level1 has two: BoxShadow.lerpList pads the
      // shorter list with zero-size shadows, so the result has two layers.
      final mid = FormaElevation.lerp(a, b, 0.5);
      expect(mid.level1, hasLength(2));

      // Same-length levels blend their single layer's blur numerically.
      expect(mid.level2.single.blurRadius, (4 + 40) / 2);
      // At t=0 the common layer reproduces a's; the padded extra layer is b's
      // scaled to nothing, so the result has two layers (not equal to a).
      final atZero = FormaElevation.lerp(a, b, 0);
      expect(atZero.level1, hasLength(2));
      expect(atZero.level1.first, a.level1.first);
      // At t=1 every layer reaches b (common layers lerp to b, padded layers
      // scale up to b), so the result equals b.
      expect(FormaElevation.lerp(a, b, 1), b);
    });
  });

  group('FormaMotion', () {
    const a = FormaMotion(
      instant: Duration(milliseconds: 100),
      fast: Duration(milliseconds: 200),
      base: Duration(milliseconds: 300),
      slow: Duration(milliseconds: 400),
      standard: Cubic(0.2, 0, 0.4, 1),
      decelerate: Cubic(0, 0, 0.5, 1),
      inOut: Cubic(0.4, 0, 0.6, 1),
    );
    const b = FormaMotion(
      instant: Duration(milliseconds: 200),
      fast: Duration(milliseconds: 400),
      base: Duration(milliseconds: 600),
      slow: Duration(milliseconds: 800),
      standard: Cubic(0.1, 0, 0.9, 1),
      decelerate: Cubic(0.1, 0, 0.9, 1),
      inOut: Cubic(0.1, 0, 0.9, 1),
    );

    test('== uses value for durations and identity for curves', () {
      // `aCopy` repeats `a`'s exact const literals. Durations compare by value;
      // curves compare by identity, since a `Curve` (e.g. `Cubic`) has no value
      // `==`. `aCopy` equals `a` only because identical const curve literals
      // are canonicalised to the same instance.
      const aCopy = FormaMotion(
        instant: Duration(milliseconds: 100),
        fast: Duration(milliseconds: 200),
        base: Duration(milliseconds: 300),
        slow: Duration(milliseconds: 400),
        standard: Cubic(0.2, 0, 0.4, 1),
        decelerate: Cubic(0, 0, 0.5, 1),
        inOut: Cubic(0.4, 0, 0.6, 1),
      );
      expect(a, aCopy);
      expect(a.hashCode, aCopy.hashCode);
      expect(a, isNot(b));

      // Two motions whose only difference is a separately-constructed curve of
      // the SAME control points are NOT equal: `Cubic` compares by identity, so
      // this `==` is not a value comparison for curves. (The control points
      // come from a runtime list so the two `Cubic`s are distinct instances,
      // not canonicalised const literals.)
      final pts = <double>[0.9, 0, 0.1, 1];
      final left = a.copyWith(standard: Cubic(pts[0], pts[1], pts[2], pts[3]));
      final right = a.copyWith(standard: Cubic(pts[0], pts[1], pts[2], pts[3]));
      expect(left, isNot(right));
    });

    test('copyWith replaces only the given value', () {
      final c = a.copyWith(base: const Duration(milliseconds: 999));
      expect(c.base, const Duration(milliseconds: 999));
      expect(c.fast, a.fast);
    });

    test('lerp blends durations numerically and switches curves at 0.5', () {
      final mid = FormaMotion.lerp(a, b, 0.5);
      expect(mid.base, const Duration(milliseconds: 450));
      // Curve switches at the midpoint: a's below 0.5, b's from 0.5.
      expect(FormaMotion.lerp(a, b, 0.49).standard, a.standard);
      expect(mid.standard, b.standard);
      expect(FormaMotion.lerp(a, b, 0), a);
      expect(FormaMotion.lerp(a, b, 1), b);
    });
  });

  group('FormaEffectsDefaults', () {
    test('elevation matches the component shadows it was derived from', () {
      // level1 — forma_push_notification.dart: black 8% alpha, y4, blur 12.
      final l1 = FormaEffectsDefaults.elevation.level1.single;
      expect(l1.color, const Color.fromRGBO(0, 0, 0, 0.08));
      expect(l1.offset, const Offset(0, 4));
      expect(l1.blurRadius, 12);
      expect(l1.spreadRadius, 0);
      // level2 — forma_toast.dart: 0x1F000000, y8, blur 24.
      final l2 = FormaEffectsDefaults.elevation.level2.single;
      expect(l2.color, const Color(0x1F000000));
      expect(l2.offset, const Offset(0, 8));
      expect(l2.blurRadius, 24);
      // level3 — forma_dialog.dart: 0x33000000, y16, blur 32.
      final l3 = FormaEffectsDefaults.elevation.level3.single;
      expect(l3.color, const Color(0x33000000));
      expect(l3.offset, const Offset(0, 16));
      expect(l3.blurRadius, 32);
    });

    test('durations alias the FormaDurations primitives where they match', () {
      expect(
        FormaEffectsDefaults.motion.instant,
        const Duration(milliseconds: 120),
      );
      expect(FormaEffectsDefaults.motion.fast, FormaDurations.fade);
      expect(FormaEffectsDefaults.motion.base, FormaDurations.smart);
      expect(FormaEffectsDefaults.motion.slow, FormaDurations.slow);
    });

    test('easing curves match the Flutter Curves control points exactly', () {
      // The generated Cubic for each role must equal the corresponding
      // Curves.* constant's control points, so a later component migration
      // renders identically.
      void expectCubic(Curve curve, Cubic expected) {
        expect(curve, isA<Cubic>());
        final c = curve as Cubic;
        expect(c.a, expected.a);
        expect(c.b, expected.b);
        expect(c.c, expected.c);
        expect(c.d, expected.d);
      }

      expectCubic(FormaEffectsDefaults.motion.standard, Curves.easeOutCubic);
      expectCubic(FormaEffectsDefaults.motion.decelerate, Curves.easeOut);
      expectCubic(FormaEffectsDefaults.motion.inOut, Curves.easeInOut);
    });
  });
}
