import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A minimal-but-valid typography contract: three roles mapping to three
/// distinct legacy slots. Tests mutate a decoded copy before parsing.
Map<String, Object?> _base() => <String, Object?>{
  r'$description': 'test',
  'root': <String, Object?>{
    'class': 'FormaTypeScale',
    'target': 'lib/src/theme/forma_type_scale',
    'description': 'root',
  },
  'roles': <Object?>[
    for (final (name, legacy) in const <(String, String)>[
      ('display', 'displayHero'),
      ('headingXl', 'h1'),
      ('headingLg', 'h2'),
      ('headingMd', 'h3'),
      ('headingSm', 'h4'),
      ('titleLg', 'title18'),
      ('titleMd', 'title16'),
      ('titleSm', 'title15'),
      ('bodyLg', 'body16'),
      ('bodyMd', 'body14'),
      ('bodyMdStrong', 'body14Medium'),
      ('bodySm', 'body13'),
      ('bodySmStrong', 'body13Bold'),
      ('caption', 'caption12'),
      ('captionStrong', 'caption12Med'),
      ('overline', 'overline10'),
      ('navLabel', 'nav10'),
      ('navLabelStrong', 'nav10Bold'),
    ])
      <String, Object?>{'name': name, 'legacy': legacy, 'description': name},
  ],
};

void main() {
  TypographyContract parse(Map<String, Object?> json) =>
      TypographyContract.fromJson(json, file: 'typography-contract');

  group('TypographyContract.fromJson', () {
    test('parses all 18 roles and the legacy mapping', () {
      final c = parse(_base());
      expect(c.rootClass, 'FormaTypeScale');
      expect(c.roleNames.length, 18);
      expect(c.roleNames.first, 'display');
      final body = c.roles.firstWhere((r) => r.name == 'bodyMd');
      expect(body.legacy, 'body14');
    });

    test('rejects a role mapping to a non-FormaTypographyExtension slot', () {
      final json = _base();
      (json['roles']! as List).cast<Map<String, Object?>>().first['legacy'] =
          'notASlot';
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('notASlot'), contains('FormaTypographyExtension')),
          ),
        ),
      );
    });

    test('rejects a duplicate role name', () {
      final json = _base();
      (json['roles']! as List).add(<String, Object?>{
        'name': 'bodyMd',
        'legacy': 'nav10',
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

    test('rejects two roles mapping to one legacy slot', () {
      final json = _base();
      // Map an extra role onto an already-used slot (body14).
      (json['roles']! as List).cast<Map<String, Object?>>().firstWhere(
        (r) => r['name'] == 'bodySm',
      )['legacy'] = 'body14';
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('one-to-one'), contains('body14')),
          ),
        ),
      );
    });

    test('rejects an incomplete (not total) mapping', () {
      final json = _base();
      (json['roles']! as List).removeLast();
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('not total'), contains('nav10Bold')),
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
          'toLegacy',
          'fromLegacy',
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
    test('parses and covers the 18 canonical legacy slots', () {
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
      final mapped = <String>{for (final r in c.roles) r.legacy};
      expect(mapped, canonicalTypographySlots);
      expect(c.roleNames, contains('bodyMd'));
    });
  });
}
