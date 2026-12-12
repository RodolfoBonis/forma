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
  group('Contract.fromJson', () {
    test('rejects an unknown key in a slot definition', () {
      expect(
        () => Contract.fromJson(<String, Object?>{
          'slots': <String, Object?>{
            // "requied" is a typo: without this guard the slot would silently
            // become optional.
            'textPrimary': <String, Object?>{'requied': true},
          },
          'contrast': <Object?>[],
        }, file: 'contract'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('unknown key'), contains('requied')),
          ),
        ),
      );
    });

    test('rejects a fallbackSlot that does not exist', () {
      expect(
        () => Contract.fromJson(<String, Object?>{
          'slots': <String, Object?>{
            'a': <String, Object?>{'required': true},
            'b': <String, Object?>{'fallbackSlot': 'nope'},
          },
          'contrast': <Object?>[],
        }, file: 'contract'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('fallbackSlot'), contains('nope')),
          ),
        ),
      );
    });

    test('rejects a fallbackSlot cycle', () {
      expect(
        () => Contract.fromJson(<String, Object?>{
          'slots': <String, Object?>{
            'a': <String, Object?>{'fallbackSlot': 'b'},
            'b': <String, Object?>{'fallbackSlot': 'a'},
          },
          'contrast': <Object?>[],
        }, file: 'contract'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('cycle'),
          ),
        ),
      );
    });

    test('rejects a malformed fallbackHex', () {
      expect(
        () => Contract.fromJson(<String, Object?>{
          'slots': <String, Object?>{
            'a': <String, Object?>{'fallbackHex': '#ZZ'},
          },
          'contrast': <Object?>[],
        }, file: 'contract'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('fallbackHex'),
          ),
        ),
      );
    });
  });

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

    test('throws on an unwaived failing pair naming the measured ratio', () {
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
            allOf(
              contains('textPrimary-on-appBackground'),
              // The measured ratio (1.04:1) must be in the message.
              contains('1.04:1'),
            ),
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
            reason: 'legacy brand colour measured at 1.04:1',
            ratio: 1.04,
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

    test('throws on a stale waiver (the pair now passes)', () {
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': _c(255, 255, 255),
            'textPrimary': _c(0, 0, 0),
            'primaryColor': _c(0, 0, 0),
          },
          waivers: const <ContrastWaiver>[
            ContrastWaiver(
              pair: 'textPrimary-on-appBackground',
              reason: 'no longer needed',
              ratio: 1.04,
            ),
          ],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('stale'), contains('now passes')),
          ),
        ),
      );
    });

    test('throws when the waiver ratio drifts from the measured one', () {
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': _c(255, 255, 255),
            'textPrimary': _c(250, 250, 250),
            'primaryColor': _c(0, 0, 0),
          },
          waivers: const <ContrastWaiver>[
            ContrastWaiver(
              pair: 'textPrimary-on-appBackground',
              reason: 'recorded at the wrong ratio',
              ratio: 2.5,
            ),
          ],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('2.5'), contains('1.04')),
          ),
        ),
      );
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

    test('composites a translucent foreground over its background', () {
      // 75%-alpha black over white composites to #404040 (~10.4:1): still above
      // 4.5:1, but a fraction of the 21:1 a naive, alpha-ignoring check would
      // read from the pure-black channels. The composited ratio is the honest
      // one.
      const translucentBlack = ColorValue(
        red: 0,
        green: 0,
        blue: 0,
        alpha: 0xBF,
        components: <double>[0, 0, 0],
        alphaComponent: 0xBF / 255,
      );
      final results = _contract().checkContrast(
        <String, ColorValue>{
          'appBackground': _c(255, 255, 255),
          'textPrimary': translucentBlack,
          'primaryColor': _c(0, 0, 0),
        },
        waivers: const <ContrastWaiver>[],
        brand: 'b',
        mode: 'm',
        file: 'f',
      );
      final pair = results.firstWhere(
        (r) => r.pair.id == 'textPrimary-on-appBackground',
      );
      expect(pair.passes, isTrue);
      // Well below the 21:1 that opaque black would score.
      expect(pair.ratio, greaterThan(5));
      expect(pair.ratio, lessThan(15));
    });

    test('rejects a translucent background', () {
      const translucentWhite = ColorValue(
        red: 255,
        green: 255,
        blue: 255,
        alpha: 0x80,
        components: <double>[1, 1, 1],
        alphaComponent: 0x80 / 255,
      );
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': translucentWhite,
            'textPrimary': _c(0, 0, 0),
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
            contains('translucent'),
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
            ContrastWaiver(pair: 'nope', reason: 'x', ratio: 1),
          ],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(isA<TokenError>()),
      );
    });
  });

  group('hardening — contract description & waivers (items 7, 11, 12)', () {
    test('rejects a non-string slot description (item 7)', () {
      expect(
        () => Contract.fromJson(<String, Object?>{
          'slots': <String, Object?>{
            'a': <String, Object?>{'required': true, 'description': 42},
          },
          'contrast': <Object?>[],
        }, file: 'contract'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('description'), contains('string')),
          ),
        ),
      );
    });

    test('rejects two waivers for the same pair (item 11)', () {
      expect(
        () => _contract().checkContrast(
          <String, ColorValue>{
            'appBackground': _c(255, 255, 255),
            'textPrimary': _c(250, 250, 250),
            'primaryColor': _c(0, 0, 0),
          },
          waivers: const <ContrastWaiver>[
            ContrastWaiver(
              pair: 'textPrimary-on-appBackground',
              reason: 'first',
              ratio: 1.04,
            ),
            ContrastWaiver(
              pair: 'textPrimary-on-appBackground',
              reason: 'second, silently wins today',
              ratio: 1.04,
            ),
          ],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('duplicate'),
          ),
        ),
      );
    });

    test('rejects a waiver for a pair that does not apply (item 12)', () {
      // A contract whose contrast pair uses an optional foreground slot with
      // no fallback: when that slot is unset the pair is skipped, so a waiver
      // left for it is dead weight that would mask a later regression.
      final contract = Contract.fromJson(<String, Object?>{
        'slots': <String, Object?>{
          'bg': <String, Object?>{'required': true},
          'optText': <String, Object?>{'required': false},
        },
        'contrast': <Object?>[
          <String, Object?>{
            'id': 'optText-on-bg',
            'foreground': 'optText',
            'background': 'bg',
            'minRatio': 4.5,
          },
        ],
      }, file: 'contract');
      expect(
        () => contract.checkContrast(
          <String, ColorValue>{'bg': _c(255, 255, 255)},
          waivers: const <ContrastWaiver>[
            ContrastWaiver(pair: 'optText-on-bg', reason: 'stale', ratio: 2),
          ],
          brand: 'b',
          mode: 'm',
          file: 'f',
        ),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('does not apply'), contains('optText-on-bg')),
          ),
        ),
      );
    });
  });
}
