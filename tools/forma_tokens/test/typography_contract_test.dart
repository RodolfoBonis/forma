import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A minimal-but-valid typography contract: the 18 roles. Tests mutate a
/// decoded copy before parsing.
Map<String, Object?> _base() => <String, Object?>{
  r'$description': 'test',
  'root': <String, Object?>{
    'class': 'FormaTypeScale',
    'target': 'lib/src/theme/forma_type_scale',
    'description': 'root',
  },
  'roles': <Object?>[
    for (final name in const <String>[
      'display',
      'headingXl',
      'headingLg',
      'headingMd',
      'headingSm',
      'titleLg',
      'titleMd',
      'titleSm',
      'bodyLg',
      'bodyMd',
      'bodyMdStrong',
      'bodySm',
      'bodySmStrong',
      'caption',
      'captionStrong',
      'overline',
      'navLabel',
      'navLabelStrong',
    ])
      <String, Object?>{'name': name, 'description': name},
  ],
};

void main() {
  TypographyContract parse(Map<String, Object?> json) =>
      TypographyContract.fromJson(json, file: 'typography-contract');

  group('TypographyContract.fromJson', () {
    test('parses all 18 roles', () {
      final c = parse(_base());
      expect(c.rootClass, 'FormaTypeScale');
      expect(c.roleNames.length, 18);
      expect(c.roleNames.first, 'display');
      expect(c.roleNames, contains('bodyMd'));
    });

    test('rejects a duplicate role name', () {
      final json = _base();
      (json['roles']! as List).add(<String, Object?>{
        'name': 'bodyMd',
        'description': 'dup',
      });
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('duplicate'), contains('bodyMd')),
          ),
        ),
      );
    });

    test('rejects an empty roles list', () {
      final json = _base();
      (json['roles']! as List).clear();
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('must not be empty'),
          ),
        ),
      );
    });

    test('rejects a role name that is not a legal Dart identifier', () {
      final json = _base();
      (json['roles']! as List).cast<Map<String, Object?>>().first['name'] =
          '2xl';
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('2xl'),
          ),
        ),
      );
    });

    test(
      'rejects a role name colliding with a generated FormaTypeScale member',
      () {
        for (final reserved in const <String>[
          'copyWith',
          'lerp',
          'TextStyle',
        ]) {
          final json = _base();
          (json['roles']! as List).cast<Map<String, Object?>>().first['name'] =
              reserved;
          expect(
            () => parse(json),
            throwsA(
              isA<TokenError>().having(
                (e) => e.message,
                'message',
                allOf(contains(reserved), contains('collides')),
              ),
            ),
            reason: 'role named "$reserved" must be rejected',
          );
        }
      },
    );
  });

  group('the shipped typography contract', () {
    test('parses and declares 18 roles', () {
      final file = File(
        p.join(
          Directory.current.path,
          '..',
          '..',
          'tokens',
          'contract',
          'forma_typography_contract.json',
        ),
      );
      final c = parse(
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
      );
      expect(c.roleNames.length, 18);
      expect(c.roleNames, contains('bodyMd'));
    });
  });
}
