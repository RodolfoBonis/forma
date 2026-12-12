import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_testing/forma_testing.dart';

/// Encodes a 100×100 white PNG.
///
/// With [content] it carries a 10×10 black square: 100 content pixels on a
/// background of 9 900. [changed] paints that many extra black pixels along
/// the top row, each one a pixel that differs from the golden.
Future<Uint8List> _png({bool content = true, int changed = 0}) async {
  final recorder = ui.PictureRecorder();
  final black = ui.Paint()
    ..color = const ui.Color(0xFF000000)
    ..isAntiAlias = false;
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, 100, 100),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
  if (content) canvas.drawRect(const ui.Rect.fromLTWH(40, 40, 10, 10), black);
  for (var i = 0; i < changed; i++) {
    canvas.drawRect(ui.Rect.fromLTWH(i.toDouble(), 0, 1, 1), black);
  }
  final image = await recorder.endRecording().toImage(100, 100);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// A comparator that is not backed by files.
class _InMemoryComparator extends GoldenFileComparator {
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async => true;

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {}
}

void main() {
  group('goldenToleranceFromEnvironment', () {
    double read(String? raw) => goldenToleranceFromEnvironment(<String, String>{
      kGoldenTolerancePercentEnv: ?raw,
    });

    test('is exact when the variable is unset or blank', () {
      expect(read(null), 0);
      expect(read('  '), 0);
    });

    test('reads a percentage as a fraction', () {
      expect(read('15'), 0.15);
    });

    test('rejects a value that is not a percentage', () {
      for (final raw in <String>['abc', '-1', '101', 'NaN']) {
        expect(() => read(raw), throwsFormatException, reason: raw);
      }
    });
  });

  group('FormaGoldenComparator', () {
    late Directory dir;
    late Uri testFile;
    final golden = Uri.parse('goldens/theme-a/buttons/button__playground.png');

    setUp(() {
      dir = Directory.systemTemp.createTempSync('forma_golden_comparator');
      testFile = dir.uri.resolve('golden_test.dart');
      addTearDown(() => dir.deleteSync(recursive: true));
    });

    /// Writes the golden, compares an image built with [content] / [changed]
    /// against it, and returns the error thrown, or `null` when it passes.
    Future<Object?> compare(
      WidgetTester tester, {
      double tolerance = 0,
      bool content = true,
      int changed = 0,
    }) => tester.runAsync<Object?>(() async {
      File.fromUri(dir.uri.resolve(golden.path))
        ..createSync(recursive: true)
        ..writeAsBytesSync(await _png());
      final image = await _png(content: content, changed: changed);
      return await FormaGoldenComparator(testFile, tolerance: tolerance)
          .compare(image, golden)
          .then<Object?>((_) => null, onError: (Object error) => error);
    });

    testWidgets('accepts an identical image', (tester) async {
      expect(await compare(tester), isNull);
    });

    testWidgets('exact by default: one changed pixel fails', (tester) async {
      expect(await compare(tester, changed: 1), isA<FlutterError>());
    });

    // 100 content pixels at 15 %: the floor of 24 plus 15 may differ.
    testWidgets('accepts a difference within the tolerance', (tester) async {
      expect(await compare(tester, tolerance: 0.15, changed: 39), isNull);
    });

    testWidgets('rejects a difference above the tolerance', (tester) async {
      expect(
        await compare(tester, tolerance: 0.15, changed: 40),
        isA<FlutterError>(),
      );
    });

    // 100 differing pixels are 1 % of the canvas: a tolerance measured
    // against the canvas would let a blank story through.
    testWidgets('a tolerance still rejects a story that renders blank', (
      tester,
    ) async {
      expect(
        await compare(tester, tolerance: 0.15, content: false),
        isA<FlutterError>(),
      );
    });

    testWidgets('writes failure images under the golden directory', (
      tester,
    ) async {
      await compare(tester, changed: 1);
      final failures = Directory.fromUri(
        dir.uri.resolve('failures/goldens/theme-a/buttons/'),
      );
      expect(
        failures.listSync().map((f) => f.uri.pathSegments.last),
        containsAll(<String>[
          'button__playground_masterImage.png',
          'button__playground_testImage.png',
        ]),
      );
    });

    test('a parent segment cannot walk out of failures/', () {
      final file = FormaGoldenComparator(
        testFile,
      ).getFailureFile('testImage', Uri.parse('../../outside/x.png'), dir.uri);
      expect(
        file.uri.path,
        dir.uri.resolve('failures/outside/x_testImage.png').path,
      );
    });
  });

  group('useFormaGoldenComparator', () {
    late GoldenFileComparator original;

    setUpAll(() => original = goldenFileComparator);

    test('installs an exact comparator over the same directory', () {
      useFormaGoldenComparator(tolerance: 0);
      final installed = goldenFileComparator;
      expect(installed, isA<FormaGoldenComparator>());
      installed as FormaGoldenComparator;
      expect(installed.tolerance, 0);
      expect(installed.basedir, (original as LocalFileComparator).basedir);
    });

    test('restores the previous comparator afterwards', () {
      expect(goldenFileComparator, same(original));
    });

    test('passes an explicit tolerance through', () {
      useFormaGoldenComparator(tolerance: 0.15);
      expect((goldenFileComparator as FormaGoldenComparator).tolerance, 0.15);
    });

    test('refuses a comparator that is not file based', () {
      goldenFileComparator = _InMemoryComparator();
      addTearDown(() => goldenFileComparator = original);
      expect(useFormaGoldenComparator, throwsStateError);
    });
  });
}
