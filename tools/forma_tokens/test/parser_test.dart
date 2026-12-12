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
}
