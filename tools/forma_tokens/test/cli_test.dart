@Timeout(Duration(minutes: 2))
library;

import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'fixture_contracts.dart';

/// End-to-end tests for the CLI's exit codes. These run the actual
/// `bin/forma_tokens.dart` entry point in a subprocess so the real `build` and
/// `check` exit codes are exercised, not just the in-memory pipeline.
void main() {
  // `dart test` runs with the package root as the working directory.
  final script = p.join(Directory.current.path, 'bin', 'forma_tokens.dart');

  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('forma_tokens_cli_'));
  tearDown(() => root.deleteSync(recursive: true));

  ProcessResult runCli(List<String> args) => Process.runSync(
    Platform.resolvedExecutable,
    <String>['run', script, ...args],
  );

  void writeFixture(Directory dir) {
    _fixture().forEach((rel, content) {
      File(p.join(dir.path, rel))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(content);
    });
  }

  test('build exits 0 on a passing fixture and writes the files', () {
    writeFixture(root);
    final build = runCli(<String>['build', '--root', root.path]);
    expect(build.exitCode, 0, reason: build.stderr.toString());
    expect(
      File(p.join(root.path, 'packages/brands/acme/lib/acme_colors.g.dart'))
          .existsSync(),
      isTrue,
    );
    expect(
      File(
        p.join(root.path, 'packages/brands/acme/lib/acme_legacy_colors.g.dart'),
      ).existsSync(),
      isTrue,
    );
  });

  test('check exits 0 right after a build', () {
    writeFixture(root);
    expect(runCli(<String>['build', '--root', root.path]).exitCode, 0);
    final check = runCli(<String>['check', '--root', root.path]);
    expect(check.exitCode, 0, reason: check.stderr.toString());
  });

  test('check exits 1 when a generated file is stale', () {
    writeFixture(root);
    expect(runCli(<String>['build', '--root', root.path]).exitCode, 0);
    File(p.join(root.path, 'packages/brands/acme/lib/acme_colors.g.dart'))
        .writeAsStringSync('// tampered\n');
    final check = runCli(<String>['check', '--root', root.path]);
    expect(check.exitCode, 1);
    expect(check.stderr.toString(), contains('stale'));
  });

  test('check exits 1 when a generated file is missing', () {
    writeFixture(root);
    expect(runCli(<String>['build', '--root', root.path]).exitCode, 0);
    File(p.join(root.path, 'packages/brands/acme/lib/acme_colors.g.dart'))
        .deleteSync();
    final check = runCli(<String>['check', '--root', root.path]);
    expect(check.exitCode, 1);
  });

  test('build exits 1 on an invalid fixture (unknown v4 token)', () {
    writeFixture(root);
    final mode = jsonDecode(_modeJson()) as Map<String, Object?>;
    (mode['bg']! as Map<String, Object?>)['bogus'] = <String, Object?>{
      r'$value': '{acme.white}',
    };
    File(p.join(root.path, 'tokens/brands/acme/modes/light.json'))
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(mode));
    final build = runCli(<String>['build', '--root', root.path]);
    expect(build.exitCode, 1);
    expect(build.stderr.toString(), contains('unknown slot'));
  });
}

String _realContract() => File(
  p.join(
    Directory.current.path,
    '..',
    '..',
    'tokens',
    'contract',
    'forma_contract.json',
  ),
).readAsStringSync();

/// Builds a complete v4 mode filling every contract token with an acme alias.
String _modeJson() {
  const white = <String>{
    'bg.canvas',
    'bg.subtle',
    'surface.base',
    'surface.raised',
    'surface.sunken',
    'text.onBrand',
    'icon.onBrand',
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
    r'$extensions': <String, Object?>{
      'com.forma.mix': <String, Object?>{
        'a': '{acme.brand.500}',
        'b': '{acme.brand.700}',
        't': 0.5,
      },
    },
  };
  flat['urgencySurface'] = <String, Object?>{r'$value': '{acme.white}'};

  final doc = <String, Object?>{r'$type': 'color'};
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
    "legacy": {
      "class": "AcmeLegacyColors",
      "target": "lib/acme_legacy_colors",
      "classModifier": "abstract final class"
    },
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
    "classModifier": "abstract final class"
  },
  "components": {
    "class": "AcmeComponents",
    "target": "lib/acme_components",
    "classModifier": "abstract final class"
  }
}
''';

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
  }
}
''';

Map<String, String> _fixture() => <String, String>{
  'tokens/contract/forma_contract.json': _realContract(),
  'tokens/contract/forma_typography_contract.json': _realTypographyContract(),
  'tokens/core/manifest.json': _coreManifest,
  'tokens/core/scale.json': _scale,
  'tokens/brands/acme/manifest.json': _brandManifest,
  'tokens/brands/acme/primitives.json': _primitives,
  'tokens/brands/acme/modes/light.json': _modeJson(),
  'tokens/contract/forma_shape_contract.json': shapeContractFixture,
  'tokens/contract/forma_effects_contract.json': effectsContractFixture,
  'tokens/core/elevation.json': _coreElevation,
  'tokens/core/motion.json': _coreMotion,
  'tokens/contract/forma_components_contract.json': componentsContractFixture,
  'tokens/core/components.json': _coreComponents,
  'tokens/brands/acme/typography.json': _typographyJson(),
  'tokens/brands/acme/shape.json': _shapeJson,
  // The brand package's pubspec + bundled font asset, so font validation (every
  // declared family is bundled, with its asset on disk) passes.
  'packages/brands/acme/pubspec.yaml':
      'name: acme\n\nflutter:\n  fonts:\n    - family: Inter\n'
      '      fonts:\n        - asset: fonts/Inter.ttf\n',
  'packages/brands/acme/fonts/Inter.ttf': 'TTF-STUB',
};

/// A complete core components document (every component/slot the contract
/// names).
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
  }
}
''';

/// A complete core elevation document (single-layer literal shadows).
const _coreElevation = r'''
{
  "$type": "shadow",
  "level1": { "$value": [ { "color": { "colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.2, "hex": "#00000033" }, "offsetX": { "value": 0, "unit": "px" }, "offsetY": { "value": 2, "unit": "px" }, "blur": { "value": 4, "unit": "px" }, "spread": { "value": 0, "unit": "px" } } ] },
  "level2": { "$value": [ { "color": { "colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.2, "hex": "#00000033" }, "offsetX": { "value": 0, "unit": "px" }, "offsetY": { "value": 8, "unit": "px" }, "blur": { "value": 16, "unit": "px" }, "spread": { "value": 0, "unit": "px" } } ] },
  "level3": { "$value": [ { "color": { "colorSpace": "srgb", "components": [0, 0, 0], "alpha": 0.2, "hex": "#00000033" }, "offsetX": { "value": 0, "unit": "px" }, "offsetY": { "value": 16, "unit": "px" }, "blur": { "value": 32, "unit": "px" }, "spread": { "value": 0, "unit": "px" } } ] }
}
''';

/// A complete core motion document (all-literal durations + the easing curves).
const _coreMotion = r'''
{
  "durations": {
    "$type": "duration",
    "instant": { "$value": { "value": 120, "unit": "ms" } },
    "fast": { "$value": { "value": 220, "unit": "ms" } },
    "base": { "$value": { "value": 280, "unit": "ms" } },
    "slow": { "$value": { "value": 400, "unit": "ms" } }
  },
  "easing": {
    "$type": "cubicBezier",
    "standard": { "$value": [0.215, 0.61, 0.355, 1.0] },
    "decelerate": { "$value": [0.0, 0.0, 0.58, 1.0] },
    "inOut": { "$value": [0.42, 0.0, 0.58, 1.0] }
  }
}
''';

/// A valid brand `shape.json` (literal radii + density).
const _shapeJson = r'''
{
  "radii": {
    "$type": "dimension",
    "button": { "$value": { "value": 8, "unit": "px" } },
    "input": { "$value": { "value": 8, "unit": "px" } },
    "card": { "$value": { "value": 12, "unit": "px" } },
    "chip": { "$value": { "value": 999, "unit": "px" } },
    "dialog": { "$value": { "value": 16, "unit": "px" } }
  },
  "density": {
    "mode": "comfortable",
    "fullWidthButtons": true,
    "buttonHeight": { "$value": { "value": 48, "unit": "px" } },
    "buttonHeightSm": { "$value": { "value": 40, "unit": "px" } },
    "inputHeight": { "$value": { "value": 48, "unit": "px" } },
    "minTouchTarget": { "$value": { "value": 44, "unit": "px" } }
  }
}
''';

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
