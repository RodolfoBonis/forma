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
}
