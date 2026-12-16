import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'fixture_contracts.dart';

/// The real v4 contract, read from the repo so the fixture never drifts from
/// the shipped contract. The pipeline package's cwd under `dart test` is its
/// own directory, so the repo root is two levels up.
String _realContract() {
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
  return file.readAsStringSync();
}

// The shape, effects and component contracts the fixtures run against are
// frozen snapshots in `fixture_contracts.dart`, so adding a real slot never
// breaks these tests; the real tree is covered by the `real tokens/ tree` test.

/// A valid brand `shape.json` as a Dart map, with [mutate] applied before
/// encoding. Radii/sizes are literal dimensions except `input`, which aliases
/// the fixture core scale to exercise the alias path.
String _shapeJson([void Function(Map<String, Object?> json) mutate = _noop]) {
  Map<String, Object?> dim(num v) => <String, Object?>{
    r'$value': <String, Object?>{'value': v, 'unit': 'px'},
  };
  final json = <String, Object?>{
    r'$description': 'Acme shape.',
    'radii': <String, Object?>{
      r'$type': 'dimension',
      'button': dim(8),
      'input': <String, Object?>{r'$value': '{scale.xs}'},
      'card': dim(12),
      'chip': dim(999),
      'dialog': dim(16),
    },
    'density': <String, Object?>{
      'mode': 'comfortable',
      'fullWidthButtons': true,
      'buttonHeight': dim(48),
      'buttonHeightSm': dim(40),
      'inputHeight': dim(48),
      'minTouchTarget': dim(44),
    },
  };
  mutate(json);
  return const JsonEncoder.withIndent('  ').convert(json);
}

void _noop(Map<String, Object?> json) {}

/// Builds a complete v4 mode document that fills every contract token with an
/// alias to an `acme` primitive, plus a `brand.hover` mix. [leaves] overrides
/// individual dotted paths.
String _modeJson({
  Map<String, Object?> leaves = const <String, Object?>{},
  Map<String, Object?>? extensions,
  String? description,
}) {
  // Default alias per path family, chosen so every contrast pair passes:
  // black text on white surfaces (21:1), white onBrand on the #804020 brand
  // base (7.86:1), black onSoft on white soft (21:1).
  const white = <String>{
    'bg.canvas',
    'bg.subtle',
    'surface.base',
    'surface.raised',
    'surface.sunken',
    'text.onBrand',
    'icon.onBrand',
    'text.onSecondary',
    'text.onAccent',
    'text.onDanger',
    'brand.soft',
    'brand.subtle',
    'secondary.soft',
    'accent.soft',
    'feedback.success.soft',
    'feedback.warning.soft',
    'feedback.danger.soft',
    'feedback.info.soft',
  };
  const brand = <String>{
    'brand.base',
    'text.brand',
    'text.interactive',
    'border.focus',
    'brand.softBorder',
    'secondary.base',
    'accent.base',
    'feedback.success.solid',
    'feedback.warning.solid',
    'feedback.danger.solid',
    'feedback.info.solid',
  };
  String aliasFor(String path) {
    if (white.contains(path)) return '{acme.white}';
    if (brand.contains(path)) return '{acme.brand.500}';
    if (path == 'brand.pressed') return '{acme.brand.700}';
    return '{acme.black}';
  }

  final contract = ColorContract.fromJson(
    jsonDecode(_realContract()) as Map<String, Object?>,
    file: 'contract',
  );
  final flat = <String, Object?>{};
  for (final path in contract.v4Paths) {
    flat[path] = <String, Object?>{r'$value': aliasFor(path)};
  }
  // brand.hover is the default-pressed midpoint mix.
  flat['brand.hover'] = <String, Object?>{
    r'$value': <String, Object?>{
      'colorSpace': 'srgb',
      'components': <double>[
        0.3764705882352941,
        0.18823529411764706,
        0.09411764705882353,
      ],
      'hex': '#603018',
    },
    r'$description': 'Midpoint hover.',
    r'$extensions': <String, Object?>{
      'com.forma.mix': <String, Object?>{
        'a': '{acme.brand.500}',
        'b': '{acme.brand.700}',
        't': 0.5,
      },
    },
  };
  flat.addAll(leaves);

  final doc = <String, Object?>{
    r'$type': 'color',
    r'$description': ?description,
  };
  for (final entry in flat.entries) {
    final segments = entry.key.split('.');
    var node = doc;
    for (var i = 0; i < segments.length - 1; i++) {
      final existing = node[segments[i]];
      if (existing is Map<String, Object?>) {
        node = existing;
      } else {
        final child = <String, Object?>{};
        node[segments[i]] = child;
        node = child;
      }
    }
    node[segments.last] = entry.value;
  }
  if (extensions != null) doc[r'$extensions'] = extensions;
  return const JsonEncoder.withIndent('  ').convert(doc);
}

const _coreManifest = '''
{
  "package": "packages/core/foundation",
  "packageName": "foundation",
  "scales": [
    {
      "source": "scale.json",
      "root": "scale",
      "class": "FormaScale",
      "target": "lib/scale",
      "classModifier": "abstract final class"
    },
    {
      "source": "durations.json",
      "root": "dur",
      "class": "FixtureDurations",
      "target": "lib/dur",
      "classModifier": "abstract final class"
    }
  ]
}
''';

const _scale = r'''
{
  "$type": "dimension",
  "xs": { "$value": { "value": 4, "unit": "px" } }
}
''';

const _durations = r'''
{
  "$type": "duration",
  "quick": { "$value": { "value": 100, "unit": "ms" } }
}
''';

/// A core elevation document (all three levels, single-layer literal shadows).
const _coreElevation = r'''
{
  "$type": "shadow",
  "level1": { "$value": [ { "color": { "colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.2, "hex": "#00000033" }, "offsetX": { "value": 0, "unit": "px" }, "offsetY": { "value": 2, "unit": "px" }, "blur": { "value": 4, "unit": "px" }, "spread": { "value": 0, "unit": "px" } } ] },
  "level2": { "$value": [ { "color": { "colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.2, "hex": "#00000033" }, "offsetX": { "value": 0, "unit": "px" }, "offsetY": { "value": 8, "unit": "px" }, "blur": { "value": 16, "unit": "px" }, "spread": { "value": 0, "unit": "px" } } ] },
  "level3": { "$value": [ { "color": { "colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.2, "hex": "#00000033" }, "offsetX": { "value": 0, "unit": "px" }, "offsetY": { "value": 16, "unit": "px" }, "blur": { "value": 32, "unit": "px" }, "spread": { "value": 0, "unit": "px" } } ] }
}
''';

/// A core motion document: instant literal, fast aliasing the `dur` primitive
/// (so the alias -> reference path is exercised), base/slow literals, and the
/// three easing curves.
const _coreMotion = r'''
{
  "durations": {
    "$type": "duration",
    "instant": { "$value": { "value": 120, "unit": "ms" } },
    "fast": { "$value": "{dur.quick}" },
    "base": { "$value": { "value": 280, "unit": "ms" } },
    "slow": { "$value": { "value": 400, "unit": "ms" } }
  },
  "easing": {
    "$type": "cubicBezier",
    "standard": { "$value": [0.2, 0.0, 0.4, 1.0] },
    "decelerate": { "$value": [0.0, 0.0, 0.5, 1.0] },
    "inOut": { "$value": [0.4, 0.0, 0.6, 1.0] }
  }
}
''';

/// A valid brand `effects.json` as a Dart map, with [mutate] applied before
/// encoding. Authors elevation and motion durations (overriding the core) and
/// omits easing, so the easing curves fall back to the core defaults.
String _effectsJson([void Function(Map<String, Object?> json) mutate = _noop]) {
  Map<String, Object?> dim(num v) => <String, Object?>{
    'value': v,
    'unit': 'px',
  };
  Map<String, Object?> layer(num y, num blur) => <String, Object?>{
    'color': <String, Object?>{
      'colorSpace': 'srgb',
      'components': <double>[0, 0, 0],
      'alpha': 0.2,
      'hex': '#00000033',
    },
    'offsetX': dim(0),
    'offsetY': dim(y),
    'blur': dim(blur),
    'spread': dim(0),
  };
  Map<String, Object?> ms(num v) => <String, Object?>{
    r'$value': <String, Object?>{'value': v, 'unit': 'ms'},
  };
  final json = <String, Object?>{
    r'$description': 'Acme effects.',
    'elevation': <String, Object?>{
      r'$type': 'shadow',
      'level1': <String, Object?>{
        r'$value': <Object?>[layer(1, 2)],
      },
      'level2': <String, Object?>{
        r'$value': <Object?>[layer(4, 8)],
      },
      'level3': <String, Object?>{
        r'$value': <Object?>[layer(8, 16)],
      },
    },
    'motion': <String, Object?>{
      'durations': <String, Object?>{
        r'$type': 'duration',
        'instant': ms(100),
        'fast': ms(200),
        'base': ms(300),
        'slow': ms(500),
      },
    },
  };
  mutate(json);
  return const JsonEncoder.withIndent('  ').convert(json);
}

/// A core components document: every component/slot the contract names, with
/// the values the real core authors (so the fixture never drifts in intent).
const _coreComponents = r'''
{
  "badge": {
    "labelSize": { "$type": "dimension", "$value": { "value": 11, "unit": "px" } },
    "labelWeight": { "$type": "fontWeight", "$value": 600 }
  },
  "avatar": {
    "initialsWeight": { "$type": "fontWeight", "$value": 700 }
  },
  "modeToggle": {
    "labelWeight": { "$type": "fontWeight", "$value": 400 },
    "selectedLabelWeight": { "$type": "fontWeight", "$value": 700 }
  },
  "alert": {
    "surface": { "$type": "color", "$value": "{feedback.danger.soft}" },
    "border": { "$type": "color", "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" } }
  }
}
''';

/// A valid brand `components.json` as a Dart map, with [mutate] applied before
/// encoding. Overrides badge.labelWeight and avatar.initialsWeight (so the
/// override path is exercised) and inherits every other slot from the core.
String _componentsJson([
  void Function(Map<String, Object?> json) mutate = _noop,
]) {
  Map<String, Object?> fw(int v) => <String, Object?>{
    r'$type': 'fontWeight',
    r'$value': v,
  };
  final json = <String, Object?>{
    r'$description': 'Acme components.',
    'badge': <String, Object?>{'labelWeight': fw(400)},
    'avatar': <String, Object?>{'initialsWeight': fw(400)},
  };
  mutate(json);
  return const JsonEncoder.withIndent('  ').convert(json);
}

const _brandManifest = '''
{
  "brand": "acme",
  "package": "packages/brands/acme",
  "packageName": "acme",
  "primitives": {
    "source": "primitives.json",
    "root": "acme",
    "class": "AcmeColors",
    "target": "lib/acme_colors",
    "classModifier": "abstract final class"
  },
  "semantics": {
    "class": "AcmeSemanticColors",
    "target": "lib/acme_semantic_colors",
    "classModifier": "abstract final class",
    "modes": [
      { "name": "light", "member": "light", "source": "modes/light.json" }
    ]
  },
  "typography": {
    "class": "AcmeTypeScale",
    "target": "lib/acme_type_scale",
    "source": "typography.json",
    "classModifier": "abstract final class"
  },
  "shape": {
    "class": "AcmeShape",
    "target": "lib/acme_shape",
    "source": "shape.json",
    "classModifier": "abstract final class"
  },
  "effects": {
    "class": "AcmeEffects",
    "target": "lib/acme_effects",
    "source": "effects.json",
    "classModifier": "abstract final class"
  },
  "components": {
    "class": "AcmeComponents",
    "target": "lib/acme_components",
    "source": "components.json",
    "classModifier": "abstract final class"
  }
}
''';

String get _twoModeManifest => _brandManifest.replaceFirst(
  '      { "name": "light", "member": "light", "source": "modes/light.json" }\n',
  '      { "name": "light", "member": "light", "source": "modes/light.json" },\n'
      '      { "name": "dark", "member": "dark", "source": "modes/dark.json" }\n',
);

const _primitives = r'''
{
  "$type": "color",
  "white": {
    "$value": { "colorSpace": "srgb", "components": [1, 1, 1], "hex": "#FFFFFF" }
  },
  "black": {
    "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
  },
  "brand": {
    "500": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.5019607843137255, 0.25098039215686274, 0.12549019607843137],
        "hex": "#804020"
      }
    },
    "700": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.25098039215686274, 0.12549019607843137, 0.06274509803921569],
        "hex": "#402010"
      }
    }
  },
  "onBrand": { "$value": "{acme.white}" },
  "scrim": {
    "$value": {
      "colorSpace": "srgb",
      "components": [0, 0, 0],
      "alpha": 0.5019607843137255,
      "hex": "#00000080"
    }
  },
  "legacyBlue": {
    "$value": { "colorSpace": "srgb", "components": [0, 0, 1], "hex": "#0000FF" },
    "$extensions": { "com.forma.dartName": "brandBlueLegacy" }
  }
}
''';

const _modePath = 'tokens/brands/acme/modes/light.json';
const _primitivesPath = 'tokens/brands/acme/primitives.json';

/// A small, self-contained token tree the pipeline can run against. Tests tweak
/// individual files via [files] before calling [materialise].
class _Fixture {
  new() : files = Map<String, String>.from(_baseline());

  final Map<String, String> files;

  void materialise(Directory root) {
    files.forEach((rel, content) {
      File(p.join(root.path, rel))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(content);
    });
  }
}

Map<String, String> _baseline() => <String, String>{
  'tokens/contract/forma_contract.json': _realContract(),
  'tokens/contract/forma_typography_contract.json': _realTypographyContract(),
  'tokens/core/manifest.json': _coreManifest,
  'tokens/core/scale.json': _scale,
  'tokens/brands/acme/manifest.json': _brandManifest,
  'tokens/brands/acme/primitives.json': _primitives,
  'tokens/brands/acme/modes/light.json': _modeJson(description: 'Acme light.'),
  'tokens/contract/forma_shape_contract.json': shapeContractFixture,
  'tokens/contract/forma_effects_contract.json': effectsContractFixture,
  'tokens/core/durations.json': _durations,
  'tokens/core/elevation.json': _coreElevation,
  'tokens/core/motion.json': _coreMotion,
  'tokens/brands/acme/typography.json': _typographyJson(),
  'tokens/brands/acme/shape.json': _shapeJson(),
  'tokens/brands/acme/effects.json': _effectsJson(),
  'tokens/contract/forma_components_contract.json': componentsContractFixture,
  'tokens/core/components.json': _coreComponents,
  'tokens/brands/acme/components.json': _componentsJson(),
  // The brand package's pubspec + font asset, so the tool can verify that every
  // family the brand declares is bundled (see font validation).
  'packages/brands/acme/pubspec.yaml': brandPubspec(<String>['Inter']),
  'packages/brands/acme/fonts/Inter.ttf': _fontStub,
};

/// A stand-in for a bundled `.ttf`: the font-bundling check only tests that the
/// asset file exists, so any content suffices.
const _fontStub = 'TTF-STUB';

/// A minimal brand `pubspec.yaml` that declares each of [families] under
/// `flutter: fonts:` with an asset at `fonts/<family-without-spaces>.ttf`.
String brandPubspec(List<String> families) {
  final buffer = StringBuffer('name: acme\n\nflutter:\n  fonts:\n');
  for (final family in families) {
    final asset = 'fonts/${family.replaceAll(' ', '')}.ttf';
    buffer
      ..writeln('    - family: $family')
      ..writeln('      fonts:')
      ..writeln('        - asset: $asset');
  }
  return buffer.toString();
}

/// A copy of the real contract JSON with [mutate] applied, re-encoded.
String _contractWith(void Function(Map<String, Object?> json) mutate) {
  final json = jsonDecode(_realContract()) as Map<String, Object?>;
  mutate(json);
  return const JsonEncoder.withIndent('  ').convert(json);
}

/// A `com.forma.mix` slot value: the #603018 midpoint of `acme.brand.500` and
/// `acme.brand.700` at t=0.5. [a] overrides the first operand.
Map<String, Object?> _mix({String a = '{acme.brand.500}'}) => <String, Object?>{
  r'$value': <String, Object?>{
    'colorSpace': 'srgb',
    'components': <double>[
      0.3764705882352941,
      0.18823529411764706,
      0.09411764705882353,
    ],
    'hex': '#603018',
  },
  r'$extensions': <String, Object?>{
    'com.forma.mix': <String, Object?>{
      'a': a,
      'b': '{acme.brand.700}',
      't': 0.5,
    },
  },
};

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('forma_tokens_test_'));
  tearDown(() => root.deleteSync(recursive: true));

  String contentOf(PipelineResult r, String path) =>
      r.files.firstWhere((f) => f.path == path).contents;

  PipelineResult runFixture(_Fixture f) {
    f.materialise(root);
    return TokenPipeline(root: root.path).run();
  }

  group('a passing build', () {
    test('emits the v4 holders and contract classes, and is '
        'deterministic', () {
      final result = runFixture(_Fixture());

      expect(result.orphans, isEmpty);

      final colors = contentOf(
        result,
        'packages/brands/acme/lib/acme_colors.g.dart',
      );
      expect(colors, contains('static const Color white = Color(0xFFFFFFFF);'));
      expect(colors, contains('static const Color onBrand = white;'));
      expect(
        colors,
        contains('static const Color brandBlueLegacy = Color(0xFF0000FF);'),
      );
      expect(colors, contains('static const Color scrim = Color(0x80000000);'));

      // The v4 FormaColors holder: grouped, with the mix carrying a `!` for the
      // required brand.hover field.
      final v4 = contentOf(
        result,
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      expect(v4, contains('static final FormaColors light = FormaColors('));
      expect(v4, contains('bg: const FormaBgColors('));
      expect(v4, contains('base: AcmeColors.brand500,'));
      expect(
        v4,
        contains(
          'hover: Color.lerp(AcmeColors.brand500, AcmeColors.brand700, 0.5)!,',
        ),
      );

      // No legacy FormaThemeExtension holder is generated any more.
      expect(
        result.files.any((f) => f.path.contains('legacy_colors')),
        isFalse,
      );

      // The slot $description is emitted as a // comment in the v4 holder.
      expect(v4, contains('// Midpoint hover.'));

      // The applied com.forma.dartName override is reported.
      expect(
        result.overrides.map((o) => o.dartName),
        contains('brandBlueLegacy'),
      );

      // The v4 contract classes land in the foundation package: final classes
      // and a lerp factory, with no legacy `fromLegacy` bridge.
      final contract = contentOf(
        result,
        'packages/core/foundation/lib/src/theme/forma_colors.g.dart',
      );
      expect(contract, contains('final class FormaColors {'));
      expect(contract, contains('final class FormaBgColors {'));
      expect(contract, contains('final class FormaFeedbackTone {'));
      expect(contract, contains('factory lerp(FormaColors a, FormaColors b,'));
      expect(contract, isNot(contains('fromLegacy')));
      expect(contract, isNot(contains('FormaThemeExtension')));
      // The retired static-method lint ignore is gone.
      expect(
        contract,
        isNot(contains('prefer_constructors_over_static_methods')),
      );

      // Resolved JSON carries v4 tokens, the alpha primitive and the mix.
      final resolved = contentOf(result, 'tokens/tokens.resolved.json');
      expect(resolved, contains('semantic.acme.light.bg.canvas'));
      expect(resolved, contains('semantic.acme.light.feedback.success.solid'));
      expect(resolved, contains('"hex": "#00000080"'));
      expect(resolved, contains('"alpha": 0.5019607843137255'));
      expect(resolved, contains('"mix"'));

      // Determinism.
      final again = TokenPipeline(root: root.path).run();
      for (final file in result.files) {
        expect(contentOf(again, file.path), file.contents);
      }
    });
  });

  group('typography', () {
    test('emits the FormaTypeScale contract class and the brand holder', () {
      final result = runFixture(_Fixture());
      final contract = contentOf(
        result,
        'packages/core/foundation/lib/src/theme/forma_type_scale.g.dart',
      );
      expect(contract, contains('final class FormaTypeScale {'));
      expect(contract, contains('factory lerp(FormaTypeScale a'));
      // The legacy bridge is gone in v4: no fromLegacy/toLegacy and no
      // reference to the deleted FormaTypographyExtension.
      expect(contract, isNot(contains('fromLegacy')));
      expect(contract, isNot(contains('toLegacy')));
      expect(contract, isNot(contains('FormaTypographyExtension')));

      final holder = contentOf(
        result,
        'packages/brands/acme/lib/acme_type_scale.g.dart',
      );
      expect(holder, contains('abstract final class AcmeTypeScale {'));
      expect(
        holder,
        contains('static const FormaTypeScale scale = FormaTypeScale('),
      );
      expect(holder, contains("fontFamily: 'packages/acme/Inter'"));
      // No `package:` argument (the import lines legitimately use it).
      expect(holder, isNot(contains("package: '")));
      expect(holder, contains("FontVariation('wght', 400)"));

      // Resolved JSON carries the typography tokens.
      final resolved = contentOf(result, 'tokens/tokens.resolved.json');
      expect(resolved, contains('typography.acme.bodyMd'));

      // Determinism: a second run reproduces the holder byte-for-byte.
      final again = TokenPipeline(root: root.path).run();
      expect(
        contentOf(again, 'packages/brands/acme/lib/acme_type_scale.g.dart'),
        holder,
      );
    });

    Map<String, Object?> typoDoc() =>
        jsonDecode(_typographyJson()) as Map<String, Object?>;

    _Fixture withTypography(Map<String, Object?> doc) => _Fixture()
      ..files['tokens/brands/acme/typography.json'] =
          const JsonEncoder.withIndent('  ').convert(doc);

    test('a missing role fails, naming it', () {
      final doc = typoDoc();
      (doc['roles']! as Map<String, Object?>).remove('bodyMd');
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('bodyMd'), contains('undefined')),
          ),
        ),
      );
    });

    test('an unknown role fails', () {
      final doc = typoDoc();
      (doc['roles']! as Map<String, Object?>)['bogus'] = <String, Object?>{
        r'$value': <String, Object?>{
          'fontFamily': '{families.inter}',
          'fontSize': <String, Object?>{'value': 16, 'unit': 'px'},
          'fontWeight': 400,
        },
      };
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('bogus'), contains('unknown typography role')),
          ),
        ),
      );
    });

    test('a role referencing an undeclared family fails', () {
      final doc = typoDoc();
      ((doc['roles']! as Map<String, Object?>)['bodyMd']!
          as Map<String, Object?>)[r'$value'] = <String, Object?>{
        'fontFamily': '{families.ghost}',
        'fontSize': <String, Object?>{'value': 16, 'unit': 'px'},
        'fontWeight': 400,
      };
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('families.ghost'), contains('does not declare')),
          ),
        ),
      );
    });

    test('a family without com.forma.weightAxis emits no FontVariation', () {
      final doc = typoDoc();
      ((doc['families']! as Map<String, Object?>)['inter']!
              as Map<String, Object?>)
          .remove(r'$extensions');
      final holder = contentOf(
        runFixture(withTypography(doc)),
        'packages/brands/acme/lib/acme_type_scale.g.dart',
      );
      expect(holder, isNot(contains('FontVariation')));
      expect(holder, contains('fontWeight: FontWeight.w400'));
    });

    test('com.forma.lineHeightPx emits height = px / fontSize', () {
      final doc = typoDoc();
      (doc['roles']! as Map<String, Object?>)['bodyMd'] = <String, Object?>{
        r'$value': <String, Object?>{
          'fontFamily': '{families.inter}',
          'fontSize': <String, Object?>{'value': 10, 'unit': 'px'},
          'fontWeight': 400,
          'lineHeight': 2.0,
        },
        r'$extensions': <String, Object?>{'com.forma.lineHeightPx': 20},
      };
      final holder = contentOf(
        runFixture(withTypography(doc)),
        'packages/brands/acme/lib/acme_type_scale.g.dart',
      );
      expect(holder, contains('height: 20 / 10'));
    });

    test('a lineHeight that disagrees with lineHeightPx/fontSize fails', () {
      final doc = typoDoc();
      (doc['roles']! as Map<String, Object?>)['bodyMd'] = <String, Object?>{
        r'$value': <String, Object?>{
          'fontFamily': '{families.inter}',
          'fontSize': <String, Object?>{'value': 10, 'unit': 'px'},
          'fontWeight': 400,
          'lineHeight': 1.9, // wrong: 20 / 10 = 2.0
        },
        r'$extensions': <String, Object?>{'com.forma.lineHeightPx': 20},
      };
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('lineHeight'), contains('2')),
          ),
        ),
      );
    });

    test('a non-bool com.forma.weightAxis is rejected', () {
      final doc = typoDoc();
      ((doc['families']! as Map<String, Object?>)['inter']!
          as Map<String, Object?>)[r'$extensions'] = <String, Object?>{
        'com.forma.weightAxis': 'yes',
      };
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('com.forma.weightAxis'),
          ),
        ),
      );
    });

    test('a non-bool com.forma.packageScoped is rejected', () {
      final doc = typoDoc();
      ((doc['families']! as Map<String, Object?>)['inter']!
          as Map<String, Object?>)[r'$extensions'] = <String, Object?>{
        'com.forma.packageScoped': 'yes',
      };
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('com.forma.packageScoped'),
          ),
        ),
      );
    });
  });

  group('v4 validation', () {
    test('a mode missing a v4 token fails, naming the token', () {
      // Author a mode without bg.subtle.
      final full = jsonDecode(_modeJson()) as Map<String, Object?>;
      (full['bg']! as Map<String, Object?>).remove('subtle');
      final f = _Fixture()
        ..files[_modePath] = const JsonEncoder.withIndent('  ').convert(full);
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('bg.subtle'), contains('empty')),
          ),
        ),
      );
    });

    test('a mode with an unknown v4 token fails', () {
      final full = jsonDecode(_modeJson()) as Map<String, Object?>;
      (full['bg']! as Map<String, Object?>)['bogus'] = <String, Object?>{
        r'$value': '{acme.white}',
      };
      final f = _Fixture()
        ..files[_modePath] = const JsonEncoder.withIndent('  ').convert(full);
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('bg.bogus'), contains('unknown')),
          ),
        ),
      );
    });
  });

  group('item 1 — waivers cannot mask a regression', () {
    test('a waiver on a pair that now passes is a stale-waiver error', () {
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          extensions: <String, Object?>{
            'com.forma.contrast-waivers': <Object?>[
              <String, Object?>{
                'pair': 'text.primary-on-bg.canvas',
                'ratio': 1.04,
                'reason': 'stale',
              },
            ],
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('stale'), contains('now passes')),
          ),
        ),
      );
    });

    test('a waiver without a ratio is rejected', () {
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          extensions: <String, Object?>{
            'com.forma.contrast-waivers': <Object?>[
              <String, Object?>{
                'pair': 'text.primary-on-bg.canvas',
                'reason': 'no ratio',
              },
            ],
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('ratio'),
          ),
        ),
      );
    });
  });

  group('item 2 — a mix slot has one source of truth', () {
    test(r'fails when the written $value disagrees with lerp(a, b, t)', () {
      // brand.700 is now black, so the midpoint shifts, but brand.hover still
      // declares #603018.
      final f = _Fixture()
        ..files[_primitivesPath] = r'''
{
  "$type": "color",
  "white": {
    "$value": { "colorSpace": "srgb", "components": [1, 1, 1], "hex": "#FFFFFF" }
  },
  "black": {
    "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
  },
  "brand": {
    "500": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.5019607843137255, 0.25098039215686274, 0.12549019607843137],
        "hex": "#804020"
      }
    },
    "700": {
      "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
    }
  },
  "onBrand": { "$value": "{acme.white}" }
}
''';
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('#603018'), contains('computes')),
          ),
        ),
      );
    });

    test('fails when a mix operand does not exist', () {
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'brand.hover': <String, Object?>{
              r'$value': <String, Object?>{
                'colorSpace': 'srgb',
                'components': <double>[
                  0.3764705882352941,
                  0.18823529411764706,
                  0.09411764705882353,
                ],
                'hex': '#603018',
              },
              r'$extensions': <String, Object?>{
                'com.forma.mix': <String, Object?>{
                  'a': '{acme.brand.500}',
                  'b': '{acme.brand.999}',
                  't': 0.5,
                },
              },
            },
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('brand.999'), contains('does not exist')),
          ),
        ),
      );
    });
  });

  group('item 3 — contrast cannot pass spuriously', () {
    test('a translucent background is rejected', () {
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'bg.canvas': <String, Object?>{r'$value': '{acme.scrim}'},
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('translucent'),
          ),
        ),
      );
    });
  });

  group('item 4 — orphans and missing manifests', () {
    test('a brand directory without a manifest fails', () {
      _Fixture().materialise(root);
      Directory(p.join(root.path, 'tokens', 'brands', 'ghost'))
          .createSync(recursive: true);
      expect(
        () => TokenPipeline(root: root.path).run(),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('ghost'), contains('manifest')),
          ),
        ),
      );
    });

    test('a stray generated file under packages/ is reported as an orphan', () {
      _Fixture().materialise(root);
      File(p.join(root.path, 'packages', 'brands', 'acme', 'lib', 'old.g.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          '// GENERATED by tools/forma_tokens — do not edit by hand.\n',
        );
      final result = TokenPipeline(root: root.path).run();
      expect(result.orphans, contains('packages/brands/acme/lib/old.g.dart'));
    });

    test('.dart_tool is skipped when scanning for orphans', () {
      _Fixture().materialise(root);
      File(
          p.join(
            root.path,
            'packages',
            'brands',
            'acme',
            '.dart_tool',
            'x.g.dart',
          ),
        )
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('// GENERATED by tools/forma_tokens\n');
      final result = TokenPipeline(root: root.path).run();
      expect(result.orphans, isEmpty);
    });
  });

  group('check staleness', () {
    List<String> staleAgainstDisk(PipelineResult r) {
      final stale = <String>[];
      for (final file in r.files) {
        final onDisk = File(p.join(root.path, file.path));
        if (!onDisk.existsSync()) {
          stale.add('${file.path} (missing)');
          continue;
        }
        final text = onDisk
            .readAsStringSync()
            .replaceAll('\r\n', '\n')
            .replaceAll('\r', '\n');
        if (text != file.contents) stale.add('${file.path} (out of date)');
      }
      return stale;
    }

    test('a clean tree is not stale; a hand-edit is reported stale', () {
      final result = runFixture(_Fixture());
      for (final file in result.files) {
        File(p.join(root.path, file.path))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(file.contents);
      }
      expect(staleAgainstDisk(TokenPipeline(root: root.path).run()), isEmpty);

      File(p.join(root.path, 'packages/brands/acme/lib/acme_colors.g.dart'))
          .writeAsStringSync('// tampered\n');

      final stale = staleAgainstDisk(TokenPipeline(root: root.path).run());
      expect(stale, <String>[
        'packages/brands/acme/lib/acme_colors.g.dart (out of date)',
      ]);
    });

    test('a working tree with CRLF line endings is not stale', () {
      final result = runFixture(_Fixture());
      for (final file in result.files) {
        File(p.join(root.path, file.path))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(file.contents.replaceAll('\n', '\r\n'));
      }
      expect(staleAgainstDisk(TokenPipeline(root: root.path).run()), isEmpty);
    });
  });

  group('item 5 — aliases', () {
    test('an alias that crosses brands is rejected', () {
      final f = _Fixture()
        ..files[_primitivesPath] = r'''
{
  "$type": "color",
  "white": {
    "$value": { "colorSpace": "srgb", "components": [1, 1, 1], "hex": "#FFFFFF" }
  },
  "black": {
    "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
  },
  "brand": {
    "500": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.5019607843137255, 0.25098039215686274, 0.12549019607843137],
        "hex": "#804020"
      }
    },
    "700": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.25098039215686274, 0.12549019607843137, 0.06274509803921569],
        "hex": "#402010"
      }
    }
  },
  "onBrand": { "$value": "{other.white}" }
}
''';
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('crosses namespaces'),
          ),
        ),
      );
    });

    test('a semantic slot aliasing a non-colour token fails', () {
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'bg.canvas': <String, Object?>{r'$value': '{scale.xs}'},
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('colour'),
          ),
        ),
      );
    });
  });

  group('unsupported DTCG features fail loudly', () {
    test(r'$root group tokens are rejected', () {
      final f = _Fixture()
        ..files[_primitivesPath] = r'''
{
  "$type": "color",
  "white": {
    "$value": { "colorSpace": "srgb", "components": [1, 1, 1], "hex": "#FFFFFF" }
  },
  "black": {
    "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
  },
  "grp": {
    "$root": {
      "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
    }
  }
}
''';
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains(r'$root'),
          ),
        ),
      );
    });

    test(r'$ref references are rejected', () {
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'bg.canvas': <String, Object?>{
              r'$value': <String, Object?>{r'$ref': '#/white'},
            },
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains(r'$ref'),
          ),
        ),
      );
    });
  });

  group('cross-brand guards and orphans', () {
    const otherManifest = '''
{
  "brand": "other",
  "package": "packages/brands/other",
  "packageName": "other",
  "primitives": {
    "source": "primitives.json",
    "root": "other",
    "class": "OtherColors",
    "target": "lib/other_colors",
    "classModifier": "abstract final class"
  },
  "semantics": {
    "class": "OtherSemanticColors",
    "target": "lib/other_semantic_colors",
    "classModifier": "abstract final class",
    "modes": [
      { "name": "light", "member": "light", "source": "modes/light.json" }
    ]
  },
  "typography": {
    "class": "OtherTypeScale",
    "target": "lib/other_type_scale",
    "source": "typography.json",
    "classModifier": "abstract final class"
  },
  "shape": {
    "class": "OtherShape",
    "target": "lib/other_shape",
    "source": "shape.json",
    "classModifier": "abstract final class"
  },
  "effects": {
    "class": "OtherEffects",
    "target": "lib/other_effects",
    "classModifier": "abstract final class"
  },
  "components": {
    "class": "OtherComponents",
    "target": "lib/other_components",
    "classModifier": "abstract final class"
  }
}
''';
    const otherPrimitives = r'''
{
  "$type": "color",
  "white": {
    "$value": { "colorSpace": "srgb", "components": [1, 1, 1], "hex": "#FFFFFF" }
  },
  "black": {
    "$value": { "colorSpace": "srgb", "components": [0, 0, 0], "hex": "#000000" }
  },
  "brand": {
    "500": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.5019607843137255, 0.25098039215686274, 0.12549019607843137],
        "hex": "#804020"
      }
    },
    "700": {
      "$value": {
        "colorSpace": "srgb",
        "components": [0.25098039215686274, 0.12549019607843137, 0.06274509803921569],
        "hex": "#402010"
      }
    }
  }
}
''';

    _Fixture twoBrands() => _Fixture()
      ..files['tokens/brands/other/manifest.json'] = otherManifest
      ..files['tokens/brands/other/primitives.json'] = otherPrimitives
      ..files['tokens/brands/other/modes/light.json'] = _modeJson()
      ..files['tokens/brands/other/typography.json'] = _typographyJson()
      ..files['tokens/brands/other/shape.json'] = _shapeJson()
      ..files['packages/brands/other/pubspec.yaml'] = brandPubspec(<String>[
        'Inter',
      ])
      ..files['packages/brands/other/fonts/Inter.ttf'] = _fontStub;

    test('a semantic slot aliasing another brand is rejected', () {
      final f = twoBrands()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'bg.canvas': <String, Object?>{r'$value': '{other.white}'},
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('crosses into brand'), contains('other')),
          ),
        ),
      );
    });

    test('a mix operand aliasing another brand is rejected', () {
      final f = twoBrands()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'brand.hover': <String, Object?>{
              r'$value': <String, Object?>{
                'colorSpace': 'srgb',
                'components': <double>[
                  0.3764705882352941,
                  0.18823529411764706,
                  0.09411764705882353,
                ],
                'hex': '#603018',
              },
              r'$extensions': <String, Object?>{
                'com.forma.mix': <String, Object?>{
                  'a': '{other.white}',
                  'b': '{acme.brand.700}',
                  't': 0.5,
                },
              },
            },
          },
        );
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('crosses into brand'),
          ),
        ),
      );
    });

    test('a brand effects slot aliasing another brand is rejected', () {
      final f = twoBrands()
        ..files['tokens/brands/acme/effects.json'] = _effectsJson((json) {
          // Point acme's `fast` duration at an `other`-brand token: a brand may
          // alias only its own and core tokens, never another brand's.
          final durations =
              (json['motion']! as Map<String, Object?>)['durations']!
                  as Map<String, Object?>;
          durations['fast'] = <String, Object?>{r'$value': '{other.brand.500}'};
        });
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('crosses into brand'), contains('other')),
          ),
        ),
      );
    });

    test('a brand components slot aliasing another brand is rejected', () {
      final f = twoBrands()
        ..files['tokens/brands/acme/components.json'] = _componentsJson((json) {
          // Point acme's badge.labelWeight at an `other`-brand token: a brand
          // may alias only its own and core tokens, never another brand's.
          (json['badge']!
              as Map<String, Object?>)['labelWeight'] = <String, Object?>{
            r'$type': 'fontWeight',
            r'$value': '{other.brand.500}',
          };
        });
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('crosses into brand'), contains('other')),
          ),
        ),
      );
    });

    test('deleting a brand surfaces its generated files as orphans', () {
      final result = runFixture(_Fixture());
      for (final file in result.files) {
        File(p.join(root.path, file.path))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(file.contents);
      }
      Directory(p.join(root.path, 'tokens', 'brands', 'acme'))
          .deleteSync(recursive: true);

      final again = TokenPipeline(root: root.path).run();
      expect(
        again.orphans,
        containsAll(<String>[
          'packages/brands/acme/lib/acme_colors.g.dart',
          'packages/brands/acme/lib/acme_semantic_colors.g.dart',
        ]),
      );
    });
  });

  group('const-ness is per v4 holder / group / tone', () {
    test('a mix on a v4-only token keeps the unmixed groups const', () {
      final result = runFixture(
        _Fixture()
          ..files[_modePath] = _modeJson(
            leaves: <String, Object?>{
              'brand.hover': <String, Object?>{r'$value': '{acme.brand.700}'},
              'border.focus': _mix(),
            },
          ),
      );
      final v4 = contentOf(
        result,
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      // The v4 holder carries the mix, so it is final; the border group is
      // non-const (focus is a lerp) while bg stays const.
      expect(v4, contains('static final FormaColors light ='));
      expect(v4, contains('border: FormaBorderColors('));
      expect(v4, contains('focus: Color.lerp('));
      expect(v4, contains('bg: const FormaBgColors('));
    });

    test('a mix on a mapped token makes the v4 holder final', () {
      // Baseline: brand.hover mixes.
      final result = runFixture(_Fixture());
      final v4 = contentOf(
        result,
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      expect(v4, contains('static final FormaColors light ='));
      expect(v4, contains('brand: FormaBrandColors('));
    });

    test('a mix inside one feedback tone marks the other tones const', () {
      final result = runFixture(
        _Fixture()
          ..files[_modePath] = _modeJson(
            leaves: <String, Object?>{
              'brand.hover': <String, Object?>{r'$value': '{acme.brand.700}'},
              'feedback.danger.solid': _mix(),
            },
          ),
      );
      final v4 = contentOf(
        result,
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      // The feedback group is non-const; the mix tone is a bare constructor…
      expect(v4, contains('feedback: FormaFeedbackColors('));
      expect(v4, contains('danger: FormaFeedbackTone('));
      expect(v4, contains('solid: Color.lerp('));
      // …but the sibling tones stay const.
      expect(v4, contains('success: const FormaFeedbackTone('));
    });
  });

  group('item 4 — mix validation (ported to the v4 fixture)', () {
    Matcher mixThrows(Object matcher) =>
        throwsA(isA<TokenError>().having((e) => e.message, 'message', matcher));

    _Fixture withBrandHover(Object? mixExtension) => _Fixture()
      ..files[_modePath] = _modeJson(
        leaves: <String, Object?>{
          'brand.hover': <String, Object?>{
            r'$value': <String, Object?>{
              'colorSpace': 'srgb',
              'components': <double>[
                0.3764705882352941,
                0.18823529411764706,
                0.09411764705882353,
              ],
              'hex': '#603018',
            },
            r'$extensions': <String, Object?>{'com.forma.mix': mixExtension},
          },
        },
      );

    test('a mix that is not an object is rejected', () {
      expect(
        () => runFixture(withBrandHover(5)),
        mixThrows(contains('com.forma.mix')),
      );
    });

    test('a missing t is rejected (no silent 0.5)', () {
      expect(
        () => runFixture(
          withBrandHover(<String, Object?>{
            'a': '{acme.white}',
            'b': '{acme.black}',
          }),
        ),
        mixThrows(contains('t')),
      );
    });

    test('a string t is rejected (no type-cast crash)', () {
      expect(
        () => runFixture(
          withBrandHover(<String, Object?>{
            'a': '{acme.white}',
            'b': '{acme.black}',
            't': '0.5',
          }),
        ),
        mixThrows(contains('t')),
      );
    });

    test('a t outside 0..1 is rejected', () {
      expect(
        () => runFixture(
          withBrandHover(<String, Object?>{
            'a': '{acme.white}',
            'b': '{acme.black}',
            't': 1.5,
          }),
        ),
        mixThrows(allOf(contains('t'), contains('0..1'))),
      );
    });

    test('a mix with t other than 0.5 computes the right colour', () {
      // t=0.25 between #804020 and #402010 => #70381C.
      final f = _Fixture()
        ..files[_modePath] = _modeJson(
          leaves: <String, Object?>{
            'brand.hover': <String, Object?>{
              r'$value': <String, Object?>{
                'colorSpace': 'srgb',
                'components': <double>[
                  0.4392156862745098,
                  0.2196078431372549,
                  0.10980392156862745,
                ],
                'hex': '#70381C',
              },
              r'$extensions': <String, Object?>{
                'com.forma.mix': <String, Object?>{
                  'a': '{acme.brand.500}',
                  'b': '{acme.brand.700}',
                  't': 0.25,
                },
              },
            },
          },
        );
      final v4 = contentOf(
        runFixture(f),
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      expect(
        v4,
        contains('Color.lerp(AcmeColors.brand500, AcmeColors.brand700, 0.25)'),
      );
    });
  });

  group('orphan scan (ported)', () {
    test('the marker is matched only on the first line', () {
      _Fixture().materialise(root);
      File(p.join(root.path, 'packages', 'quote_test.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          '// A test asserting the header text.\n'
          "const header = 'GENERATED by tools/forma_tokens';\n",
        );
      final result = TokenPipeline(root: root.path).run();
      expect(result.orphans, isNot(contains('packages/quote_test.dart')));
    });

    test('a non-UTF-8 .json is skipped, not a crash', () {
      _Fixture().materialise(root);
      File(p.join(root.path, 'packages', 'bad.json'))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(<int>[0xFF, 0xFE, 0x00, 0x80, 0x81]);
      late PipelineResult result;
      expect(
        () => result = TokenPipeline(root: root.path).run(),
        returnsNormally,
      );
      expect(result.orphans, isNot(contains('packages/bad.json')));
    });

    test('a symlink to a generated file is not followed', () {
      _Fixture().materialise(root);
      final target = File(p.join(root.path, 'outside', 'gen.g.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          '// GENERATED by tools/forma_tokens — do not edit by hand.\n',
        );
      Directory(p.join(root.path, 'packages')).createSync(recursive: true);
      Link(p.join(root.path, 'packages', 'link.g.dart'))
          .createSync(target.path);
      final result = TokenPipeline(root: root.path).run();
      expect(result.orphans, isNot(contains('packages/link.g.dart')));
    });
  });

  group('item 2/3 — contract validation', () {
    Matcher cThrows(Object m) =>
        throwsA(isA<TokenError>().having((e) => e.message, 'message', m));

    _Fixture withContract(String json) =>
        _Fixture()..files['tokens/contract/forma_contract.json'] = json;

    Map<String, Object?> groupOf(Map<String, Object?> j, String field) =>
        (j['groups']! as List).cast<Map<String, Object?>>().firstWhere(
          (g) => g['field'] == field,
        );

    test('a duplicate token name in a group is rejected', () {
      final f = withContract(
        _contractWith((j) {
          (groupOf(j, 'bg')['tokens']! as List).add(<String, Object?>{
            'name': 'canvas',
            'description': 'dup',
          });
        }),
      );
      expect(
        () => runFixture(f),
        cThrows(allOf(contains('duplicate'), contains('canvas'))),
      );
    });

    test('a non-string token name is rejected (no TypeError)', () {
      final f = withContract(
        _contractWith((j) {
          (groupOf(j, 'bg')['tokens']! as List)
                  .cast<Map<String, Object?>>()
                  .first['name'] =
              5;
        }),
      );
      expect(() => runFixture(f), cThrows(contains('must be a string')));
    });

    test('a token named default is rejected with a clear error', () {
      final f = withContract(
        _contractWith((j) {
          (groupOf(j, 'bg')['tokens']! as List)
                  .cast<Map<String, Object?>>()
                  .first['name'] =
              'default';
        }),
      );
      expect(
        () => runFixture(f),
        cThrows(allOf(contains('default'), contains('reserved'))),
      );
    });

    test('a duplicate contrast pair id is rejected', () {
      final f = withContract(
        _contractWith((j) {
          final contrast = j['contrast']! as List;
          contrast.add(Map<String, Object?>.from(contrast.first as Map));
        }),
      );
      expect(
        () => runFixture(f),
        cThrows(contains('duplicate contrast pair id')),
      );
    });

    test('a contrast-waiver extension nested in a group is rejected', () {
      final full = jsonDecode(_modeJson()) as Map<String, Object?>;
      (full['bg']! as Map<String, Object?>)[r'$extensions'] = <String, Object?>{
        'com.forma.contrast-waivers': <Object?>[],
      };
      final f = _Fixture()
        ..files[_modePath] = const JsonEncoder.withIndent('  ').convert(full);
      expect(
        () => runFixture(f),
        cThrows(contains('may only appear at the mode document root')),
      );
    });
  });

  group('font bundling + extension placement (items 4 & 5)', () {
    Map<String, Object?> typoDoc() =>
        jsonDecode(_typographyJson()) as Map<String, Object?>;

    _Fixture withTypography(Map<String, Object?> doc) => _Fixture()
      ..files['tokens/brands/acme/typography.json'] =
          const JsonEncoder.withIndent('  ').convert(doc);

    Matcher tokenError(Matcher message) =>
        throwsA(isA<TokenError>().having((e) => e.message, 'message', message));

    // --- item 8: a non-font token, a duplicate role, a non-number height ---

    test('a non-font/non-typography token in typography.json is rejected', () {
      final doc = typoDoc();
      (doc['families']! as Map<String, Object?>)['bogus'] = <String, Object?>{
        r'$type': 'color',
        r'$value': <String, Object?>{
          'colorSpace': 'srgb',
          'components': <double>[0, 0, 0],
          'hex': '#000000',
        },
      };
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(contains('may only hold fontFamily and typography tokens')),
      );
    });

    test('a duplicate role is rejected, naming it', () {
      final doc = typoDoc();
      // A second group whose child reuses an existing role name.
      doc['more'] = <String, Object?>{
        r'$type': 'typography',
        'bodyMd': <String, Object?>{
          r'$value': <String, Object?>{
            'fontFamily': '{families.inter}',
            'fontSize': <String, Object?>{'value': 14, 'unit': 'px'},
            'fontWeight': 400,
          },
        },
      };
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(
          allOf(contains('duplicate typography role'), contains('bodyMd')),
        ),
      );
    });

    test('a non-number com.forma.lineHeightPx is rejected', () {
      final doc = typoDoc();
      (doc['roles']! as Map<String, Object?>)['bodyMd'] = <String, Object?>{
        r'$value': <String, Object?>{
          'fontFamily': '{families.inter}',
          'fontSize': <String, Object?>{'value': 14, 'unit': 'px'},
          'fontWeight': 400,
        },
        r'$extensions': <String, Object?>{'com.forma.lineHeightPx': 'tall'},
      };
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(contains('com.forma.lineHeightPx')),
      );
    });

    test('a negative com.forma.lineHeightPx is rejected as non-positive', () {
      final doc = typoDoc();
      (doc['roles']! as Map<String, Object?>)['bodyMd'] = <String, Object?>{
        r'$value': <String, Object?>{
          'fontFamily': '{families.inter}',
          'fontSize': <String, Object?>{'value': 10, 'unit': 'px'},
          'fontWeight': 400,
          'lineHeight': 2.0,
        },
        r'$extensions': <String, Object?>{'com.forma.lineHeightPx': -20},
      };
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(
          allOf(contains('positive'), contains('com.forma.lineHeightPx')),
        ),
      );
    });

    // --- item 5: misplaced / misspelt extensions ---

    test(
      'a misspelt com.forma.lineHeightPX on a role is rejected as unknown',
      () {
        final doc = typoDoc();
        ((doc['roles']! as Map<String, Object?>)['bodyMd']!
            as Map<String, Object?>)[r'$extensions'] = <String, Object?>{
          'com.forma.lineHeightPX': 20,
        };
        expect(
          () => runFixture(withTypography(doc)),
          tokenError(
            allOf(contains('unknown extension'), contains('lineHeightPX')),
          ),
        );
      },
    );

    test(
      'com.forma.weightAxis on a role token has no effect and is rejected',
      () {
        final doc = typoDoc();
        ((doc['roles']! as Map<String, Object?>)['bodyMd']!
            as Map<String, Object?>)[r'$extensions'] = <String, Object?>{
          'com.forma.weightAxis': true,
        };
        expect(
          () => runFixture(withTypography(doc)),
          tokenError(
            allOf(contains('no effect'), contains('com.forma.weightAxis')),
          ),
        );
      },
    );

    test('com.forma.weightAxis on the families group is rejected', () {
      final doc = typoDoc();
      (doc['families']! as Map<String, Object?>)[r'$extensions'] =
          <String, Object?>{'com.forma.weightAxis': true};
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(contains('com.forma.weightAxis')),
      );
    });

    test(
      'com.forma.packageScoped on a role token has no effect and is rejected',
      () {
        final doc = typoDoc();
        ((doc['roles']! as Map<String, Object?>)['bodyMd']!
            as Map<String, Object?>)[r'$extensions'] = <String, Object?>{
          'com.forma.packageScoped': true,
        };
        expect(
          () => runFixture(withTypography(doc)),
          tokenError(
            allOf(contains('no effect'), contains('com.forma.packageScoped')),
          ),
        );
      },
    );

    test('com.forma.packageScoped on the families group is rejected', () {
      final doc = typoDoc();
      (doc['families']! as Map<String, Object?>)[r'$extensions'] =
          <String, Object?>{'com.forma.packageScoped': true};
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(contains('com.forma.packageScoped')),
      );
    });

    test('an error does not leak the internal mount sentinel', () {
      final doc = typoDoc();
      // An unknown typography property forces a parse-time TokenError whose
      // path would otherwise read `__typography__.roles.bodyMd`.
      ((doc['roles']! as Map<String, Object?>)['bodyMd']!
          as Map<String, Object?>)[r'$value'] = <String, Object?>{
        'fontFamily': '{families.inter}',
        'fontSize': <String, Object?>{'value': 14, 'unit': 'px'},
        'fontWeight': 400,
        'bogusProp': 1,
      };
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>()
              .having((e) => e.toString(), 'toString', contains('roles.bodyMd'))
              .having(
                (e) => e.toString(),
                'toString',
                isNot(contains('__typography__')),
              ),
        ),
      );
    });

    // --- item 4: font bundling ---

    test('a family not declared in the brand pubspec is rejected, naming the '
        'token and pubspec', () {
      // The pubspec declares only "Inter"; point the family token at a name
      // the pubspec does not list.
      final doc = typoDoc();
      ((doc['families']! as Map<String, Object?>)['inter']!
              as Map<String, Object?>)[r'$value'] =
          'Helvetica';
      expect(
        () => runFixture(withTypography(doc)),
        throwsA(
          isA<TokenError>()
              .having((e) => e.message, 'message', contains('Helvetica'))
              .having(
                (e) => e.message,
                'message',
                contains('not declared under'),
              )
              .having((e) => e.file, 'file', contains('typography.json'))
              .having((e) => e.path, 'path', contains('families.inter')),
        ),
      );
    });

    test('a declared family whose asset is missing on disk is rejected', () {
      // Declare Inter in the pubspec but do not materialise fonts/Inter.ttf.
      final f = _Fixture()
        ..files.remove('packages/brands/acme/fonts/Inter.ttf');
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>()
              .having((e) => e.message, 'message', contains('does not exist'))
              .having((e) => e.message, 'message', contains('Inter.ttf'))
              .having((e) => e.path, 'path', contains('families.inter')),
        ),
      );
    });

    test('a family declared with an empty fonts asset list is rejected', () {
      // Inter is declared under flutter: fonts: but carries no `fonts:` assets.
      final f = _Fixture()
        ..files['packages/brands/acme/pubspec.yaml'] =
            'name: acme\n\nflutter:\n  fonts:\n    - family: Inter\n';
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>()
              .having((e) => e.message, 'message', contains('lists no'))
              .having((e) => e.message, 'message', contains('Inter'))
              .having((e) => e.path, 'path', contains('families.inter')),
        ),
      );
    });

    test('an empty family name is rejected', () {
      final doc = typoDoc();
      ((doc['families']! as Map<String, Object?>)['inter']!
              as Map<String, Object?>)[r'$value'] =
          '   ';
      expect(
        () => runFixture(withTypography(doc)),
        tokenError(contains('font family name is empty')),
      );
    });

    test("a family with an apostrophe (O'Neil Sans) escapes to valid Dart", () {
      final doc = typoDoc();
      ((doc['families']! as Map<String, Object?>)['inter']!
              as Map<String, Object?>)[r'$value'] =
          "O'Neil Sans";
      final f = withTypography(doc)
        ..files['packages/brands/acme/pubspec.yaml'] = brandPubspec(<String>[
          "O'Neil Sans",
        ])
        ..files["packages/brands/acme/fonts/O'NeilSans.ttf"] = _fontStub;
      final holder = contentOf(
        runFixture(f),
        'packages/brands/acme/lib/acme_type_scale.g.dart',
      );
      // Escaped apostrophe, resolved package family, and it survived dart_style
      // formatting (which would have thrown on invalid Dart).
      expect(holder, contains(r"fontFamily: 'packages/acme/O\'Neil Sans'"));
    });
  });

  group('manifest typing (item 5)', () {
    test('a non-string "class" under typography is a TokenError, not a '
        'TypeError', () {
      final manifest = jsonDecode(_brandManifest) as Map<String, Object?>;
      (manifest['typography']! as Map<String, Object?>)['class'] = 5;
      final f = _Fixture()
        ..files['tokens/brands/acme/manifest.json'] =
            const JsonEncoder.withIndent('  ').convert(manifest);
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('typography'), contains('class')),
          ),
        ),
      );
    });
  });

  group('shape & density', () {
    Map<String, Object?> radii(Map<String, Object?> json) =>
        json['radii']! as Map<String, Object?>;
    Map<String, Object?> density(Map<String, Object?> json) =>
        json['density']! as Map<String, Object?>;

    void expectShapeError(
      void Function(Map<String, Object?> json) mutate,
      Matcher messageMatcher,
    ) {
      final f = _Fixture()
        ..files['tokens/brands/acme/shape.json'] = _shapeJson(mutate);
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having((e) => e.message, 'message', messageMatcher),
        ),
      );
    }

    test('emits the foundation contract file and the per-brand holder', () {
      final r = runFixture(_Fixture());
      final contract = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_shape.g.dart',
      );
      expect(contract, contains('final class FormaShape'));
      expect(contract, contains('final class FormaDensity'));
      expect(contract, contains('enum FormaDensityMode'));

      final holder = contentOf(r, 'packages/brands/acme/lib/acme_shape.g.dart');
      expect(holder, contains('abstract final class AcmeShape'));
      // The aliased radius resolves to the core scale reference.
      expect(holder, contains('input: FormaScale.xs'));
      // A literal radius is emitted as a bare number.
      expect(holder, contains('chip: 999'));
      expect(holder, contains('mode: FormaDensityMode.comfortable'));
      expect(holder, contains('fullWidthButtons: true'));
    });

    test('rejects a missing radius', () {
      expectShapeError(
        (json) => radii(json).remove('button'),
        allOf(contains('shape radius'), contains('button')),
      );
    });

    test('rejects an unknown radius', () {
      expectShapeError(
        (json) => radii(json)['wiggle'] = <String, Object?>{
          r'$value': <String, Object?>{'value': 4, 'unit': 'px'},
        },
        allOf(contains('unknown shape radius'), contains('wiggle')),
      );
    });

    test('rejects an unknown density slot', () {
      expectShapeError(
        (json) => density(json)['blah'] = <String, Object?>{
          r'$value': <String, Object?>{'value': 4, 'unit': 'px'},
        },
        allOf(contains('unknown density slot'), contains('blah')),
      );
    });

    test('rejects a non-px unit', () {
      expectShapeError(
        (json) => radii(json)['button'] = <String, Object?>{
          r'$value': <String, Object?>{'value': 8, 'unit': 'rem'},
        },
        contains('px'),
      );
    });

    test('rejects a negative size', () {
      expectShapeError(
        (json) => density(json)['buttonHeight'] = <String, Object?>{
          r'$value': <String, Object?>{'value': -1, 'unit': 'px'},
        },
        contains('must not be negative'),
      );
    });

    test('rejects an invalid density mode', () {
      expectShapeError(
        (json) => density(json)['mode'] = 'weird',
        allOf(contains('invalid density mode'), contains('weird')),
      );
    });

    test('rejects a non-bool fullWidthButtons flag', () {
      expectShapeError(
        (json) => density(json)['fullWidthButtons'] = 'yes',
        allOf(contains('fullWidthButtons'), contains('boolean')),
      );
    });

    test('rejects a missing density mode', () {
      expectShapeError(
        (json) => density(json).remove('mode'),
        allOf(contains('missing'), contains('mode')),
      );
    });

    test('rejects an unknown com.forma.* extension in shape.json', () {
      expectShapeError(
        (json) =>
            (radii(json)['button']! as Map<String, Object?>)[r'$extensions'] =
                <String, Object?>{'com.forma.wat': true},
        allOf(contains('unknown extension'), contains('com.forma.wat')),
      );
    });

    test(r'rejects a non-dimension $type on the radii group', () {
      expectShapeError(
        (json) => radii(json)[r'$type'] = 'color',
        allOf(contains(r'$type'), contains('must be a dimension')),
      );
    });

    test(r'rejects a non-dimension $type overriding a slot', () {
      expectShapeError(
        (json) => (radii(json)['button']! as Map<String, Object?>)[r'$type'] =
            'color',
        allOf(contains('button'), contains('must be a dimension')),
      );
    });

    test('rejects an alias resolving to a non-dimension token', () {
      expectShapeError(
        (json) => radii(json)['button'] = <String, Object?>{
          r'$value': '{acme.white}',
        },
        contains('must resolve to a dimension'),
      );
    });

    test('rejects a zero control size (> 0 required)', () {
      expectShapeError(
        (json) => density(json)['buttonHeight'] = <String, Object?>{
          r'$value': <String, Object?>{'value': 0, 'unit': 'px'},
        },
        contains('must be greater than zero'),
      );
    });

    test('allows a zero radius (a square corner)', () {
      final f = _Fixture()
        ..files['tokens/brands/acme/shape.json'] = _shapeJson(
          (json) => radii(json)['button'] = <String, Object?>{
            r'$value': <String, Object?>{'value': 0, 'unit': 'px'},
          },
        );
      final r = runFixture(f);
      final holder = contentOf(r, 'packages/brands/acme/lib/acme_shape.g.dart');
      expect(holder, contains('button: 0'));
    });

    test('rejects a missing density size', () {
      expectShapeError(
        (json) => density(json).remove('buttonHeight'),
        allOf(contains('density size'), contains('buttonHeight')),
      );
    });

    test('rejects a missing fullWidthButtons', () {
      expectShapeError(
        (json) => density(json).remove('fullWidthButtons'),
        allOf(contains('missing'), contains('fullWidthButtons')),
      );
    });
  });

  group('elevation & motion', () {
    Map<String, Object?> elevation(Map<String, Object?> json) =>
        json['elevation']! as Map<String, Object?>;
    Map<String, Object?> durations(Map<String, Object?> json) =>
        (json['motion']! as Map<String, Object?>)['durations']!
            as Map<String, Object?>;

    void expectEffectsError(
      void Function(Map<String, Object?> json) mutate,
      Matcher messageMatcher,
    ) {
      final f = _Fixture()
        ..files['tokens/brands/acme/effects.json'] = _effectsJson(mutate);
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having((e) => e.message, 'message', messageMatcher),
        ),
      );
    }

    test('emits the contract classes, defaults and brand holder', () {
      final r = runFixture(_Fixture());

      final contract = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_effects.g.dart',
      );
      expect(contract, contains('final class FormaElevation'));
      expect(contract, contains('final class FormaMotion'));

      final defaults = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_effects_defaults.g.dart',
      );
      expect(defaults, contains('abstract final class FormaEffectsDefaults'));
      // The core `fast` aliases the `dur` primitive, so it emits a reference.
      expect(defaults, contains('fast: FixtureDurations.quick'));
      // ...and pulls the import of the generated class that owns the alias
      // target, derived from its owning file (not the class name in the expr).
      expect(defaults, contains("import 'package:foundation/dur.dart';"));
      // A literal core duration emits a Duration literal.
      expect(defaults, contains('base: Duration(milliseconds: 280)'));

      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_effects.g.dart',
      );
      expect(holder, contains('abstract final class AcmeEffects'));
      // The brand overrides durations with literals.
      expect(
        holder,
        contains(
          'static const Duration fast = '
          'Duration(milliseconds: 200);',
        ),
      );
      // The brand authors no easing, so the curves fall back to the core.
      expect(
        holder,
        contains(
          'static const Curve standard = '
          'Cubic(0.2, 0, 0.4, 1);',
        ),
      );
      // Elevation layers are emitted as a const BoxShadow list.
      expect(holder, contains('static const List<BoxShadow> level1'));
    });

    test('rejects an unknown slot', () {
      expectEffectsError(
        (json) => elevation(json)['bogus'] = <String, Object?>{
          r'$value': <Object?>[
            <String, Object?>{
              'color': <String, Object?>{
                'colorSpace': 'srgb',
                'components': <double>[0, 0, 0],
                'alpha': 0.2,
                'hex': '#00000033',
              },
              'offsetX': <String, Object?>{'value': 0, 'unit': 'px'},
              'offsetY': <String, Object?>{'value': 0, 'unit': 'px'},
              'blur': <String, Object?>{'value': 0, 'unit': 'px'},
              'spread': <String, Object?>{'value': 0, 'unit': 'px'},
            },
          ],
        },
        allOf(contains('unknown effects slot'), contains('bogus')),
      );
    });

    test(r'rejects a slot authored with the wrong $type', () {
      expectEffectsError(
        (json) => elevation(json)['level1'] = <String, Object?>{
          r'$type': 'cubicBezier',
          r'$value': <Object?>[0, 0, 0, 1],
        },
        allOf(contains('must be a shadow'), contains('level1')),
      );
    });

    test('rejects a duration aliasing a token of the wrong type', () {
      expectEffectsError(
        (json) => durations(json)['fast'] = <String, Object?>{
          r'$value': '{acme.white}',
        },
        contains('alias type mismatch'),
      );
    });

    test('rejects an unknown com.forma.* extension', () {
      expectEffectsError(
        (json) =>
            json[r'$extensions'] = <String, Object?>{'com.forma.bogus': true},
        contains('unknown extension'),
      );
    });

    test('rejects a core document missing a slot', () {
      final f = _Fixture()
        ..files['tokens/core/elevation.json'] =
            const JsonEncoder.withIndent('  ').convert(<String, Object?>{
              r'$type': 'shadow',
              // level3 is missing, and the core has no fallback.
              'level1': <String, Object?>{
                r'$value': <Object?>[
                  <String, Object?>{
                    'color': <String, Object?>{
                      'colorSpace': 'srgb',
                      'components': <double>[0, 0, 0],
                      'alpha': 0.2,
                      'hex': '#00000033',
                    },
                    'offsetX': <String, Object?>{'value': 0, 'unit': 'px'},
                    'offsetY': <String, Object?>{'value': 2, 'unit': 'px'},
                    'blur': <String, Object?>{'value': 4, 'unit': 'px'},
                    'spread': <String, Object?>{'value': 0, 'unit': 'px'},
                  },
                ],
              },
              'level2': <String, Object?>{
                r'$value': <Object?>[
                  <String, Object?>{
                    'color': <String, Object?>{
                      'colorSpace': 'srgb',
                      'components': <double>[0, 0, 0],
                      'alpha': 0.2,
                      'hex': '#00000033',
                    },
                    'offsetX': <String, Object?>{'value': 0, 'unit': 'px'},
                    'offsetY': <String, Object?>{'value': 8, 'unit': 'px'},
                    'blur': <String, Object?>{'value': 16, 'unit': 'px'},
                    'spread': <String, Object?>{'value': 0, 'unit': 'px'},
                  },
                ],
              },
            });
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('missing slot'), contains('level3')),
          ),
        ),
      );
    });

    test('rejects a declared effects source that does not exist', () {
      final f = _Fixture()..files.remove('tokens/brands/acme/effects.json');
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('declares an effects source'),
              contains('does not exist'),
            ),
          ),
        ),
      );
    });

    test('rejects an effects.json present when the manifest declares no '
        'source', () {
      final f = _Fixture()
        ..files['tokens/brands/acme/manifest.json'] = _brandManifest
            .replaceFirst('    "source": "effects.json",\n', '');
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('declares no effects'), contains('effects.json')),
          ),
        ),
      );
    });

    test('a non-zero spread reaches the emitted BoxShadow spreadRadius', () {
      final f = _Fixture()
        ..files['tokens/brands/acme/effects.json'] = _effectsJson((json) {
          final level1 = elevation(json)['level1']! as Map<String, Object?>;
          final layers = level1[r'$value']! as List<Object?>;
          (layers.first! as Map<String, Object?>)['spread'] = <String, Object?>{
            'value': 3,
            'unit': 'px',
          };
        });
      final holder = contentOf(
        runFixture(f),
        'packages/brands/acme/lib/acme_effects.g.dart',
      );
      expect(holder, contains('spreadRadius: 3'));
    });

    test(
      'a partial group override inherits the rest of the slots from core',
      () {
        final f = _Fixture()
          ..files['tokens/brands/acme/effects.json'] = _effectsJson((json) {
            // Author only level2 and only the `base` duration; every other slot
            // must fall back to the core default, not vanish.
            elevation(json)
              ..remove('level1')
              ..remove('level3');
            durations(json)
              ..remove('instant')
              ..remove('fast')
              ..remove('slow');
          });
        final holder = contentOf(
          runFixture(f),
          'packages/brands/acme/lib/acme_effects.g.dart',
        );
        // level1 falls back to the core default (offset 0,2 — the brand omitted
        // it; the brand-authored level2 uses offset 0,4).
        expect(holder, contains('static const List<BoxShadow> level1'));
        expect(holder, contains('offset: Offset(0, 2)'));
        // base is the brand override; instant/fast/slow inherit the core.
        expect(
          holder,
          contains('static const Duration base = Duration(milliseconds: 300);'),
        );
        expect(
          holder,
          contains(
            'static const Duration instant = Duration(milliseconds: 120);',
          ),
        );
        expect(
          holder,
          contains('static const Duration fast = FixtureDurations.quick;'),
        );
      },
    );

    test('a duration aliasing another effects slot emits a literal', () {
      // `slow` aliases `base`, another motion slot. No generated class owns an
      // effects slot, so it must emit base's resolved literal, not fail with
      // "no generated class owns token".
      const motion = r'''
{
  "durations": {
    "$type": "duration",
    "instant": { "$value": { "value": 120, "unit": "ms" } },
    "fast": { "$value": "{dur.quick}" },
    "base": { "$value": { "value": 280, "unit": "ms" } },
    "slow": { "$value": "{motion.durations.base}" }
  },
  "easing": {
    "$type": "cubicBezier",
    "standard": { "$value": [0.2, 0.0, 0.4, 1.0] },
    "decelerate": { "$value": [0.0, 0.0, 0.5, 1.0] },
    "inOut": { "$value": [0.4, 0.0, 0.6, 1.0] }
  }
}
''';
      final f = _Fixture()..files['tokens/core/motion.json'] = motion;
      final defaults = contentOf(
        runFixture(f),
        'packages/core/foundation/lib/src/theme/forma_effects_defaults.g.dart',
      );
      expect(defaults, contains('slow: Duration(milliseconds: 280)'));
    });

    test('rejects a misspelt group (validated on the full path)', () {
      expectEffectsError(
        (json) => json['elevaton'] = json.remove('elevation'),
        allOf(contains('unknown effects group'), contains('elevaton')),
      );
    });

    test(r'rejects a known slot authored with no $value', () {
      expectEffectsError(
        (json) => elevation(json)['level1'] = <String, Object?>{
          r'$description': 'no value here',
        },
        allOf(contains('must carry a'), contains('level1')),
      );
    });

    test('rejects an empty slot object (would silently inherit the core)', () {
      expectEffectsError(
        (json) => elevation(json)['level2'] = <String, Object?>{},
        allOf(contains('must carry a'), contains('level2')),
      );
    });
  });

  group('component tokens', () {
    Map<String, Object?> badge(Map<String, Object?> json) =>
        json['badge']! as Map<String, Object?>;

    void expectComponentsError(
      void Function(Map<String, Object?> json) mutate,
      Matcher messageMatcher,
    ) {
      final f = _Fixture()
        ..files['tokens/brands/acme/components.json'] = _componentsJson(mutate);
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having((e) => e.message, 'message', messageMatcher),
        ),
      );
    }

    test('emits the contract, defaults and brand holder', () {
      final r = runFixture(_Fixture());

      final contract = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_components.g.dart',
      );
      expect(contract, contains('final class FormaComponents'));
      expect(contract, contains('final class FormaBadgeTokens'));
      expect(contract, contains('final class FormaAvatarTokens'));
      // A single-slot component still compiles: its hashCode uses hashAll.
      expect(contract, contains('Object.hashAll(<Object?>[initialsWeight])'));

      final defaults = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_component_defaults.g.dart',
      );
      expect(defaults, contains('abstract final class FormaComponentDefaults'));
      expect(defaults, contains('labelSize: 11'));
      expect(defaults, contains('labelWeight: FontWeight.w600'));
      expect(defaults, contains('initialsWeight: FontWeight.w700'));

      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      expect(holder, contains('abstract final class AcmeComponents'));
      // The brand overrides badge.labelWeight and avatar.initialsWeight...
      expect(holder, contains('labelWeight: FontWeight.w400'));
      expect(holder, contains('initialsWeight: FontWeight.w400'));
      // ...and inherits the rest of the slots from the core defaults.
      expect(holder, contains('labelSize: 11'));
      expect(holder, contains('selectedLabelWeight: FontWeight.w700'));

      // The component tier reaches tokens.resolved.json.
      final resolved = contentOf(r, 'tokens/tokens.resolved.json');
      expect(resolved, contains('components.core.badge.labelWeight'));
      expect(resolved, contains('components.acme.light.avatar.initialsWeight'));
    });

    test('a colour slot default aliases a v4 semantic colour and resolves '
        'per mode', () {
      final r = runFixture(_Fixture());
      // The core defaults holder reads the semantic colour from the passed
      // FormaColors at runtime (it cannot be a fixed constant).
      final defaults = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_component_defaults.g.dart',
      );
      expect(
        defaults,
        contains('static FormaComponents resolve(FormaColors colors)'),
      );
      expect(defaults, contains('surface: colors.feedback.danger.soft'));
      // The brand holder resolves it to that mode's concrete primitive
      // (acme's feedback.danger.soft is {acme.white}).
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      expect(holder, contains('static const FormaComponents light'));
      expect(holder, contains('surface: AcmeColors.white'));
    });

    test('a brand overrides a colour slot with a single value', () {
      final r = runFixture(
        _Fixture()
          ..files['tokens/brands/acme/components.json'] = _componentsJson((j) {
            j['alert'] = <String, Object?>{
              'surface': <String, Object?>{
                r'$type': 'color',
                r'$value': '{acme.black}',
              },
            };
          }),
      );
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      expect(holder, contains('surface: AcmeColors.black'));
    });

    test('a brand overrides a colour slot per mode', () {
      final r = runFixture(
        _Fixture()
          ..files['tokens/brands/acme/components.json'] = _componentsJson((j) {
            j['alert'] = <String, Object?>{
              'surface': <String, Object?>{
                'light': <String, Object?>{
                  r'$type': 'color',
                  r'$value': '{acme.black}',
                },
              },
            };
          }),
      );
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      expect(holder, contains('surface: AcmeColors.black'));
    });

    test('a colour slot aliasing a mixed semantic colour: final member, const '
        'sub-components, wrapped literal arg', () {
      // acme's brand.hover is a Color.lerp mix, so aliasing it makes the
      // member `static final`; the all-constant components must still be
      // `const`, and the literal `border` arg wrapped `const`.
      final r = runFixture(
        _Fixture()
          ..files['tokens/brands/acme/components.json'] = _componentsJson((j) {
            j['alert'] = <String, Object?>{
              'surface': <String, Object?>{
                r'$type': 'color',
                r'$value': '{brand.hover}',
              },
            };
          }),
      );
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      expect(holder, contains('static final FormaComponents light'));
      expect(holder, contains('const FormaBadgeTokens('));
      expect(holder, contains('surface: Color.lerp('));
      expect(holder, contains('border: const Color(0xFF000000)'));
    });

    test('a colour slot authored as a literal hex keeps the member const', () {
      final r = runFixture(
        _Fixture()
          ..files['tokens/brands/acme/components.json'] = _componentsJson((j) {
            j['alert'] = <String, Object?>{
              'surface': <String, Object?>{
                r'$type': 'color',
                r'$value': <String, Object?>{
                  'colorSpace': 'srgb',
                  'components': <double>[1, 0, 0],
                  'hex': '#FF0000',
                },
              },
            };
          }),
      );
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      expect(holder, contains('static const FormaComponents light'));
      expect(holder, contains('surface: Color(0xFFFF0000)'));
    });

    test('a per-mode override resolves each mode (two-mode brand)', () {
      final r = runFixture(
        _Fixture()
          ..files['tokens/brands/acme/manifest.json'] = _twoModeManifest
          ..files['tokens/brands/acme/modes/dark.json'] = _modeJson(
            description: 'Acme dark.',
          )
          ..files['tokens/brands/acme/components.json'] = _componentsJson((j) {
            j['alert'] = <String, Object?>{
              'surface': <String, Object?>{
                'light': <String, Object?>{
                  r'$type': 'color',
                  r'$value': '{acme.white}',
                },
                'dark': <String, Object?>{
                  r'$type': 'color',
                  r'$value': '{acme.black}',
                },
              },
            };
          }),
      );
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      final light = holder.substring(
        holder.indexOf('light ='),
        holder.indexOf('dark ='),
      );
      final dark = holder.substring(holder.indexOf('dark ='));
      expect(light, contains('surface: AcmeColors.white'));
      expect(dark, contains('surface: AcmeColors.black'));
    });

    test('an inherited semantic default resolves per mode (two-mode)', () {
      // acme's dark danger.soft is {acme.black} (light's is {acme.white}); the
      // alert surface is not overridden, so it inherits the core default
      // {feedback.danger.soft} and resolves to each mode's own colour.
      final r = runFixture(
        _Fixture()
          ..files['tokens/brands/acme/manifest.json'] = _twoModeManifest
          ..files['tokens/brands/acme/modes/dark.json'] = _modeJson(
            description: 'Acme dark.',
            leaves: <String, Object?>{
              // Dark danger.soft differs from light (white) and keeps its
              // onSoft readable, so the inherited alert surface differs by
              // mode while contrast still passes.
              'feedback.danger.soft': <String, Object?>{
                r'$value': '{acme.black}',
              },
              'feedback.danger.onSoft': <String, Object?>{
                r'$value': '{acme.white}',
              },
            },
          ),
      );
      final holder = contentOf(
        r,
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      final light = holder.substring(
        holder.indexOf('light ='),
        holder.indexOf('dark ='),
      );
      final dark = holder.substring(holder.indexOf('dark ='));
      expect(light, contains('surface: AcmeColors.white'));
      expect(dark, contains('surface: AcmeColors.black'));
    });

    test('per-mode authoring of a non-colour slot is rejected', () {
      expectComponentsError(
        (json) => json['badge'] = <String, Object?>{
          'labelWeight': <String, Object?>{
            'light': <String, Object?>{r'$type': 'fontWeight', r'$value': 400},
          },
        },
        allOf(contains('only a colour slot'), contains('labelWeight')),
      );
    });

    test('a colour slot aliasing an unknown semantic path is rejected', () {
      expectComponentsError(
        (json) => json['alert'] = <String, Object?>{
          'surface': <String, Object?>{
            r'$type': 'color',
            r'$value': '{feedback.danger.ghost}',
          },
        },
        contains('neither a brand primitive nor a v4 semantic colour'),
      );
    });

    test('a per-mode map naming an unknown mode is rejected', () {
      expectComponentsError(
        (json) => json['alert'] = <String, Object?>{
          'surface': <String, Object?>{
            'dark': <String, Object?>{
              r'$type': 'color',
              r'$value': '{acme.black}',
            },
          },
        },
        allOf(contains('names mode'), contains('dark')),
      );
    });

    test('rejects an unknown component', () {
      expectComponentsError(
        (json) => json['bogus'] = <String, Object?>{
          'x': <String, Object?>{r'$type': 'fontWeight', r'$value': 400},
        },
        allOf(contains('unknown component'), contains('bogus')),
      );
    });

    test('rejects an unknown slot (validated on the full path)', () {
      expectComponentsError(
        (json) => badge(json)['bogus'] = <String, Object?>{
          r'$type': 'fontWeight',
          r'$value': 400,
        },
        allOf(contains('unknown component slot'), contains('bogus')),
      );
    });

    test(r'rejects a slot authored with no $value', () {
      expectComponentsError(
        (json) => badge(json)['labelWeight'] = <String, Object?>{
          r'$type': 'fontWeight',
          r'$description': 'no value here',
        },
        allOf(contains('must carry a'), contains('labelWeight')),
      );
    });

    test(r'rejects a slot authored with the wrong $type', () {
      expectComponentsError(
        (json) => badge(json)['labelWeight'] = <String, Object?>{
          r'$type': 'dimension',
          r'$value': <String, Object?>{'value': 4, 'unit': 'px'},
        },
        allOf(contains('must be a fontWeight'), contains('labelWeight')),
      );
    });

    test('rejects a fontWeight outside 1..1000', () {
      expectComponentsError(
        (json) => badge(json)['labelWeight'] = <String, Object?>{
          r'$type': 'fontWeight',
          r'$value': 1500,
        },
        contains('within 1..1000'),
      );
    });

    test('rejects a non-integer fontWeight', () {
      expectComponentsError(
        (json) => badge(json)['labelWeight'] = <String, Object?>{
          r'$type': 'fontWeight',
          r'$value': 450.5,
        },
        contains('integer in 1..1000'),
      );
    });

    test('rejects a fontWeight that is not a Flutter FontWeight constant', () {
      expectComponentsError(
        (json) => badge(json)['labelWeight'] = <String, Object?>{
          r'$type': 'fontWeight',
          r'$value': 450,
        },
        allOf(
          contains('not a Flutter FontWeight constant'),
          contains('badge.labelWeight'),
        ),
      );
    });

    test('rejects a negative dimension', () {
      expectComponentsError(
        (json) => badge(json)['labelSize'] = <String, Object?>{
          r'$type': 'dimension',
          r'$value': <String, Object?>{'value': -1, 'unit': 'px'},
        },
        allOf(contains('non-negative'), contains('badge.labelSize')),
      );
    });

    test('rejects an unknown com.forma.* extension', () {
      expectComponentsError(
        (json) =>
            json[r'$extensions'] = <String, Object?>{'com.forma.bogus': true},
        contains('unknown extension'),
      );
    });

    test('rejects a declared components source that does not exist', () {
      final f = _Fixture()..files.remove('tokens/brands/acme/components.json');
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('declares a components source'),
              contains('does not exist'),
            ),
          ),
        ),
      );
    });

    test('rejects a components.json present when the manifest declares no '
        'source', () {
      final f = _Fixture()
        ..files['tokens/brands/acme/manifest.json'] = _brandManifest
            .replaceFirst('    "source": "components.json",\n', '');
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('declares no components'),
              contains('components.json'),
            ),
          ),
        ),
      );
    });

    test('rejects a core document missing a slot (no fallback)', () {
      final f = _Fixture()
        ..files['tokens/core/components.json'] =
            const JsonEncoder.withIndent('  ').convert(<String, Object?>{
              'badge': <String, Object?>{
                'labelSize': <String, Object?>{
                  r'$type': 'dimension',
                  r'$value': <String, Object?>{'value': 11, 'unit': 'px'},
                },
                // labelWeight is missing and the core has no fallback.
              },
            });
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            allOf(contains('missing slot'), contains('badge.labelWeight')),
          ),
        ),
      );
    });

    test(r'rejects a stray root-level $value in a components document', () {
      // A root `\$value` (or any `\$`-key but `\$description`/`\$extensions`)
      // would be silently ignored by the walker; it must fail instead.
      final f = _Fixture()
        ..files['tokens/core/components.json'] = jsonEncode(<String, Object?>{
          r'$value': 7,
          ...jsonDecode(_coreComponents) as Map<String, Object?>,
        });
      expect(
        () => runFixture(f),
        throwsA(
          isA<TokenError>().having(
            (e) => e.message,
            'message',
            contains('unexpected top-level key'),
          ),
        ),
      );
    });

    test('a dimension slot aliasing a core primitive emits a reference', () {
      final f = _Fixture()
        ..files['tokens/brands/acme/components.json'] = _componentsJson((json) {
          (json['badge']! as Map<String, Object?>)['labelSize'] =
              <String, Object?>{r'$type': 'dimension', r'$value': '{scale.xs}'};
        });
      final holder = contentOf(
        runFixture(f),
        'packages/brands/acme/lib/acme_components.g.dart',
      );
      // The alias emits a reference to the generated primitive class, and the
      // holder pulls that class's import (derived from its owning file).
      expect(holder, contains('labelSize: FormaScale.xs'));
      expect(holder, contains("import 'package:foundation/scale.dart';"));
    });

    // Finding 6: color and duration slot types flow through the one
    // componentSlotKinds table — field type, literal, lerp and imports — so a
    // new slot type is a table entry, not a special case. These exercise them
    // on a fixture contract; the real contract adds no colour/duration slot.
    test('a color and a duration slot type flow through the table', () {
      final contract =
          jsonDecode(componentsContractFixture) as Map<String, Object?>;
      (contract['components']! as List<Object?>).add(<String, Object?>{
        'field': 'demo',
        'class': 'FormaDemoTokens',
        'description': 'Demo component exercising the color/duration types.',
        'slots': <Object?>[
          <String, Object?>{
            'name': 'tint',
            'type': 'color',
            'description': 'A demo tint colour.',
          },
          <String, Object?>{
            'name': 'delay',
            'type': 'duration',
            'description': 'A demo delay.',
          },
        ],
      });
      final core = jsonDecode(_coreComponents) as Map<String, Object?>;
      core['demo'] = <String, Object?>{
        'tint': <String, Object?>{
          r'$type': 'color',
          r'$value': <String, Object?>{
            'colorSpace': 'srgb',
            'components': <double>[1, 0, 0],
            'hex': '#FF0000',
          },
        },
        'delay': <String, Object?>{
          r'$type': 'duration',
          r'$value': <String, Object?>{'value': 150, 'unit': 'ms'},
        },
      };
      final f = _Fixture()
        ..files['tokens/contract/forma_components_contract.json'] = jsonEncode(
          contract,
        )
        ..files['tokens/core/components.json'] = jsonEncode(core);
      final r = runFixture(f);

      final cls = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/forma_components.g.dart',
      );
      // The field type, lerp expression and imports come from the table.
      expect(cls, contains('final Color tint;'));
      expect(cls, contains('final Duration delay;'));
      expect(cls, contains('tint: Color.lerp(a.tint, b.tint, t)!'));
      expect(cls, contains('delay: lerpDuration(a.delay, b.delay, t)'));
      expect(cls, contains("import 'package:material_ui/material_ui.dart';"));

      final defaults = contentOf(
        r,
        'packages/core/foundation/lib/src/theme/'
        'forma_component_defaults.g.dart',
      );
      expect(defaults, contains('tint: Color(0xFFFF0000)'));
      expect(defaults, contains('delay: Duration(milliseconds: 150)'));
      // A Color literal pulls material_ui into the holder; Duration is core.
      expect(
        defaults,
        contains("import 'package:material_ui/material_ui.dart';"),
      );
    });
  });

  group('real tokens/ tree', () {
    test('the pipeline runs end to end over the committed tokens', () {
      // The fixture tests above are frozen (fixture contract + fixture core);
      // this is the single test that runs the pipeline over the real tokens/
      // tree, so a real contract change that the core does not author fails
      // HERE, not in a frozen fixture. It is a test, unlike `tokens:check`.
      final repoRoot = p.normalize(p.join(Directory.current.path, '..', '..'));
      final result = TokenPipeline(root: repoRoot).run();
      expect(result.orphans, isEmpty);

      // Every file the real pipeline produces already matches what is
      // committed, so the real contract + core are mutually complete and the
      // tree is up to date (run `melos run tokens:build` otherwise).
      final stale = <String>[];
      for (final file in result.files) {
        final onDisk = File(p.join(repoRoot, file.path));
        if (!onDisk.existsSync()) {
          stale.add('${file.path} (missing)');
          continue;
        }
        final text = onDisk
            .readAsStringSync()
            .replaceAll('\r\n', '\n')
            .replaceAll('\r', '\n');
        if (text != file.contents) stale.add('${file.path} (out of date)');
      }
      expect(stale, isEmpty, reason: 'run `melos run tokens:build`');

      // The real component contract ships the three documented components.
      final components = ComponentsContract.fromJson(
        jsonDecode(
          File(
            p.join(
              repoRoot,
              'tokens',
              'contract',
              'forma_components_contract.json',
            ),
          ).readAsStringSync(),
        ) as Map<String, Object?>,
        file: 'forma_components_contract.json',
      );
      expect(
        components.fieldNames,
        containsAll(<String>['badge', 'avatar', 'modeToggle']),
      );
    });
  });
}

/// The real v4 typography contract, read from the repo so the fixture never
/// drifts from the shipped contract.
String _realTypographyContract() => File(
  p.join(
    Directory.current.path,
    '..',
    '..',
    'tokens',
    'contract',
    'forma_typography_contract.json',
  ),
).readAsStringSync();

/// Builds an acme typography.json filling every contract role with an Inter
/// style (family aliased to a declared fontFamily token).
String _typographyJson() {
  final contract = TypographyContract.fromJson(
    jsonDecode(_realTypographyContract()) as Map<String, Object?>,
    file: 'typography-contract',
  );
  final roles = <String, Object?>{r'$type': 'typography'};
  for (final role in contract.roles) {
    roles[role.name] = <String, Object?>{
      r'$value': <String, Object?>{
        'fontFamily': '{families.inter}',
        'fontSize': <String, Object?>{'value': 16, 'unit': 'px'},
        'fontWeight': 400,
      },
    };
  }
  final doc = <String, Object?>{
    'families': <String, Object?>{
      r'$type': 'fontFamily',
      'inter': <String, Object?>{
        r'$value': 'Inter',
        r'$extensions': <String, Object?>{'com.forma.weightAxis': true},
      },
    },
    'roles': roles,
  };
  return const JsonEncoder.withIndent('  ').convert(doc);
}
