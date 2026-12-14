import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The real effects contract, decoded fresh for each test so a mutation never
/// leaks into another test.
Map<String, Object?> _base() {
  final file = File(
    p.join(
      Directory.current.path,
      '..',
      '..',
      'tokens',
      'contract',
      'forma_effects_contract.json',
    ),
  );
  return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
}

Map<String, Object?> _elevation(Map<String, Object?> json) =>
    json['elevation']! as Map<String, Object?>;
List<Object?> _levels(Map<String, Object?> json) =>
    _elevation(json)['levels']! as List<Object?>;
Map<String, Object?> _motion(Map<String, Object?> json) =>
    json['motion']! as Map<String, Object?>;
List<Object?> _durations(Map<String, Object?> json) =>
    _motion(json)['durations']! as List<Object?>;

void main() {
  EffectsContract parse(Map<String, Object?> json) =>
      EffectsContract.fromJson(json, file: 'effects-contract');

  Matcher throwsTokenError(Matcher messageMatcher) => throwsA(
    isA<TokenError>().having((e) => e.message, 'message', messageMatcher),
  );

  group('EffectsContract.fromJson', () {
    test('parses the elevation levels and motion durations/easing', () {
      final c = parse(_base());
      expect(c.elevationClass, 'FormaElevation');
      expect(c.levelNames, ['level1', 'level2', 'level3']);
      expect(c.motionClass, 'FormaMotion');
      expect(c.durationNames, ['instant', 'fast', 'base', 'slow']);
      expect(c.easingNames, ['standard', 'decelerate', 'inOut']);
      expect(c.defaultsClass, 'FormaEffectsDefaults');
    });

    test('rejects an empty slot array', () {
      final json = _base();
      _elevation(json)['levels'] = <Object?>[];
      expect(
        () => parse(json),
        throwsTokenError(contains('must be a non-empty array')),
      );
    });

    test('rejects a slot name that collides with a generated member', () {
      final json = _base();
      (_durations(json).first! as Map<String, Object?>)['name'] = 'copyWith';
      expect(() => parse(json), throwsTokenError(contains('collides')));
    });

    test('rejects a duplicate motion slot across durations and easing', () {
      final json = _base();
      // Name an easing curve the same as a duration: both land on FormaMotion.
      (_motion(json)['easing']! as List<Object?>).first = <String, Object?>{
        'name': 'fast',
        'description': 'dupe',
      };
      expect(() => parse(json), throwsTokenError(contains('duplicate')));
    });

    test('rejects a non-string contract field', () {
      final json = _base();
      _elevation(json)['class'] = 5;
      expect(() => parse(json), throwsTokenError(contains('must be a string')));
    });

    test('rejects a slot name that is not a valid Dart identifier', () {
      final json = _base();
      (_levels(json).first! as Map<String, Object?>)['name'] = '2xl';
      expect(
        () => parse(json),
        throwsTokenError(contains('valid Dart member name')),
      );
    });

    test('rejects a slot named like a holder static (elevation/motion)', () {
      final json = _base();
      (_durations(json).first! as Map<String, Object?>)['name'] = 'elevation';
      expect(
        () => parse(json),
        throwsTokenError(
          allOf(contains('collides with a static'), contains('elevation')),
        ),
      );
    });

    test('rejects a name shared by a level and a duration (across groups)', () {
      final json = _base();
      // A level and a duration with the same name both become sibling statics
      // on the holder, so the pair must be rejected even across the two groups.
      (_levels(json).first! as Map<String, Object?>)['name'] = 'base';
      expect(() => parse(json), throwsTokenError(contains('duplicate')));
    });

    test('rejects a group with a single slot (Object.hash needs two)', () {
      final json = _base();
      _elevation(json)['levels'] = <Object?>[
        <String, Object?>{'name': 'level1', 'description': 'only one'},
      ];
      expect(
        () => parse(json),
        throwsTokenError(
          allOf(contains('at least two slots'), contains('FormaElevation')),
        ),
      );
    });
  });
}
