import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

void main() {
  group('parseFontWeightValue', () {
    test('accepts an integer in 1..1000', () {
      expect(parseFontWeightValue(600, file: 'f').weight, 600);
      expect(parseFontWeightValue(1, file: 'f').weight, 1);
      expect(parseFontWeightValue(1000, file: 'f').weight, 1000);
    });

    test('rejects a value outside 1..1000', () {
      expect(
        () => parseFontWeightValue(0, file: 'f'),
        throwsA(isA<TokenError>()),
      );
      expect(
        () => parseFontWeightValue(1500, file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });

    test('rejects a non-integer weight', () {
      expect(
        () => parseFontWeightValue(450.5, file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });

    test('rejects a non-number value', () {
      expect(
        () => parseFontWeightValue('bold', file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });

    test('rejects a non-finite value (Infinity) with a TokenError', () {
      // A JSON `1e400` decodes to double.infinity; without the finite guard it
      // reaches toInt() and throws an UnsupportedError, not a TokenError.
      expect(
        () => parseFontWeightValue(double.infinity, file: 'f'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('finite'),
          ),
        ),
      );
      expect(
        () => parseFontWeightValue(double.nan, file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });
  });

  group('parseColorValue', () {
    test('round-trips a matching components/hex pair to 8-bit', () {
      final v = parseColorValue(<String, Object?>{
        'colorSpace': 'srgb',
        'components': <double>[13 / 255, 82 / 255, 56 / 255],
        'hex': '#0D5238',
      }, file: 'f');
      expect(v.red, 13);
      expect(v.green, 82);
      expect(v.blue, 56);
      expect(v.alpha, 0xFF);
      expect(v.hex, '#0D5238');
      expect(v.argb, 0xFF0D5238);
    });

    test('throws when components and hex disagree', () {
      expect(
        () => parseColorValue(
          <String, Object?>{
            'colorSpace': 'srgb',
            'components': <double>[0, 0, 0],
            'hex': '#FFFFFF',
          },
          file: 'f',
          path: 'x',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('disagree'),
          ),
        ),
      );
    });

    test('throws on a non-srgb colour space', () {
      expect(
        () => parseColorValue(<String, Object?>{
          'colorSpace': 'display-p3',
          'components': <double>[0, 0, 0],
          'hex': '#000000',
        }, file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });
  });

  group('colorValueFromHex', () {
    test('parses #RRGGBB and round-trips', () {
      final v = colorValueFromHex('#1A6B4A');
      expect(v.argb, 0xFF1A6B4A);
      expect(v.hex, '#1A6B4A');
    });

    test('parses an 8-digit hex with alpha', () {
      final v = colorValueFromHex('#1A6B4A80');
      expect(v.alpha, 0x80);
      expect(v.hex, '#1A6B4A80');
    });

    test('throws on a malformed hex', () {
      expect(() => colorValueFromHex('#12'), throwsA(isA<TokenError>()));
      expect(() => colorValueFromHex('#GGGGGG'), throwsA(isA<TokenError>()));
    });
  });

  group('dimension & duration', () {
    test('parses a px dimension', () {
      final v = parseDimensionValue(<String, Object?>{
        'value': 16,
        'unit': 'px',
      }, file: 'f');
      expect(v.value, 16);
      expect(v.unit, 'px');
    });

    test('rejects rem (Forma authors px)', () {
      expect(
        () => parseDimensionValue(<String, Object?>{
          'value': 1,
          'unit': 'rem',
        }, file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });

    test('parses an ms duration', () {
      final v = parseDurationValue(<String, Object?>{
        'value': 220,
        'unit': 'ms',
      }, file: 'f');
      expect(v.milliseconds, 220);
    });

    test('converts a seconds duration to milliseconds', () {
      final v = parseDurationValue(<String, Object?>{
        'value': 1,
        'unit': 's',
      }, file: 'f');
      expect(v.milliseconds, 1000);
    });
  });

  group('lerpColorValue reproduces Flutter Color.lerp byte-for-byte', () {
    test('dark hover terracotta 400->300 at 0.5 rounds to #E3967C', () {
      final r = lerpColorValue(
        colorValueFromHex('#DC8468'),
        colorValueFromHex('#EBA88F'),
        0.5,
      );
      // Flutter lerps the normalised 0..1 doubles: red lands on
      // 227.4999... -> 227 (#E3), not the 228 (#E4) a naive 8-bit midpoint
      // would round to. This is the item-1 pair that disagreed.
      expect(r.hex, '#E3967C');
      expect(r.argb, 0xFFE3967C);
    });

    test('Gestalar light hover terracotta 600->700 at 0.5 is #9E4A33', () {
      final r = lerpColorValue(
        colorValueFromHex('#AE5239'),
        colorValueFromHex('#8E412D'),
        0.5,
      );
      expect(r.hex, '#9E4A33');
    });

    test('t other than 0.5 interpolates toward the second operand', () {
      // 0.25 * 255 = 63.75 -> 64 (0x40) on every channel.
      final r = lerpColorValue(
        colorValueFromHex('#000000'),
        colorValueFromHex('#FFFFFF'),
        0.25,
      );
      expect(r.hex, '#404040');
    });

    test('t=0 and t=1 return the endpoints exactly', () {
      final a = colorValueFromHex('#123456');
      final b = colorValueFromHex('#ABCDEF');

      expect(lerpColorValue(a, b, 0).hex, '#123456');
      expect(lerpColorValue(a, b, 1).hex, '#ABCDEF');
    });
  });

  group('parseDurationValue', () {
    test('rejects a bad unit', () {
      expect(
        () => parseDurationValue(
          <String, Object?>{'value': 100, 'unit': 'frames'},
          file: 'f',
          path: 'x',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('must be "ms" or "s"'),
          ),
        ),
      );
    });

    test('rejects a negative value', () {
      expect(
        () => parseDurationValue(
          <String, Object?>{'value': -1, 'unit': 'ms'},
          file: 'f',
          path: 'x',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('must not be negative'),
          ),
        ),
      );
    });
  });

  group('parseShadowValue', () {
    Map<String, Object?> layer({
      Object? color = _validColor,
      Object? offsetX = _px0,
      Object? offsetY = _px2,
      Object? blur = _px4,
      Object? spread = _px0,
    }) => <String, Object?>{
      'color': color,
      'offsetX': offsetX,
      'offsetY': offsetY,
      'blur': blur,
      'spread': spread,
    };

    Matcher throwsMsg(String needle) => throwsA(
      isA<TokenError>().having((e) => e.message, 'message', contains(needle)),
    );

    test('parses a single-object shadow into one layer', () {
      final v = parseShadowValue(layer(), file: 'f');
      expect(v.layers, hasLength(1));
      expect(v.layers.single.offsetY, 2);
      expect(v.layers.single.blur, 4);
      expect(v.layers.single.color.argb, 0x33000000);
    });

    test('parses an array of shadows into layers in order', () {
      final v = parseShadowValue(<Object?>[
        layer(),
        layer(offsetY: _px8, blur: _px16),
      ], file: 'f');
      expect(v.layers, hasLength(2));
      expect(v.layers[0].offsetY, 2);
      expect(v.layers[1].offsetY, 8);
    });

    test('rejects an empty array', () {
      expect(
        () => parseShadowValue(<Object?>[], file: 'f', path: 'x'),
        throwsMsg('at least one layer'),
      );
    });

    test('rejects a missing field', () {
      final l = layer()..remove('blur');
      expect(
        () => parseShadowValue(l, file: 'f', path: 'x'),
        throwsMsg('missing "blur"'),
      );
    });

    test('rejects an unknown field', () {
      final l = layer()..['glow'] = _px4;
      expect(
        () => parseShadowValue(l, file: 'f', path: 'x'),
        throwsMsg('unknown property "glow"'),
      );
    });

    test('rejects a non-colour colour', () {
      expect(
        () => parseShadowValue(
          layer(color: 'red'),
          file: 'f',
          path: 'x',
        ),
        throwsMsg(r'colour $value must be an object'),
      );
    });

    test('rejects a non-px dimension', () {
      expect(
        () => parseShadowValue(
          layer(blur: <String, Object?>{'value': 4, 'unit': 'rem'}),
          file: 'f',
          path: 'x',
        ),
        throwsMsg('authored in px'),
      );
    });

    test('rejects a negative blur', () {
      expect(
        () => parseShadowValue(
          layer(blur: <String, Object?>{'value': -1, 'unit': 'px'}),
          file: 'f',
          path: 'x',
        ),
        throwsMsg('"blur" must not be negative'),
      );
    });

    test(r'rejects a $-prefixed key inside a layer', () {
      final l = layer()..[r'$type'] = 'shadow';
      expect(
        () => parseShadowValue(l, file: 'f', path: 'x'),
        throwsMsg(r'unknown property "$type"'),
      );
    });

    test('rejects a non-finite offset (JSON 1e999 decodes to Infinity)', () {
      expect(
        () => parseShadowValue(
          layer(
            offsetX: <String, Object?>{'value': double.infinity, 'unit': 'px'},
          ),
          file: 'f',
          path: 'x',
        ),
        throwsMsg('must be a finite number'),
      );
    });

    test('allows a negative spread (an inset-like shadow)', () {
      final v = parseShadowValue(
        layer(spread: <String, Object?>{'value': -2, 'unit': 'px'}),
        file: 'f',
      );
      expect(v.layers.single.spread, -2);
    });
  });

  group('parseCubicBezierValue', () {
    Matcher throwsMsg(String needle) => throwsA(
      isA<TokenError>().having((e) => e.message, 'message', contains(needle)),
    );

    test('parses four control points', () {
      final v = parseCubicBezierValue(<Object?>[0.42, 0, 0.58, 1], file: 'f');
      expect(v.x1, 0.42);
      expect(v.y1, 0);
      expect(v.x2, 0.58);
      expect(v.y2, 1);
    });

    test('rejects the wrong number of values', () {
      expect(
        () => parseCubicBezierValue(<Object?>[0, 0, 1], file: 'f', path: 'x'),
        throwsMsg('exactly four numbers'),
      );
    });

    test('rejects a control-point x outside 0..1', () {
      expect(
        () => parseCubicBezierValue(
          <Object?>[1.2, 0, 0.5, 1],
          file: 'f',
          path: 'x',
        ),
        throwsMsg('x coordinate #0 must be within 0..1'),
      );
      expect(
        () => parseCubicBezierValue(
          <Object?>[0.2, 0, -0.1, 1],
          file: 'f',
          path: 'x',
        ),
        throwsMsg('x coordinate #2 must be within 0..1'),
      );
    });

    test(
      'rejects a non-finite element (even a y that is not range-checked)',
      () {
        expect(
          () => parseCubicBezierValue(
            <Object?>[0.2, double.infinity, 0.5, 1],
            file: 'f',
            path: 'x',
          ),
          throwsMsg('finite number'),
        );
      },
    );
  });

  group('non-finite numbers (JSON 1e999 → Infinity)', () {
    Matcher throwsMsg(String needle) => throwsA(
      isA<TokenError>().having((e) => e.message, 'message', contains(needle)),
    );

    test('a dimension value must be finite', () {
      expect(
        () => parseDimensionValue(
          <String, Object?>{'value': double.infinity, 'unit': 'px'},
          file: 'f',
          path: 'x',
        ),
        throwsMsg('dimension "value" must be a finite number'),
      );
    });

    test('a duration value must be finite', () {
      expect(
        () => parseDurationValue(
          <String, Object?>{'value': double.infinity, 'unit': 'ms'},
          file: 'f',
          path: 'x',
        ),
        throwsMsg('duration "value" must be a finite number'),
      );
    });
  });
}

const _validColor = <String, Object?>{
  'colorSpace': 'srgb',
  'components': <double>[0, 0, 0],
  'alpha': 0.2,
  'hex': '#00000033',
};
const _px0 = <String, Object?>{'value': 0, 'unit': 'px'};
const _px2 = <String, Object?>{'value': 2, 'unit': 'px'};
const _px4 = <String, Object?>{'value': 4, 'unit': 'px'};
const _px8 = <String, Object?>{'value': 8, 'unit': 'px'};
const _px16 = <String, Object?>{'value': 16, 'unit': 'px'};
