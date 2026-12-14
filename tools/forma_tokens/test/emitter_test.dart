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

ParsedToken _color(String path, ColorValue value, {String? description}) =>
    ParsedToken(
      path: path,
      type: TokenType.color,
      file: 't',
      source: null,
      value: value,
      description: description,
    );

void main() {
  group('literals', () {
    test('colorLiteral emits an 8-digit ARGB Color', () {
      expect(colorLiteral(_c(13, 82, 56)), 'Color(0xFF0D5238)');
      expect(colorLiteral(_c(255, 255, 255)), 'Color(0xFFFFFFFF)');
    });

    test('numLiteral drops a needless .0', () {
      expect(numLiteral(4), '4');
      expect(numLiteral(4.0), '4');
      expect(numLiteral(1.5), '1.5');
    });
  });

  group('DartRefs', () {
    test('resolves an alias target to ClassName.member', () {
      final tokens = <String, ParsedToken>{
        'plantao_facil.neutral.50': _color(
          'plantao_facil.neutral.50',
          _c(240, 236, 228),
        ),
      };
      final refs = DartRefs(
        tokens: tokens,
        rootToClass: <String, String>{'plantao_facil': 'PfColors'},
      );
      expect(refs.refFor('plantao_facil.neutral.50'), 'PfColors.neutral50');
    });
  });

  group('emitTokenClass', () {
    test('emits a dimension scale class wrapping a long dartdoc', () {
      const spec = GeneratedClass(
        source: 'spacing.json',
        root: 'spacing',
        className: 'FormaSpacing',
        target: 'lib/src/tokens/forma_spacing',
        classModifier: 'abstract class',
      );
      final out = emitTokenClass(
        spec,
        <ParsedToken>[
          ParsedToken(
            path: 'spacing.xs',
            type: TokenType.dimension,
            file: 't',
            source: null,
            value: const DimensionValue(4, 'px'),
            description:
                '4px — the extra-small spacing step used between tightly '
                'grouped elements such as an icon and the label beside it.',
          ),
        ],
        sourcePath: 'tokens/core/spacing.json',
        classDescription: 'Spacing tokens.',
      );
      expect(out, contains('abstract class FormaSpacing {'));
      expect(out, contains('static const double xs = 4;'));

      final lines = out.split('\n');
      for (final line in lines) {
        expect(line.length, lessThanOrEqualTo(80), reason: line);
      }
      // The description is too long for one line, so it wraps onto at least
      // two dartdoc comment lines.
      final docLines = lines.where((l) => l.startsWith('  /// ')).toList();
      expect(docLines.length, greaterThanOrEqualTo(2));
    });

    test('imports painting for a colour class', () {
      const spec = GeneratedClass(
        source: 'primitives.json',
        root: 'x',
        className: 'XColors',
        target: 'lib/x',
        classModifier: 'abstract final class',
      );
      final out = emitTokenClass(spec, <ParsedToken>[
        _color('x.white', _c(255, 255, 255), description: 'White.'),
      ], sourcePath: 'tokens/x.json');
      expect(out, contains("import 'package:flutter/painting.dart';"));
      expect(out, contains('static const Color white = Color(0xFFFFFFFF);'));
    });

    test('emits a same-class alias as a bare member reference', () {
      const spec = GeneratedClass(
        source: 'primitives.json',
        root: 'x',
        className: 'XColors',
        target: 'lib/x',
        classModifier: 'abstract final class',
      );
      final out = emitTokenClass(spec, <ParsedToken>[
        _color('x.white', _c(255, 255, 255)),
        ParsedToken(
          path: 'x.onSurface',
          type: TokenType.color,
          file: 't',
          source: '{x.white}',
          alias: const AliasReference('x.white'),
        ),
      ], sourcePath: 'tokens/x.json');
      expect(out, contains('static const Color onSurface = white;'));
    });

    test('rejects an alias that crosses namespaces', () {
      const spec = GeneratedClass(
        source: 'primitives.json',
        root: 'dominus',
        className: 'DominusColors',
        target: 'lib/x',
        classModifier: 'abstract final class',
      );
      expect(
        () => emitTokenClass(spec, <ParsedToken>[
          ParsedToken(
            path: 'dominus.borrowed',
            type: TokenType.color,
            file: 't',
            source: '{plantao_facil.neutral.900}',
            alias: const AliasReference('plantao_facil.neutral.900'),
          ),
        ], sourcePath: 'tokens/x.json'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('crosses namespaces'),
          ),
        ),
      );
    });

    test('rejects a member name that is a Dart reserved word', () {
      const spec = GeneratedClass(
        source: 'primitives.json',
        root: 'x',
        className: 'XColors',
        target: 'lib/x',
        classModifier: 'abstract final class',
      );
      expect(
        () => emitTokenClass(spec, <ParsedToken>[
          _color('x.default', _c(0, 0, 0)),
        ], sourcePath: 'tokens/x.json'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('default'), contains('reserved word')),
          ),
        ),
      );
    });

    test('rejects a member name that starts with a digit', () {
      const spec = GeneratedClass(
        source: 'radius.json',
        root: 'radius',
        className: 'FormaRadius',
        target: 'lib/x',
        classModifier: 'abstract class',
      );
      expect(
        () => emitTokenClass(spec, <ParsedToken>[
          ParsedToken(
            path: 'radius.2xl',
            type: TokenType.dimension,
            file: 't',
            source: null,
            value: const DimensionValue(24, 'px'),
          ),
        ], sourcePath: 'tokens/x.json'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('2xl'),
          ),
        ),
      );
    });

    test('rejects two tokens mapping to the same Dart member', () {
      const spec = GeneratedClass(
        source: 'primitives.json',
        root: 'x',
        className: 'XColors',
        target: 'lib/x',
        classModifier: 'abstract final class',
      );
      expect(
        () => emitTokenClass(spec, <ParsedToken>[
          _color('x.primary.700', _c(1, 1, 1)),
          _color('x.primary700', _c(2, 2, 2)),
        ], sourcePath: 'tokens/x.json'),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('primary700'), contains('same Dart member')),
          ),
        ),
      );
    });
  });

  group('emitReExport', () {
    test('re-exports the generated file', () {
      final out = emitReExport(
        'pf_colors.g.dart',
        sourcePath: 'tokens/pf.json',
      );
      expect(out, contains("export 'pf_colors.g.dart';"));
      expect(out, contains('// GENERATED by tools/forma_tokens'));
    });
  });

  group('emitSemanticHolder', () {
    test('emits a const FormaThemeExtension with alias references', () {
      const spec = SemanticSpec(
        className: 'PfSemanticColors',
        target: 'lib/theme/pf_semantic_colors',
        classModifier: 'abstract final class',
        modes: <SemanticMode>[
          SemanticMode(name: 'light', member: 'light', source: 'x'),
        ],
      );
      final out = emitSemanticHolder(
        spec,
        sourcePath: 'tokens/brands/plantao_facil/modes/*.json',
        primitivesImport:
            'package:forma_theme_plantao_facil/tokens/pf_colors.dart',
        classDescription: 'Generated semantic colours.',
        needsColorImport: false,
        members: const <SemanticMember>[
          SemanticMember(
            member: 'light',
            description: 'Light.',
            isConst: true,
            slots: <SemanticSlotValue>[
              SemanticSlotValue(
                slot: 'appBackground',
                expr: 'PfColors.neutral50',
              ),
            ],
          ),
        ],
      );
      expect(
        out,
        contains(
          'static const FormaThemeExtension light = FormaThemeExtension(',
        ),
      );
      expect(out, contains('appBackground: PfColors.neutral50,'));
      expect(out, isNot(contains('= const FormaThemeExtension')));
    });

    test("writes a slot's description as // comments above the argument", () {
      const spec = SemanticSpec(
        className: 'PfSemanticColors',
        target: 'lib/theme/pf_semantic_colors',
        classModifier: 'abstract final class',
        modes: <SemanticMode>[
          SemanticMode(name: 'light', member: 'light', source: 'x'),
        ],
      );
      final out = emitSemanticHolder(
        spec,
        sourcePath: 'tokens/brands/plantao_facil/modes/*.json',
        primitivesImport:
            'package:forma_theme_plantao_facil/tokens/pf_colors.dart',
        classDescription: 'Generated semantic colours.',
        needsColorImport: false,
        members: const <SemanticMember>[
          SemanticMember(
            member: 'light',
            description: 'Light.',
            isConst: true,
            slots: <SemanticSlotValue>[
              SemanticSlotValue(
                slot: 'warningText',
                expr: 'PfColors.honey900',
                description: 'Darkest step for 10.19:1 on honey/100.',
              ),
            ],
          ),
        ],
      );
      final lines = out.split('\n');
      final commentIndex = lines.indexWhere(
        (l) => l.contains('// Darkest step for 10.19:1 on honey/100.'),
      );
      final slotIndex = lines.indexWhere(
        (l) => l.contains('warningText: PfColors.honey900,'),
      );
      expect(commentIndex, greaterThanOrEqualTo(0));
      expect(slotIndex, greaterThan(commentIndex));
    });
  });

  group('emitTypeScaleHolder packageScoped', () {
    const contract = TypographyContract(
      rootClass: 'FormaTypeScale',
      rootTarget: 'lib/src/theme/forma_type_scale',
      rootDescription: 'The v4 type scale.',
      roles: <TypeRole>[
        TypeRole(name: 'bodyMd', legacy: 'body14', description: 'Body text.'),
      ],
    );

    String emit({required bool packageScoped}) => emitTypeScaleHolder(
      contract,
      className: 'DemoTypeScale',
      classModifier: 'abstract final class',
      sourcePath: 'tokens/brands/demo/typography.json',
      foundationImport: 'package:forma_foundation/forma_foundation.dart',
      classDescription: 'Demo scale.',
      styles: <TypeStyleValue>[
        TypeStyleValue(
          role: 'bodyMd',
          family: 'DM Sans',
          package: 'forma_theme_demo',
          fontSize: 14,
          fontWeight: 400,
          weightAxis: false,
          packageScoped: packageScoped,
        ),
      ],
    );

    test('off: emits the resolved family with no package: argument', () {
      final out = emit(packageScoped: false);
      expect(out, contains("fontFamily: 'packages/forma_theme_demo/DM Sans'"));
      expect(out, isNot(contains("package: 'forma_theme_demo'")));
    });

    test('on: emits a bare family with a separate package: argument', () {
      final out = emit(packageScoped: true);
      expect(out, contains("fontFamily: 'DM Sans'"));
      expect(out, contains("package: 'forma_theme_demo'"));
      expect(
        out,
        isNot(contains("fontFamily: 'packages/forma_theme_demo/DM Sans'")),
      );
    });
  });
}
