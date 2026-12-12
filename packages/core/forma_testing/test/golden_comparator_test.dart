import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_testing/forma_testing.dart';

/// Encodes a 100×100 white PNG with [changed] pixels painted black.
Future<Uint8List> _png({int changed = 0}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, 100, 100),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
  for (var i = 0; i < changed; i++) {
    canvas.drawRect(
      ui.Rect.fromLTWH(i.toDouble(), 0, 1, 1),
      ui.Paint()
        ..color = const ui.Color(0xFF000000)
        ..isAntiAlias = false,
    );
  }
  final image = await recorder.endRecording().toImage(100, 100);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Runs [FormaGoldenComparator.compare] and returns the error it throws, or
/// `null` when the comparison passes.
Future<Object?> _compare(
  FormaGoldenComparator comparator,
  Uri golden, {
  required int changed,
}) async {
  final image = await _png(changed: changed);
  return await comparator
      .compare(image, golden)
      .then<Object?>((_) => null, onError: (Object error) => error);
}

void main() {
  group('goldenToleranceFromEnvironment', () {
    test('is exact when the variable is unset or blank', () {
      expect(goldenToleranceFromEnvironment(const <String, String>{}), 0);
      expect(
        goldenToleranceFromEnvironment(const <String, String>{
          kGoldenTolerancePercentEnv: '  ',
        }),
        0,
      );
    });

    test('reads a percentage as a fraction', () {
      expect(
        goldenToleranceFromEnvironment(const <String, String>{
          kGoldenTolerancePercentEnv: '0.5',
        }),
        0.005,
      );
    });

    test('rejects a value that is not a percentage', () {
      for (final raw in <String>['abc', '-1', '101']) {
        expect(
          () => goldenToleranceFromEnvironment(<String, String>{
            kGoldenTolerancePercentEnv: raw,
          }),
          throwsFormatException,
          reason: raw,
        );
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

    Future<void> writeGolden(WidgetTester tester) async {
      final bytes = (await tester.runAsync(_png))!;
      File.fromUri(dir.uri.resolve(golden.path))
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes);
    }

    testWidgets('accepts an identical image', (tester) async {
      await writeGolden(tester);
      final comparator = FormaGoldenComparator(testFile);
      final error = await tester.runAsync(
        () => _compare(comparator, golden, changed: 0),
      );
      expect(error, isNull);
    });

    testWidgets('exact by default: one changed pixel fails', (tester) async {
      await writeGolden(tester);
      final comparator = FormaGoldenComparator(testFile);
      final error = await tester.runAsync(
        () => _compare(comparator, golden, changed: 1),
      );
      expect(error, isA<FlutterError>());
    });

    testWidgets('accepts a difference within the tolerance', (tester) async {
      await writeGolden(tester);
      // 5 of 10 000 pixels differ: 0.05 %.
      final comparator = FormaGoldenComparator(testFile, tolerance: 0.0005);
      final error = await tester.runAsync(
        () => _compare(comparator, golden, changed: 5),
      );
      expect(error, isNull);
    });

    testWidgets('rejects a difference above the tolerance', (tester) async {
      await writeGolden(tester);
      final comparator = FormaGoldenComparator(testFile, tolerance: 0.0005);
      final error = await tester.runAsync(
        () => _compare(comparator, golden, changed: 6),
      );
      expect(error, isA<FlutterError>());
    });

    testWidgets('writes failure images under the golden directory', (
      tester,
    ) async {
      await writeGolden(tester);
      final comparator = FormaGoldenComparator(testFile);
      await tester.runAsync(() => _compare(comparator, golden, changed: 1));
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
  });
}
