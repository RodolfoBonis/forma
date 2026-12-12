import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

ParsedToken _color(String path, int r, int g, int b) => ParsedToken(
  path: path,
  type: TokenType.color,
  file: 'test',
  source: null,
  value: ColorValue(
    red: r,
    green: g,
    blue: b,
    alpha: 0xFF,
    components: <double>[r / 255, g / 255, b / 255],
    alphaComponent: 1,
  ),
);

ParsedToken _alias(String path, String target) => ParsedToken(
  path: path,
  type: TokenType.color,
  file: 'test',
  source: '{$target}',
  alias: AliasReference(target),
);

void main() {
  group('resolveToken', () {
    test('resolves a multi-hop alias chain to the final literal', () {
      final tokens = <String, ParsedToken>{
        'a': _alias('a', 'b'),
        'b': _alias('b', 'c'),
        'c': _color('c', 13, 82, 56),
      };
      final resolved = resolveToken('a', tokens);
      expect((resolved.value as ColorValue).hex, '#0D5238');
      expect(resolved.aliasChain, <String>['b', 'c']);
      expect(resolved.isAlias, isTrue);
    });

    test('a literal resolves to itself with an empty chain', () {
      final tokens = <String, ParsedToken>{'c': _color('c', 0, 0, 0)};
      final resolved = resolveToken('c', tokens);
      expect(resolved.aliasChain, isEmpty);
      expect(resolved.isAlias, isFalse);
    });

    test('throws on a cycle, naming the token', () {
      final tokens = <String, ParsedToken>{
        'a': _alias('a', 'b'),
        'b': _alias('b', 'a'),
      };
      expect(
        () => resolveToken('a', tokens),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('cycle'),
          ),
        ),
      );
    });

    test('throws on a dangling reference, naming the target', () {
      final tokens = <String, ParsedToken>{'a': _alias('a', 'missing')};
      expect(
        () => resolveToken('a', tokens),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('dangling'), contains('missing')),
          ),
        ),
      );
    });

    test('resolveAll resolves every entry', () {
      final tokens = <String, ParsedToken>{
        'a': _alias('a', 'b'),
        'b': _color('b', 255, 255, 255),
      };
      final all = resolveAll(tokens);
      expect(all.keys, containsAll(<String>['a', 'b']));
      expect((all['a']!.value as ColorValue).hex, '#FFFFFF');
    });
  });
}
