import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Environment variable that sets the golden tolerance, as a percentage of the
/// image's pixels (`0.5` means half a percent).
///
/// Unset means an exact comparison.
const String kGoldenTolerancePercentEnv = 'FORMA_GOLDEN_TOLERANCE_PERCENT';

/// Reads the golden tolerance from [environment] as a fraction between 0 and 1.
///
/// Returns `0` (exact comparison) when [kGoldenTolerancePercentEnv] is unset or
/// empty. Throws a [FormatException] for a value that is not a number between
/// 0 and 100, so a typo cannot silently turn the comparison off or on.
double goldenToleranceFromEnvironment([Map<String, String>? environment]) {
  final raw = (environment ?? Platform.environment)[kGoldenTolerancePercentEnv];
  if (raw == null || raw.trim().isEmpty) return 0;
  final percent = double.tryParse(raw.trim());
  if (percent == null || percent < 0 || percent > 100) {
    throw FormatException(
      '$kGoldenTolerancePercentEnv must be a number between 0 and 100',
      raw,
    );
  }
  return percent / 100;
}

/// A [LocalFileComparator] that can accept a small share of differing pixels
/// and keeps the failure images of different goldens apart.
///
/// Two machines do not rasterise curves and glyph edges identically, so a
/// golden generated on one fails an exact comparison on the other by a few
/// dozen anti-aliased pixels. [tolerance] lets such a machine still catch a
/// broken layout, a missing font or a changed fill on a large area. It cannot
/// catch a change smaller than itself, so the machine that generated the
/// goldens compares with a tolerance of `0`.
class FormaGoldenComparator extends LocalFileComparator {
  /// Creates a comparator for goldens relative to [testFile], accepting up to
  /// [tolerance] (a fraction between 0 and 1) of differing pixels.
  new(super.testFile, {this.tolerance = 0})
    : assert(
        tolerance >= 0 && tolerance <= 1,
        'tolerance is a fraction between 0 and 1',
      );

  /// Largest share of differing pixels still accepted, between 0 and 1.
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }

  /// Mirrors the golden's own directory under `failures/`.
  ///
  /// The default puts every failure image in one flat directory named after
  /// the golden's file name only, so the same story under two themes would
  /// overwrite each other's images.
  @override
  File getFailureFile(String failure, Uri golden, Uri basedir) {
    final segments = golden.pathSegments;
    final fileName = segments.last;
    final dot = fileName.lastIndexOf('.');
    final name = dot > 0 ? fileName.substring(0, dot) : fileName;
    final relative = <String>[
      'failures',
      ...segments.take(segments.length - 1),
      '${name}_$failure.png',
    ].map(Uri.encodeComponent).join('/');
    return File.fromUri(basedir.resolve(relative));
  }
}

/// Replaces the active golden comparator with a [FormaGoldenComparator] for
/// the rest of the current test file.
///
/// Call it from `setUpAll`. [tolerance] defaults to
/// [goldenToleranceFromEnvironment], which is `0` unless the run opted in.
void useFormaGoldenComparator({double? tolerance}) {
  final previous = goldenFileComparator;
  if (previous is! LocalFileComparator) {
    throw StateError(
      'useFormaGoldenComparator needs a LocalFileComparator, found '
      '${previous.runtimeType}',
    );
  }
  goldenFileComparator = FormaGoldenComparator(
    previous.basedir.resolve('golden_test.dart'),
    tolerance: tolerance ?? goldenToleranceFromEnvironment(),
  );
  addTearDown(() => goldenFileComparator = previous);
}
