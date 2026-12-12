import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

void main() {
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
}
