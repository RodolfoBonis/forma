import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The real shape contract, decoded fresh for each test so a mutation never
/// leaks into another test.
Map<String, Object?> _base() {
  final file = File(
    p.join(
      Directory.current.path,
      '..',
      '..',
      'tokens',
      'contract',
      'forma_shape_contract.json',
    ),
  );
  return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
}

Map<String, Object?> _shape(Map<String, Object?> json) =>
    json['shape']! as Map<String, Object?>;
List<Object?> _radii(Map<String, Object?> json) =>
    _shape(json)['radii']! as List<Object?>;
Map<String, Object?> _density(Map<String, Object?> json) =>
    json['density']! as Map<String, Object?>;
Map<String, Object?> _mode(Map<String, Object?> json) =>
    _density(json)['mode']! as Map<String, Object?>;
List<Object?> _modeValues(Map<String, Object?> json) =>
    _mode(json)['values']! as List<Object?>;

void main() {
  ShapeContract parse(Map<String, Object?> json) =>
      ShapeContract.fromJson(json, file: 'shape-contract');

  Matcher throwsTokenError(Matcher messageMatcher) => throwsA(
    isA<TokenError>().having((e) => e.message, 'message', messageMatcher),
  );

  group('ShapeContract.fromJson', () {
    test('parses the shape radii, density slots, mode enum and values', () {
      final c = parse(_base());
      expect(c.shapeClass, 'FormaShape');
      expect(c.radiusNames, ['button', 'input', 'card', 'chip', 'dialog']);
      expect(c.densityClass, 'FormaDensity');
      expect(c.modeEnum, 'FormaDensityMode');
      expect(c.modeValues.map((v) => v.name), ['comfortable', 'compact']);
      expect(c.sizeNames, [
        'buttonHeight',
        'buttonHeightSm',
        'inputHeight',
        'minTouchTarget',
      ]);
      expect(c.fullWidthName, 'fullWidthButtons');
    });

    test('rejects an unsupported VisualDensity constant', () {
      final json = _base();
      (_modeValues(json).first! as Map<String, Object?>)['visualDensity'] =
          'luxurious';
      expect(
        () => parse(json),
        throwsTokenError(contains('not a supported constant')),
      );
    });

    test('rejects a duplicate density mode value', () {
      final json = _base();
      (_modeValues(json)[1]! as Map<String, Object?>)['name'] = 'comfortable';
      expect(
        () => parse(json),
        throwsTokenError(contains('duplicate density mode value')),
      );
    });

    test('rejects a slot name that collides with a generated member', () {
      final json = _base();
      (_radii(json).first! as Map<String, Object?>)['name'] = 'copyWith';
      expect(() => parse(json), throwsTokenError(contains('collides')));
    });

    test('rejects a non-string contract field', () {
      final json = _base();
      _shape(json)['class'] = 5;
      expect(() => parse(json), throwsTokenError(contains('must be a string')));
    });
  });
}
