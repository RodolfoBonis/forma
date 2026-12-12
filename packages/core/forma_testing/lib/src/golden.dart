import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Device pixel ratio used for every Forma golden.
///
/// Fixed at `1.0` so a golden's pixel dimensions equal its logical [Size] and
/// rasterisation does not depend on the host's display density.
const double kGoldenDevicePixelRatio = 1;

/// Default logical surface size for Forma goldens.
const Size kGoldenSurfaceSize = Size(720, 900);

/// Deterministic frames pumped after the first build, instead of
/// [WidgetTester.pumpAndSettle].
///
/// The first frame flushes layout; the second advances past short entry /
/// implicit animations and lands any perpetual animation (spinners, shimmer) on
/// a fixed phase, so repeated runs produce identical pixels. `pumpAndSettle`
/// must never be used with perpetual animations — it would hang.
const List<Duration> kGoldenSettleFrames = <Duration>[
  Duration(milliseconds: 16),
  Duration(milliseconds: 600),
];

const Key _goldenRootKey = ValueKey<String>('forma_golden_root');

/// Fixes [tester]'s surface to [size] at [kGoldenDevicePixelRatio] and
/// registers tear-down that resets the view after the test.
///
/// Call this (or [expectWidgetMatchesGolden], which calls it) before pumping so
/// every golden uses the same surface regardless of the test's defaults.
void useGoldenSurface(WidgetTester tester, {Size size = kGoldenSurfaceSize}) {
  tester.view.devicePixelRatio = kGoldenDevicePixelRatio;
  // dpr is 1.0, so physical pixels == logical pixels == [size].
  tester.view.physicalSize = size * kGoldenDevicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps [widget] at a fixed [size] / device pixel ratio and compares the whole
/// rendered surface against the golden file at [path].
///
/// Advances the deterministic [frames] after the first build and never calls
/// [WidgetTester.pumpAndSettle], so stories with perpetual animations stay
/// comparable. The captured image covers the full surface (the matcher walks up
/// to the root repaint boundary).
///
/// Shadows are painted for real while the golden is captured. `flutter_test`
/// normally replaces every shadow with a solid outline, which would hide a
/// change to an elevation's blur or spread; the flag is restored before
/// returning because the test binding asserts on it at tear-down.
Future<void> expectWidgetMatchesGolden(
  WidgetTester tester,
  Widget widget, {
  required String path,
  Size size = kGoldenSurfaceSize,
  List<Duration> frames = kGoldenSettleFrames,
}) async {
  useGoldenSurface(tester, size: size);
  debugDisableShadows = false;
  try {
    await tester.pumpWidget(KeyedSubtree(key: _goldenRootKey, child: widget));
    for (final frame in frames) {
      await tester.pump(frame);
    }
    await expectLater(find.byKey(_goldenRootKey), matchesGoldenFile(path));
  } finally {
    debugDisableShadows = true;
  }
}
