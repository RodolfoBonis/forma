import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Environment variable that sets the golden tolerance, as a percentage of the
/// golden's content pixels (`15` means fifteen percent).
///
/// Unset means an exact comparison. See [FormaGoldenComparator.tolerance].
const String kGoldenTolerancePercentEnv = 'FORMA_GOLDEN_TOLERANCE_PERCENT';

/// Differing pixels always accepted once a tolerance is set, on top of the
/// share of content pixels.
///
/// A story whose whole content is a small icon has too few pixels for a
/// percentage to absorb the anti-aliasing of its own edges.
const int kGoldenToleranceFloorPixels = 24;

/// Reads the golden tolerance from [environment] as a fraction between 0 and 1.
///
/// Returns `0` (exact comparison) when [kGoldenTolerancePercentEnv] is unset or
/// empty. Throws a [FormatException] for a value that is not a number between
/// 0 and 100, so a typo cannot silently turn the comparison off or on.
double goldenToleranceFromEnvironment([Map<String, String>? environment]) {
  final raw = (environment ?? Platform.environment)[kGoldenTolerancePercentEnv];
  if (raw == null || raw.trim().isEmpty) return 0;
  final percent = double.tryParse(raw.trim());
  // Written as a positive range check so that NaN is rejected too.
  if (percent == null || !(percent >= 0 && percent <= 100)) {
    throw FormatException(
      '$kGoldenTolerancePercentEnv must be a number between 0 and 100',
      raw,
    );
  }
  return percent / 100;
}

/// A [LocalFileComparator] that can accept a bounded amount of differing
/// pixels and keeps the failure images of different goldens apart.
///
/// Two machines do not rasterise curves and glyph edges identically, so a
/// golden generated on one fails an exact comparison on the other by a few
/// anti-aliased pixels along the edges of whatever the story draws. The
/// machine that generated the goldens compares with a [tolerance] of `0`.
class FormaGoldenComparator extends LocalFileComparator {
  /// Creates a comparator for goldens relative to [testFile], with a
  /// [tolerance] between 0 and 1.
  new(super.testFile, {this.tolerance = 0})
    : assert(
        tolerance >= 0 && tolerance <= 1,
        'tolerance is a fraction between 0 and 1',
      );

  /// Share of the golden's content pixels that may differ, between 0 and 1.
  ///
  /// Content pixels are the ones that are not the golden's most common colour,
  /// which for a story is its background. Measuring against them instead of
  /// the whole canvas keeps the check meaningful for a small component on a
  /// large surface: a story that renders blank differs in all of its content
  /// pixels and fails.
  ///
  /// With `0` the comparison is exact. With any other value, up to
  /// [kGoldenToleranceFloorPixels] plus this share of the content pixels may
  /// differ, so a change smaller than that passes unnoticed.
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final goldenBytes = Uint8List.fromList(await getGoldenBytes(golden));
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      goldenBytes,
    );
    if (result.passed ||
        (tolerance > 0 && await _withinTolerance(result, goldenBytes))) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }

  Future<bool> _withinTolerance(
    ComparisonResult result,
    Uint8List goldenBytes,
  ) async {
    final (:total, :content) = await _countPixels(goldenBytes);
    final differing = (result.diffPercent * total).round();
    return differing <= kGoldenToleranceFloorPixels + tolerance * content;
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
      // A parent or empty segment must not walk out of `failures/`.
      for (final segment in segments.take(segments.length - 1))
        if (segment.isNotEmpty && segment != '.' && segment != '..') segment,
      '${name}_$failure.png',
    ].map(Uri.encodeComponent).join('/');
    return File.fromUri(basedir.resolve(relative));
  }
}

/// Decodes [png] and counts its pixels, and how many of them are not its most
/// common colour.
Future<({int total, int content})> _countPixels(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final image = (await codec.getNextFrame()).image;
  final total = image.width * image.height;
  final data = await image.toByteData();
  image.dispose();
  codec.dispose();
  if (data == null) return (total: total, content: total);

  final counts = <int, int>{};
  var mostCommon = 0;
  for (var offset = 0; offset < total * 4; offset += 4) {
    final colour = data.getUint32(offset);
    final count = (counts[colour] ?? 0) + 1;
    counts[colour] = count;
    if (count > mostCommon) mostCommon = count;
  }
  return (total: total, content: total - mostCommon);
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
