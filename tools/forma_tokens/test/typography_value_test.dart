import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

Object? _px(num v) => <String, Object?>{'value': v, 'unit': 'px'};

Map<String, Object?> _value({
  Object? fontFamily = '{families.inter}',
  Object? fontSize,
  Object? fontWeight = 400,
  Object? letterSpacing,
  Object? lineHeight,
}) {
  return <String, Object?>{
    'fontFamily': fontFamily,
    'fontSize': fontSize ?? _px(16),
    'fontWeight': fontWeight,
    'letterSpacing': ?letterSpacing,
    'lineHeight': ?lineHeight,
  };
}

void main() {
  TypographyValue parse(Map<String, Object?> v) =>
      parseTypographyValue(v, file: 'typography.json', path: 'roles.bodyMd');

  group('parseTypographyValue', () {
    test('parses a full composite (number line height + px tracking)', () {
      final v = parse(
        _value(fontSize: _px(14), letterSpacing: _px(-0.4), lineHeight: 1.5),
      );
      expect(v.familyRef, 'families.inter');
      expect(v.fontSize, 14);
      expect(v.fontWeight, 400);
      expect(v.letterSpacing, -0.4);
      expect(v.lineHeightMultiple, 1.5);
    });

    test('omits optional tracking and line height', () {
      final v = parse(_value());
      expect(v.letterSpacing, isNull);
      expect(v.lineHeightMultiple, isNull);
    });

    test('rejects a dimension lineHeight (must be a number)', () {
      expect(
        () => parse(_value(lineHeight: _px(20))),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('lineHeight'), contains('number')),
          ),
        ),
      );
    });

    test('rejects a non-alias fontFamily', () {
      expect(
        () => parse(_value(fontFamily: 'Inter')),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('alias'),
          ),
        ),
      );
    });

    test('rejects a non-positive size', () {
      expect(
        () => parse(_value(fontSize: _px(0))),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('fontSize'), contains('positive')),
          ),
        ),
      );
    });

    test('rejects a weight outside 100..900', () {
      expect(
        () => parse(_value(fontWeight: 1000)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('fontWeight'), contains('100..900')),
          ),
        ),
      );
    });

    test('rejects a weight that is not a multiple of 100', () {
      expect(
        () => parse(_value(fontWeight: 450)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('multiple of 100'),
          ),
        ),
      );
    });

    test('rejects an unknown property', () {
      final bad = _value()..['fontStyle'] = 'italic';
      expect(
        () => parse(bad),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('unknown property'), contains('fontStyle')),
          ),
        ),
      );
    });

    test('rejects a rem dimension (Forma authors px)', () {
      expect(
        () => parse(
          _value(fontSize: <String, Object?>{'value': 1, 'unit': 'rem'}),
        ),
        throwsA(isA<TokenError>()),
      );
    });
  });
}
