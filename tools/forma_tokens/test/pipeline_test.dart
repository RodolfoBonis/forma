import 'dart:io';

import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// A small, self-contained token tree the pipeline can run against. Tests tweak
/// individual files via [files] before calling [materialise].
class _Fixture {
  new() : files = Map<String, String>.from(_baseline);

  final Map<String, String> files;

  void materialise(Directory root) {
    files.forEach((rel, content) {
      File(p.join(root.path, rel))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(content);
    });
  }
}

const _contract = '''
{
  "slots": {
    "appBackground": { "required": true, "description": "bg" },
    "textPrimary": { "required": true },
    "primaryColor": { "required": true },
    "primaryHover": { "required": false, "fallbackSlot": "primaryColor" },
    "onPrimary": { "required": false, "fallbackHex": "#FFFFFF" }
  },
  "contrast": [
    {
      "id": "textPrimary-on-appBackground",
      "foreground": "textPrimary",
      "background": "appBackground",
      "minRatio": 4.5
    }
  ]
}
''';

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
    "modes": [
      { "name": "light", "member": "light", "source": "modes/light.json" }
    ]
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

const _mode = r'''
{
  "$type": "color",
  "$description": "Acme light.",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" },
  "primaryHover": {
    "$value": {
      "colorSpace": "srgb",
      "components": [0.3764705882352941, 0.18823529411764706, 0.09411764705882353],
      "hex": "#603018"
    },
    "$description": "Midpoint hover.",
    "$extensions": {
      "com.forma.mix": {
        "a": "{acme.brand.500}",
        "b": "{acme.brand.700}",
        "t": 0.5
      }
    }
  }
}
''';

const _baseline = <String, String>{
  'tokens/contract/forma_contract.json': _contract,
  'tokens/core/manifest.json': _coreManifest,
  'tokens/core/scale.json': _scale,
  'tokens/brands/acme/manifest.json': _brandManifest,
  'tokens/brands/acme/primitives.json': _primitives,
  'tokens/brands/acme/modes/light.json': _mode,
};

const _modePath = 'tokens/brands/acme/modes/light.json';
const _primitivesPath = 'tokens/brands/acme/primitives.json';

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
    test('emits the expected Dart and is deterministic', () {
      final result = runFixture(_Fixture());

      expect(result.orphans, isEmpty);

      final colors = contentOf(
        result,
        'packages/brands/acme/lib/acme_colors.g.dart',
      );
      expect(colors, contains('static const Color white = Color(0xFFFFFFFF);'));
      // A same-class alias emits a bare member reference (item 5).
      expect(colors, contains('static const Color onBrand = white;'));
      // The com.forma.dartName override is honoured.
      expect(
        colors,
        contains('static const Color brandBlueLegacy = Color(0xFF0000FF);'),
      );
      // A colour with alpha round-trips to an 8-digit ARGB literal.
      expect(colors, contains('static const Color scrim = Color(0x80000000);'));

      final semantic = contentOf(
        result,
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      expect(semantic, contains('appBackground: AcmeColors.white,'));
      expect(semantic, contains('primaryColor: AcmeColors.brand500,'));
      // The mix slot emits Color.lerp of the two operands (item 2).
      expect(
        semantic,
        contains(
          'primaryHover: Color.lerp(AcmeColors.brand500, AcmeColors.brand700',
        ),
      );
      // The slot's $description becomes a // comment above it (item 9).
      expect(semantic, contains('// Midpoint hover.'));

      // The override is reported.
      expect(
        result.overrides.map((o) => o.dartName),
        contains('brandBlueLegacy'),
      );

      // Resolved JSON carries the alpha component and hex, and the mix.
      final resolved = contentOf(result, 'tokens/tokens.resolved.json');
      expect(resolved, contains('"hex": "#00000080"'));
      expect(resolved, contains('"alpha": 0.5019607843137255'));
      expect(resolved, contains('"mix"'));

      // Determinism: a second run produces byte-identical output.
      final again = TokenPipeline(root: root.path).run();
      for (final file in result.files) {
        expect(contentOf(again, file.path), file.contents);
      }
    });
  });

  group('item 1 — waivers cannot mask a regression', () {
    test('a waiver on a pair that now passes is a stale-waiver error', () {
      final f = _Fixture()
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" },
  "$extensions": {
    "com.forma.contrast-waivers": [
      {
        "pair": "textPrimary-on-appBackground",
        "ratio": 1.04,
        "reason": "stale"
      }
    ]
  }
}
''';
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
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" },
  "$extensions": {
    "com.forma.contrast-waivers": [
      { "pair": "textPrimary-on-appBackground", "reason": "no ratio" }
    ]
  }
}
''';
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
      // brand.700 is now black, so the midpoint shifts, but the slot still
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
      "$value": {
        "colorSpace": "srgb",
        "components": [0, 0, 0],
        "hex": "#000000"
      }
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
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" },
  "primaryHover": {
    "$value": {
      "colorSpace": "srgb",
      "components": [0.3764705882352941, 0.18823529411764706, 0.09411764705882353],
      "hex": "#603018"
    },
    "$extensions": {
      "com.forma.mix": {
        "a": "{acme.brand.500}",
        "b": "{acme.brand.999}",
        "t": 0.5
      }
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
            allOf(contains('brand.999'), contains('does not exist')),
          ),
        ),
      );
    });
  });

  group('item 3 — contrast cannot pass spuriously', () {
    test('a translucent background is rejected', () {
      final f = _Fixture()
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.scrim}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" }
}
''';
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

  group('check staleness (item 11)', () {
    // Replicates the CLI `check` comparison (CRLF-normalised) so the test
    // exercises the real staleness path, not a tautology.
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

      // Nothing edited: the real check path reports no staleness.
      expect(staleAgainstDisk(TokenPipeline(root: root.path).run()), isEmpty);

      // Hand-edit one generated file.
      File(p.join(root.path, 'packages/brands/acme/lib/acme_colors.g.dart'))
          .writeAsStringSync('// tampered\n');

      final stale = staleAgainstDisk(TokenPipeline(root: root.path).run());
      expect(stale, <String>[
        'packages/brands/acme/lib/acme_colors.g.dart (out of date)',
      ]);
    });

    test('a working tree with CRLF line endings is not stale (item 9)', () {
      final result = runFixture(_Fixture());
      for (final file in result.files) {
        // Simulate core.autocrlf=true checking the file out with CRLF.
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
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{scale.xs}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" }
}
''';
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
      "$value": {
        "colorSpace": "srgb",
        "components": [0, 0, 0],
        "hex": "#000000"
      }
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
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": { "$ref": "#/white" } },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" }
}
''';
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

  group('review hardening (items 2, 3, 4, 8)', () {
    // A second brand so the cross-brand guard has a real other-brand root.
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
  }
}
''';
    const otherMode = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{other.white}" },
  "textPrimary": { "$value": "{other.black}" },
  "primaryColor": { "$value": "{other.black}" }
}
''';

    _Fixture twoBrands() => _Fixture()
      ..files['tokens/brands/other/manifest.json'] = otherManifest
      ..files['tokens/brands/other/primitives.json'] = otherPrimitives
      ..files['tokens/brands/other/modes/light.json'] = otherMode;

    test('item 2 — a semantic slot aliasing another brand is rejected', () {
      final f = twoBrands()
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{other.white}" }
}
''';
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

    test('item 2 — a mix operand aliasing another brand is rejected', () {
      final f = twoBrands()
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" },
  "primaryHover": {
    "$value": {
      "colorSpace": "srgb",
      "components": [0.3764705882352941, 0.18823529411764706, 0.09411764705882353],
      "hex": "#603018"
    },
    "$extensions": {
      "com.forma.mix": {
        "a": "{other.white}",
        "b": "{acme.brand.700}",
        "t": 0.5
      }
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
            contains('crosses into brand'),
          ),
        ),
      );
    });

    test(
      'item 3 — deleting a brand surfaces its generated files as orphans',
      () {
        // Build the baseline to disk, then delete the brand's tokens entirely.
        final result = runFixture(_Fixture());
        for (final file in result.files) {
          File(p.join(root.path, file.path))
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(file.contents);
        }
        Directory(p.join(root.path, 'tokens', 'brands', 'acme'))
            .deleteSync(recursive: true);

        // The brand is gone from the manifests, but its left-behind .g.dart are
        // still scanned (the scan covers all of packages/, not just the
        // manifested dirs) and reported.
        final again = TokenPipeline(root: root.path).run();
        expect(
          again.orphans,
          containsAll(<String>[
            'packages/brands/acme/lib/acme_colors.g.dart',
            'packages/brands/acme/lib/acme_semantic_colors.g.dart',
          ]),
        );
      },
    );

    Matcher mixThrows(Object matcher) =>
        throwsA(isA<TokenError>().having((e) => e.message, 'message', matcher));

    // Builds a fixture whose primaryHover carries a given mix JSON value.
    _Fixture withMix(String mixJson) => _Fixture()
      ..files[_modePath] =
          '''
{
  "\$type": "color",
  "appBackground": { "\$value": "{acme.white}" },
  "textPrimary": { "\$value": "{acme.black}" },
  "primaryColor": { "\$value": "{acme.brand.500}" },
  "primaryHover": {
    "\$value": {
      "colorSpace": "srgb",
      "components": [0.3764705882352941, 0.18823529411764706, 0.09411764705882353],
      "hex": "#603018"
    },
    "\$extensions": { "com.forma.mix": $mixJson }
  }
}
''';

    test('item 4 — a mix that is not an object is rejected', () {
      expect(
        () => runFixture(withMix('5')),
        mixThrows(contains('com.forma.mix')),
      );
    });

    test('item 4 — a missing t is rejected (no silent 0.5)', () {
      const mix = '{ "a": "{acme.white}", "b": "{acme.black}" }';
      expect(() => runFixture(withMix(mix)), mixThrows(contains('t')));
    });

    test('item 4 — a string t is rejected (no type-cast crash)', () {
      const mix = '{ "a": "{acme.white}", "b": "{acme.black}", "t": "0.5" }';
      expect(() => runFixture(withMix(mix)), mixThrows(contains('t')));
    });

    test('item 4 — a t outside 0..1 is rejected', () {
      const mix = '{ "a": "{acme.white}", "b": "{acme.black}", "t": 1.5 }';
      expect(
        () => runFixture(withMix(mix)),
        mixThrows(allOf(contains('t'), contains('0..1'))),
      );
    });

    test('item 4 — a mix with t other than 0.5 computes the midpoint', () {
      // t=0.25 between #804020 and #402010 on the normalised channels:
      // red (128/255)*0.75 + (64/255)*0.25 = 112/255 => 112 (#70), etc.
      final f = _Fixture()
        ..files[_modePath] = r'''
{
  "$type": "color",
  "appBackground": { "$value": "{acme.white}" },
  "textPrimary": { "$value": "{acme.black}" },
  "primaryColor": { "$value": "{acme.brand.500}" },
  "primaryHover": {
    "$value": {
      "colorSpace": "srgb",
      "components": [0.4392156862745098, 0.2196078431372549, 0.10980392156862745],
      "hex": "#70381C"
    },
    "$extensions": {
      "com.forma.mix": {
        "a": "{acme.brand.500}",
        "b": "{acme.brand.700}",
        "t": 0.25
      }
    }
  }
}
''';
      final result = runFixture(f);
      final semantic = contentOf(
        result,
        'packages/brands/acme/lib/acme_semantic_colors.g.dart',
      );
      expect(
        semantic,
        contains('Color.lerp(AcmeColors.brand500, AcmeColors.brand700, 0.25)'),
      );
    });

    test('item 8 — the marker is matched only on the first line', () {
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

    test('item 8 — a non-UTF-8 .json is skipped, not a crash', () {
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

    test('item 8 — a symlink to a generated file is not followed', () {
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
}
