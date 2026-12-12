import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

Map<String, Object?> _color(String hex) {
  final h = hex.replaceFirst('#', '');
  final r = int.parse(h.substring(0, 2), radix: 16);
  final g = int.parse(h.substring(2, 4), radix: 16);
  final b = int.parse(h.substring(4, 6), radix: 16);
  return <String, Object?>{
    'colorSpace': 'srgb',
    'components': <double>[r / 255, g / 255, b / 255],
    'hex': '#${h.toUpperCase()}',
  };
}

void main() {
  group('parseTokenDocument', () {
    test(r'mounts tokens under the root and inherits the group $type', () {
      final tokens = parseTokenDocument(
        <String, Object?>{
          r'$type': 'color',
          'primary': <String, Object?>{
            '500': <String, Object?>{r'$value': _color('#2D8A64')},
          },
          'ref': <String, Object?>{r'$value': '{x.primary.500}'},
        },
        rootPath: 'x',
        file: 'f',
      );

      expect(tokens.keys, containsAll(<String>['x.primary.500', 'x.ref']));
      expect(tokens['x.primary.500']!.type, TokenType.color);
      expect((tokens['x.primary.500']!.value! as ColorValue).hex, '#2D8A64');
      expect(tokens['x.ref']!.isAlias, isTrue);
      expect(tokens['x.ref']!.alias!.target, 'x.primary.500');
    });

    test(r'carries over $description and the camelCase member mapping', () {
      final tokens = parseTokenDocument(
        <String, Object?>{
          r'$type': 'color',
          'neutral': <String, Object?>{
            '50': <String, Object?>{
              r'$value': _color('#F0ECE4'),
              r'$description': 'App background.',
            },
          },
        },
        rootPath: 'pf',
        file: 'f',
      );
      final token = tokens['pf.neutral.50']!;
      expect(token.description, 'App background.');
      expect(memberName('pf.neutral.50', rootPath: 'pf'), 'neutral50');
    });

    test('rejects a token name containing a dot', () {
      expect(
        () => parseTokenDocument(
          <String, Object?>{
            r'$type': 'color',
            'a.b': <String, Object?>{r'$value': _color('#000000')},
          },
          rootPath: 'x',
          file: 'f',
        ),
        throwsA(isA<TokenError>()),
      );
    });
  });

  group('parseSemanticMode', () {
    test(r'returns slots in order, with waivers from $extensions', () {
      final doc = parseSemanticMode(<String, Object?>{
        r'$type': 'color',
        r'$description': 'Light.',
        'appBackground': <String, Object?>{r'$value': '{pf.neutral.50}'},
        'cardBackground': <String, Object?>{r'$value': _color('#FFFFFF')},
        r'$extensions': <String, Object?>{
          'com.forma.contrast-waivers': <Object?>[
            <String, Object?>{
              'pair': 'x-on-y',
              'ratio': 2.78,
              'reason': 'legacy',
            },
          ],
        },
      }, file: 'f');

      expect(doc.slots.map((s) => s.path), <String>[
        'appBackground',
        'cardBackground',
      ]);
      expect(doc.description, 'Light.');
      expect(doc.slots.first.isAlias, isTrue);
      expect(doc.slots[1].isAlias, isFalse);
      expect(doc.extensions.containsKey('com.forma.contrast-waivers'), isTrue);
    });
  });

  group('hardening — rejects malformed tokens (items 5 & 7)', () {
    Map<String, Object?> doc(Map<String, Object?> token) => <String, Object?>{
      r'$type': 'color',
      'tok': token,
    };

    Matcher throwsToken(Object matcher) =>
        throwsA(isA<TokenError>().having((e) => e.message, 'message', matcher));

    void expectRejected(Map<String, Object?> token, Object matcher) {
      expect(
        () => parseTokenDocument(doc(token), rootPath: 'x', file: 'f'),
        throwsToken(matcher),
      );
    }

    test(r'rejects $ref beside $value in a token (item 5)', () {
      expectRejected(<String, Object?>{
        r'$value': _color('#000000'),
        r'$ref': '#/a',
      }, contains(r'$ref'));
    });

    test(r'rejects $extends beside $value in a token (item 5)', () {
      expectRejected(<String, Object?>{
        r'$value': _color('#000000'),
        r'$extends': 'a',
      }, contains(r'$extends'));
    });

    test('rejects an unknown non-dollar child key in a token (item 5)', () {
      expectRejected(<String, Object?>{
        r'$value': _color('#000000'),
        'child': 1,
      }, allOf(contains('unexpected child key'), contains('child')));
    });

    test(r'rejects a non-string $type (item 7)', () {
      expect(
        () => parseTokenDocument(
          <String, Object?>{
            r'$type': 42,
            'tok': <String, Object?>{r'$value': _color('#000000')},
          },
          rootPath: 'x',
          file: 'f',
        ),
        throwsToken(allOf(contains(r'$type'), contains('string'))),
      );
    });

    test(r'rejects a non-object $extensions (item 7)', () {
      expectRejected(<String, Object?>{
        r'$type': 'color',
        r'$value': _color('#000000'),
        r'$extensions': <Object?>['not', 'an', 'object'],
      }, allOf(contains(r'$extensions'), contains('object')));
    });

    test('rejects a non-string com.forma.dartName (item 7)', () {
      expectRejected(<String, Object?>{
        r'$type': 'color',
        r'$value': _color('#000000'),
        r'$extensions': <String, Object?>{'com.forma.dartName': 7},
      }, allOf(contains('com.forma.dartName'), contains('string')));
    });

    test(r'rejects a non-string group $description (item 7)', () {
      expect(
        () => parseTokenDocument(
          <String, Object?>{
            r'$type': 'color',
            r'$description': 123,
            'tok': <String, Object?>{r'$value': _color('#000000')},
          },
          rootPath: 'x',
          file: 'f',
        ),
        throwsToken(allOf(contains(r'$description'), contains('string'))),
      );
    });

    test(r'parseSemanticMode rejects a non-string $type (item 7)', () {
      expect(
        () => parseSemanticMode(<String, Object?>{
          r'$type': 9,
          'appBackground': <String, Object?>{r'$value': _color('#FFFFFF')},
        }, file: 'f'),
        throwsToken(allOf(contains(r'$type'), contains('string'))),
      );
    });

    test(r'parseSemanticMode rejects a non-object $extensions (item 7)', () {
      expect(
        () => parseSemanticMode(<String, Object?>{
          r'$type': 'color',
          'appBackground': <String, Object?>{r'$value': _color('#FFFFFF')},
          r'$extensions': 'nope',
        }, file: 'f'),
        throwsToken(allOf(contains(r'$extensions'), contains('object'))),
      );
    });
  });
}
