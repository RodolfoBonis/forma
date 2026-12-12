import 'package:forma_tokens/forma_tokens.dart';
import 'package:test/test.dart';

void main() {
  group('validateMemberName', () {
    test('accepts an ordinary camelCase member', () {
      expect(() => validateMemberName('neutral50', file: 'f'), returnsNormally);
    });

    test('rejects an identifier starting with a digit', () {
      expect(
        () => validateMemberName('2xl', file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });

    test('rejects a Dart reserved word', () {
      expect(
        () => validateMemberName('default', file: 'f'),
        throwsA(isA<TokenError>()),
      );
    });

    group('rejects Object members that would clash (item 6)', () {
      for (final name in <String>[
        'hashCode',
        'runtimeType',
        'toString',
        'noSuchMethod',
      ]) {
        test(name, () {
          expect(
            () => validateMemberName(name, file: 'f'),
            throwsA(isA<TokenError>()),
          );
        });
      }
    });

    group('rejects names that shadow an emitted type (item 6)', () {
      for (final name in <String>[
        'Color',
        'Duration',
        'double',
        'FormaThemeExtension',
      ]) {
        test(name, () {
          expect(
            () => validateMemberName(name, file: 'f'),
            throwsA(isA<TokenError>()),
          );
        });
      }
    });
  });
}
