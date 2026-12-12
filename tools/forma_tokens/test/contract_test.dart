import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

ColorValue _c(int r, int g, int b) => ColorValue(
  red: r,
  green: g,
  blue: b,
  alpha: 0xFF,
  components: <double>[r / 255, g / 255, b / 255],
  alphaComponent: 1,
);

Contract _contract() => Contract.fromJson(<String, Object?>{
  'slots': <String, Object?>{
    'appBackground': <String, Object?>{'required': true},
    'textPrimary': <String, Object?>{'required': true},
    'onPrimary': <String, Object?>{'required': false, 'fallbackHex': '#FFFFFF'},
    'primaryColor': <String, Object?>{'required': true},
  },
  'contrast': <Object?>[
    <String, Object?>{
      'id': 'textPrimary-on-appBackground',
      'foreground': 'textPrimary',
      'background': 'appBackground',
      'minRatio': 4.5,
    },
    <String, Object?>{
      'id': 'onPrimary-on-primaryColor',
      'foreground': 'onPrimary',
      'background': 'primaryColor',
      'minRatio': 4.5,
    },
  ],
}, file: 'contract');

void main() {
  group('validateSlots', () {
    test('passes when every required slot is filled', () {
      _contract().validateSlots(
        <String>{'appBackground', 'textPrimary', 'primaryColor'},
        brand: 'b',
        mode: 'm',
        file: 'f',
      );
    });

    test('throws on a missing required slot', () {
      expect(
        () => _contract().validateSlots(
          <String>{'appBackground', 'primaryColor'},
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('required slot'), contains('textPrimary')),
          ),
        ),
      );
    });

    test('throws on an unknown slot', () {
      expect(
        () => _contract().validateSlots(
          <String>{'appBackground', 'textPrimary', 'primaryColor', 'bogus'},
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('unknown slot'), contains('bogus')),
          ),
        ),
      );
    });
  });

  group('checkContrast', () {
    test('passes when ratios meet the threshold', () {
      final results = _contract().checkContrast(
        <String, ColorValue>{
          'appBackground': _c(255, 255, 255),
          'textPrimary': _c(0, 0, 0),
          'primaryColor': _c(0, 0, 0),
        },
        waivers: const <ContrastWaiver>[],
        brand: 'b',
        mode: 'm',
        file: 'f',
      );
      expect(results.every((r) => r.passes), isTrue);
    });

    test('throws on an unwaived failing pair with the measured ratio', () {
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': _c(255, 255, 255),
            'textPrimary': _c(250, 250, 250),
            'primaryColor': _c(0, 0, 0),
          },
          waivers: const <ContrastWaiver>[],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('textPrimary-on-appBackground'),
          ),
        ),
      );
    });

    test('a waiver suppresses a failing pair and is reported as waived', () {
      final results = _contract().checkContrast(
        <String, ColorValue>{
          'appBackground': _c(255, 255, 255),
          'textPrimary': _c(250, 250, 250),
          'primaryColor': _c(0, 0, 0),
        },
        waivers: const <ContrastWaiver>[
          ContrastWaiver(
            pair: 'textPrimary-on-appBackground',
            reason: 'legacy brand colour',
          ),
        ],
        brand: 'b',
        mode: 'm',
        file: 'f',
      );
      final waived = results.firstWhere(
        (r) => r.pair.id == 'textPrimary-on-appBackground',
      );
      expect(waived.waived, isTrue);
    });

    test('an optional slot with a hex fallback is evaluated (onPrimary)', () {
      // onPrimary is not provided → falls back to white; white on white = 1:1,
      // so the pair fails and (unwaived) throws.
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': _c(255, 255, 255),
            'textPrimary': _c(0, 0, 0),
            'primaryColor': _c(255, 255, 255),
          },
          waivers: const <ContrastWaiver>[],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('onPrimary-on-primaryColor'),
          ),
        ),
      );
    });

    test('throws on a waiver for an unknown pair', () {
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': _c(255, 255, 255),
            'textPrimary': _c(0, 0, 0),
            'primaryColor': _c(0, 0, 0),
          },
          waivers: const <ContrastWaiver>[
            ContrastWaiver(pair: 'nope', reason: 'x'),
          ],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(isA<TokenError>()),
      );
    });
  });
}
