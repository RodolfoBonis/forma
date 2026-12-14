import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A minimal-but-valid v4 contract: one plain group and the feedback group,
/// plus a single contrast pair. Tests mutate a decoded copy before parsing.
Map<String, Object?> _baseContract() {
  final plainTokens = <Object?>[
    <String, Object?>{'name': 'canvas', 'description': 'd0'},
    <String, Object?>{'name': 'subtle', 'description': 'd1'},
  ];

  Map<String, Object?> tone(String name) => <String, Object?>{
    'name': name,
    'description': name,
  };

  return <String, Object?>{
    r'$description': 'test',
    'root': <String, Object?>{
      'class': 'FormaColors',
      'target': 'lib/src/theme/forma_colors',
      'description': 'root',
    },
    'groups': <Object?>[
      <String, Object?>{
        'field': 'bg',
        'class': 'FormaBgColors',
        'description': 'bg',
        'tokens': plainTokens,
      },
      <String, Object?>{
        'field': 'feedback',
        'class': 'FormaFeedbackColors',
        'description': 'fb',
        'toneClass': 'FormaFeedbackTone',
        'toneDescription': 'tone',
        'tones': <Object?>[tone('solid'), tone('soft'), tone('onSoft')],
        'tokens': <Object?>[
          <String, Object?>{'name': 'success', 'description': 'ok'},
          <String, Object?>{'name': 'warning', 'description': 'warn'},
          <String, Object?>{'name': 'danger', 'description': 'err'},
          <String, Object?>{'name': 'info', 'description': 'info'},
        ],
      },
    ],
    'contrast': <Object?>[
      <String, Object?>{
        'id': 'ok',
        'foreground': 'feedback.success.onSoft',
        'background': 'feedback.success.soft',
        'minRatio': 4.5,
      },
    ],
  };
}

void main() {
  ColorContract parse(Map<String, Object?> json) =>
      ColorContract.fromJson(json, file: 'contract');

  group('ColorContract.fromJson', () {
    test('enumerates v4 paths including the feedback tones', () {
      final c = parse(_baseContract());
      expect(
        c.v4Paths,
        containsAll(<String>[
          'bg.canvas',
          'bg.subtle',
          'feedback.success.solid',
          'feedback.success.soft',
          'feedback.success.onSoft',
          'feedback.info.solid',
        ]),
      );
      expect(c.rootClass, 'FormaColors');
    });

    test('builds a validation contract with all v4 tokens required', () {
      final contract = parse(_baseContract()).toValidationContract();
      expect(
        contract.requiredSlots,
        containsAll(<String>['bg.canvas', 'feedback.success.solid']),
      );
    });

    test('rejects a contrast pair referencing an unknown v4 token', () {
      final json = _baseContract();
      (json['contrast']! as List).add(<String, Object?>{
        'id': 'bad',
        'foreground': 'bg.canvas',
        'background': 'bg.ghost',
        'minRatio': 4.5,
      });
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('unknown v4 token'),
          ),
        ),
      );
    });

    test('rejects two groups sharing a field name', () {
      final json = _baseContract();
      (json['groups']! as List).add(<String, Object?>{
        'field': 'bg',
        'class': 'FormaBgColors2',
        'description': 'dup',
        'tokens': <Object?>[
          <String, Object?>{'name': 'x', 'description': 'x'},
        ],
      });
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('share the field name'),
          ),
        ),
      );
    });
  });

  group('the shipped contract', () {
    test('parses and enumerates the v4 groups', () {
      final file = File(
        p.join(
          Directory.current.path,
          '..',
          '..',
          'tokens',
          'contract',
          'forma_contract.json',
        ),
      );
      final c = parse(
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
      );
      // brand.subtle exists (the primarySubtle decision added it).
      expect(c.v4Paths, contains('brand.subtle'));
      expect(c.v4Paths, contains('feedback.danger.soft'));
    });
  });
}
