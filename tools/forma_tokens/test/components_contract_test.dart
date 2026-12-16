import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The real components contract, decoded fresh for each test so a mutation
/// never leaks into another test.
Map<String, Object?> _base() {
  final file = File(
    p.join(
      Directory.current.path,
      '..',
      '..',
      'tokens',
      'contract',
      'forma_components_contract.json',
    ),
  );
  return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
}

List<Object?> _components(Map<String, Object?> json) =>
    json['components']! as List<Object?>;

Map<String, Object?> _badge(Map<String, Object?> json) =>
    _components(json).first! as Map<String, Object?>;

List<Object?> _badgeSlots(Map<String, Object?> json) =>
    _badge(json)['slots']! as List<Object?>;

void main() {
  ComponentsContract parse(Map<String, Object?> json) =>
      ComponentsContract.fromJson(json, file: 'components-contract');

  Matcher throwsTokenError(Matcher messageMatcher) => throwsA(
    isA<TokenError>().having((e) => e.message, 'message', messageMatcher),
  );

  group('ComponentsContract.fromJson', () {
    test('parses the aggregate, components and typed slots', () {
      final c = parse(_base());
      expect(c.aggregateClass, 'FormaComponents');
      expect(c.defaultsClass, 'FormaComponentDefaults');
      expect(c.fieldNames, [
        'badge',
        'avatar',
        'modeToggle',
        'alertBanner',
        'button',
        'checkbox',
        'pushNotification',
      ]);
      final badge = c.components.first;
      expect(badge.className, 'FormaBadgeTokens');
      expect(badge.slotNames, ['labelSize', 'labelWeight']);
      expect(badge.slots.first.type, TokenType.dimension);
      expect(badge.slots[1].type, TokenType.fontWeight);
      // avatar is a single-slot component — supported by the emitter.
      final avatar = c.components[1];
      expect(avatar.slotNames, ['initialsWeight']);
      expect(c.hasDimension, isTrue);
      expect(c.hasFontWeight, isTrue);
    });

    test('rejects an empty components array', () {
      final json = _base()..['components'] = <Object?>[];
      expect(
        () => parse(json),
        throwsTokenError(contains('must be a non-empty array')),
      );
    });

    test('rejects a component with no slots', () {
      final json = _base();
      _badge(json)['slots'] = <Object?>[];
      expect(
        () => parse(json),
        throwsTokenError(contains('must be a non-empty array')),
      );
    });

    test('rejects a duplicate component field', () {
      final json = _base();
      (_components(json)[1]! as Map<String, Object?>)['field'] = 'badge';
      expect(
        () => parse(json),
        throwsTokenError(contains('duplicate component field')),
      );
    });

    test('rejects a duplicate component class', () {
      final json = _base();
      (_components(json)[1]! as Map<String, Object?>)['class'] =
          'FormaBadgeTokens';
      expect(
        () => parse(json),
        throwsTokenError(contains('duplicate component class')),
      );
    });

    test('rejects a duplicate slot within a component', () {
      final json = _base();
      (_badgeSlots(json)[1]! as Map<String, Object?>)['name'] = 'labelSize';
      expect(() => parse(json), throwsTokenError(contains('duplicate slot')));
    });

    test('rejects a slot name that collides with a generated member', () {
      final json = _base();
      (_badgeSlots(json).first! as Map<String, Object?>)['name'] = 'copyWith';
      expect(() => parse(json), throwsTokenError(contains('collides')));
    });

    test('rejects a slot named like the type the emitter writes', () {
      final json = _base();
      (_badgeSlots(json).first! as Map<String, Object?>)['name'] = 'FontWeight';
      expect(
        () => parse(json),
        throwsTokenError(allOf(contains('collides'), contains('FontWeight'))),
      );
    });

    test('rejects a component field that collides with a generated member', () {
      final json = _base();
      _badge(json)['field'] = 'lerp';
      expect(() => parse(json), throwsTokenError(contains('collides')));
    });

    test('rejects an unsupported slot type', () {
      final json = _base();
      // shadow has a value parser but is not in componentSlotKinds, so it is
      // rejected (color and duration, which are, are exercised below).
      (_badgeSlots(json).first! as Map<String, Object?>)['type'] = 'shadow';
      expect(() => parse(json), throwsTokenError(contains('unsupported type')));
    });

    test('accepts color and duration slot types', () {
      final json = _base();
      (_badgeSlots(json).first! as Map<String, Object?>)['type'] = 'color';
      (_badgeSlots(json)[1]! as Map<String, Object?>)['type'] = 'duration';
      final c = parse(json);
      expect(c.components.first.slots.first.type, TokenType.color);
      expect(c.components.first.slots[1].type, TokenType.duration);
    });

    test('rejects a slot named like a lerp/== local or parameter', () {
      // `other` is the == parameter; the emitter keeps the lint-clean
      // `other.x == x` form (no unnecessary `this.`), so a slot named `other`
      // must be rejected rather than silently mis-comparing.
      for (final reserved in <String>['identical', 'a', 'b', 't', 'other']) {
        final json = _base();
        (_badgeSlots(json).first! as Map<String, Object?>)['name'] = reserved;
        expect(
          () => parse(json),
          throwsTokenError(contains('collides')),
          reason: 'slot named "$reserved" must be rejected',
        );
      }
    });

    test('rejects a component class named like the aggregate class', () {
      final json = _base();
      (_components(json)[1]! as Map<String, Object?>)['class'] =
          'FormaComponents';
      expect(() => parse(json), throwsTokenError(contains('collides')));
    });

    test('rejects a component class named like the defaults class', () {
      final json = _base();
      (_components(json)[1]! as Map<String, Object?>)['class'] =
          'FormaComponentDefaults';
      expect(() => parse(json), throwsTokenError(contains('collides')));
    });

    test('rejects a slot name that is not a valid Dart identifier', () {
      final json = _base();
      (_badgeSlots(json).first! as Map<String, Object?>)['name'] = '2size';
      expect(
        () => parse(json),
        throwsTokenError(contains('valid Dart member name')),
      );
    });

    test('rejects a non-string contract field', () {
      final json = _base();
      _badge(json)['class'] = 5;
      expect(() => parse(json), throwsTokenError(contains('must be a string')));
    });
  });
}
