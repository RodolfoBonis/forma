import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The 19 non-status legacy slots, each mapped to a distinct token in the
/// plain `bg` group below (so the mapping is one-to-one). The first slot,
/// `appBackground`, maps to `bg.canvas`.
const _plainSlots = <String>[
  'appBackground',
  'cardBackground',
  'surfaceElevated',
  'primaryColor',
  'primaryHover',
  'primaryPress',
  'primarySurface',
  'primaryBorder',
  'primarySubtle',
  'onPrimary',
  'secondaryColor',
  'secondarySurface',
  'accentColor',
  'accentSurface',
  'textPrimary',
  'textMuted',
  'textHint',
  'border',
  'borderStrong',
];

/// A minimal-but-valid v4 contract: one plain group and the feedback group, a
/// one-to-one total legacy mapping over the canonical slots, and a single
/// `legacyFallback` for the one v4 token no legacy slot maps to
/// (`feedback.info.solid`). Tests mutate a decoded copy before parsing.
Map<String, Object?> _baseContract() {
  final plainTokens = <Object?>[];
  final legacy = <String, Object?>{};
  for (var i = 0; i < _plainSlots.length; i++) {
    final name = i == 0 ? 'canvas' : 't$i';
    plainTokens.add(<String, Object?>{'name': name, 'description': 'd$i'});
    legacy[_plainSlots[i]] = 'bg.$name';
  }
  // The 11 status slots map onto the feedback tones.
  legacy['successColor'] = 'feedback.success.solid';
  legacy['successSurface'] = 'feedback.success.soft';
  legacy['successText'] = 'feedback.success.onSoft';
  legacy['warningColor'] = 'feedback.warning.solid';
  legacy['warningSurface'] = 'feedback.warning.soft';
  legacy['warningText'] = 'feedback.warning.onSoft';
  legacy['errorColor'] = 'feedback.danger.solid';
  legacy['errorSurface'] = 'feedback.danger.soft';
  legacy['errorText'] = 'feedback.danger.onSoft';
  legacy['infoSurface'] = 'feedback.info.soft';
  legacy['infoText'] = 'feedback.info.onSoft';
  legacy['urgencySurface'] = <String, Object?>{
    'legacyOnly': true,
    'description': 'going away in v5',
  };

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
    'legacy': legacy,
    // feedback.info.solid is the one v4 token no legacy slot maps to.
    'legacyFallbacks': <String, Object?>{
      'feedback.info.solid': 'feedback.info.onSoft',
    },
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
          'feedback.success.solid',
          'feedback.success.soft',
          'feedback.success.onSoft',
          'feedback.info.solid',
        ]),
      );
      expect(c.rootClass, 'FormaColors');
      expect(c.legacyOnly.keys, contains('urgencySurface'));
      expect(c.legacyMap['appBackground'], 'bg.canvas');
      // The v4-only token resolves to its fallback's legacy slot.
      expect(c.legacyFallbacks['feedback.info.solid'], 'feedback.info.onSoft');
      expect(c.legacyExprFor('feedback.info.solid'), 'legacy.infoText');
      // An optional legacy slot is read through its resolved* getter.
      expect(c.legacyExprFor('bg.t5'), 'legacy.resolvedPrimaryPress');
    });

    test('builds a validation contract with all v4 tokens required', () {
      final contract = parse(_baseContract()).toValidationContract();
      expect(contract.requiredSlots, containsAll(<String>['bg.canvas']));
      expect(contract.slots.containsKey('urgencySurface'), isTrue);
    });

    test('rejects a legacy slot mapping to a non-v4 token', () {
      final json = _baseContract();
      (json['legacy']! as Map<String, Object?>)['appBackground'] = 'bg.ghost';
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('appBackground'), contains('bg.ghost')),
          ),
        ),
      );
    });

    test('rejects an incomplete legacy mapping (not total)', () {
      final json = _baseContract();
      (json['legacy']! as Map<String, Object?>).remove('textPrimary');
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('not total'), contains('textPrimary')),
          ),
        ),
      );
    });

    test('rejects a legacy mapping with an unknown slot', () {
      final json = _baseContract();
      // Map onto the one non-target v4 token so the unknown-slot check (not the
      // one-to-one check) is what fires.
      (json['legacy']! as Map<String, Object?>)['madeUpSlot'] =
          'feedback.info.solid';
      expect(
        () => parse(json),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('unknown slot'), contains('madeUpSlot')),
          ),
        ),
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
  });

  group('the shipped contract', () {
    test('parses and covers the 31 canonical legacy slots', () {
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
      final covered = <String>{...c.legacyMap.keys, ...c.legacyOnly.keys};
      expect(covered, canonicalLegacySlots);
      // brand.subtle exists (the primarySubtle decision added it).
      expect(c.v4Paths, contains('brand.subtle'));
      expect(c.legacyMap['primarySubtle'], 'brand.subtle');
    });
  });
}
