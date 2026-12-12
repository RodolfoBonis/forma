/// Orchestrates the token pipeline: load JSON, resolve aliases, validate the
/// contract and contrast, then emit the committed Dart sources and the
/// resolved-tokens JSON.
///
/// [TokenPipeline.run] is side-effect free — it returns the full set of files
/// that *should* be on disk. The CLI decides whether to write them (`build`)
/// or diff them against disk (`check`).
library;

import 'dart:convert';
import 'dart:io';

import 'package:forma_tokens/src/alias_resolver.dart';
import 'package:forma_tokens/src/contract.dart';
import 'package:forma_tokens/src/emitter.dart';
import 'package:forma_tokens/src/manifest.dart';
import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';
import 'package:forma_tokens/src/parser.dart';
import 'package:path/path.dart' as p;

/// A file the pipeline expects on disk, with its canonical contents.
class GeneratedFile {
  /// Creates a [GeneratedFile].
  const new(this.path, this.contents);

  /// Path relative to the repo root.
  final String path;

  /// Canonical UTF-8 text contents.
  final String contents;
}

/// A Dart member-name override that was applied (for the report).
class AppliedOverride {
  /// Creates an [AppliedOverride].
  const new({required this.tokenPath, required this.dartName});

  /// The token's dot path.
  final String tokenPath;

  /// The overridden Dart member name.
  final String dartName;
}

/// The full result of a pipeline run.
class PipelineResult {
  /// Creates a [PipelineResult].
  const new({
    required this.files,
    required this.contrast,
    required this.overrides,
  });

  /// Every file that should exist on disk.
  final List<GeneratedFile> files;

  /// Every contrast check performed.
  final List<ContrastResult> contrast;

  /// Every applied Dart-name override.
  final List<AppliedOverride> overrides;

  /// The contrast pairs that passed only because of a waiver.
  Iterable<ContrastResult> get waived => contrast.where((c) => c.waived);
}

/// Runs the token pipeline against a repo [root].
class TokenPipeline {
  /// Creates a [TokenPipeline] rooted at [root] (defaults to cwd).
  new({String? root}) : root = root ?? '.';

  /// Repo root directory.
  final String root;

  String get _tokensDir => p.join(root, 'tokens');

  /// Runs the full pipeline, returning the files that should be on disk.
  PipelineResult run() {
    final files = <GeneratedFile>[];
    final contrastResults = <ContrastResult>[];
    final overrides = <AppliedOverride>[];

    // 1. Contract.
    final contractFile = p.join(_tokensDir, 'contract', 'forma_contract.json');
    final contract = Contract.fromJson(
      _readJsonObject(contractFile),
      file: _rel(contractFile),
    );

    // Global primitive/scale namespace + root → class registry.
    final global = <String, ParsedToken>{};
    final rootToClass = <String, String>{};

    // 2. Core scales.
    final coreManifestFile = p.join(_tokensDir, 'core', 'manifest.json');
    final core = CoreManifest.fromJson(
      _readJsonObject(coreManifestFile),
      file: _rel(coreManifestFile),
    );
    for (final scale in core.scales) {
      final sourceFile = p.join(_tokensDir, 'core', scale.source);
      final tokens = _parsePrimitiveFile(scale, sourceFile, global);
      rootToClass[scale.root] = scale.className;
      _collectOverrides(tokens, overrides);
      files.addAll(
        _emitClassFiles(
          spec: scale,
          packageDir: core.packageDir,
          tokens: tokens,
          sourceFile: sourceFile,
        ),
      );
    }

    // 3. Brand primitives.
    final brands = _loadBrandManifests();
    for (final brand in brands) {
      final dir = p.join(_tokensDir, 'brands', brand.brand);
      final sourceFile = p.join(dir, brand.primitives.source);
      final tokens = _parsePrimitiveFile(brand.primitives, sourceFile, global);
      rootToClass[brand.primitives.root] = brand.primitives.className;
      _collectOverrides(tokens, overrides);
      files.addAll(
        _emitClassFiles(
          spec: brand.primitives,
          packageDir: brand.packageDir,
          tokens: tokens,
          sourceFile: sourceFile,
        ),
      );
    }

    final refs = DartRefs(tokens: global, rootToClass: rootToClass);

    // Resolved-tokens JSON accumulator (primitives first).
    final resolved = <String, Object?>{};
    final resolvedPrimitives = resolveAll(global);
    for (final entry in resolvedPrimitives.entries) {
      resolved[entry.key] = <String, Object?>{
        'type': entry.value.value.type.wire,
        'value': entry.value.value.toJson(),
        'aliasChain': entry.value.aliasChain
            .map((t) => '{$t}')
            .toList(growable: false),
      };
    }

    // 4. Brand semantics (per mode).
    for (final brand in brands) {
      final dir = p.join(_tokensDir, 'brands', brand.brand);
      final members = <SemanticMember>[];
      var needsColorImport = false;

      for (final mode in brand.semantics.modes) {
        final modeFile = p.join(dir, mode.source);
        final doc = parseSemanticMode(
          _readJsonObject(modeFile),
          file: _rel(modeFile),
        );

        final provided = doc.slots.map((t) => t.path).toSet();
        contract.validateSlots(
          provided,
          brand: brand.brand,
          mode: mode.name,
          file: _rel(modeFile),
        );

        final resolvedColors = <String, ColorValue>{};
        final slotExprs = <MapEntry<String, String>>[];
        var isConst = true;

        for (final slot in doc.slots) {
          final mix = slot.extensions[mixExtensionKey];
          final color = _resolveSlotColor(slot, global, file: _rel(modeFile));
          resolvedColors[slot.path] = color;

          final String expr;
          final List<String> chain;
          if (mix is Map) {
            final a = _aliasTarget(mix['a'], modeFile, slot.path);
            final b = _aliasTarget(mix['b'], modeFile, slot.path);
            final t = (mix['t'] as num?)?.toDouble() ?? 0.5;
            // A required slot is non-null, so keep the `!`; an optional slot
            // is `Color?`, where `!` would be flagged unnecessary.
            final required = contract.slots[slot.path]?.required ?? false;
            expr =
                'Color.lerp(${refs.refFor(a)}, ${refs.refFor(b)}, $t)'
                '${required ? '!' : ''}';
            chain = const <String>[];
            isConst = false;
            needsColorImport = true;
          } else if (slot.isAlias) {
            final target = slot.alias!.target;
            expr = refs.refFor(target);
            chain = <String>[
              '{$target}',
              ...resolveToken(target, global).aliasChain.map((t) => '{$t}'),
            ];
          } else {
            expr = colorLiteral(color);
            chain = const <String>[];
            needsColorImport = true;
          }
          slotExprs.add(MapEntry<String, String>(slot.path, expr));

          resolved['semantic.${brand.brand}.${mode.name}.${slot.path}'] =
              <String, Object?>{
                'type': 'color',
                'value': color.toJson(),
                'aliasChain': chain,
                if (mix is Map) 'mix': mix,
              };
        }

        final waivers = _parseWaivers(doc.extensions, file: _rel(modeFile));
        contrastResults.addAll(
          contract.checkContrast(
            resolvedColors,
            waivers: waivers,
            brand: brand.brand,
            mode: mode.name,
            file: _rel(modeFile),
          ),
        );

        members.add(
          SemanticMember(
            member: mode.member,
            description: doc.description,
            slots: slotExprs,
            isConst: isConst,
          ),
        );
      }

      final target = '${brand.semantics.target}.g.dart';
      files.add(
        GeneratedFile(
          p.join(brand.packageDir, target),
          emitSemanticHolder(
            brand.semantics,
            sourcePath: 'tokens/brands/${brand.brand}/modes/*.json',
            primitivesImport: brand.primitivesImport,
            classDescription:
                'Generated semantic colour mapping for the ${brand.brand} '
                'brand.\n\nMaps the Forma contract slots to brand primitives '
                '(and derived steps). Consumed by the hand-written theme.',
            members: members,
            needsColorImport: needsColorImport,
          ),
        ),
      );
    }

    // 6. Resolved-tokens JSON (sorted for a stable diff).
    final sortedKeys = resolved.keys.toList(growable: false)..sort();
    final resolvedDoc = <String, Object?>{
      r'$description':
          'GENERATED by tools/forma_tokens — do not edit by hand. Every Forma '
          'token, fully resolved, with its alias chain. Source: tokens/.',
      'tokens': <String, Object?>{
        for (final key in sortedKeys) key: resolved[key],
      },
    };
    const encoder = JsonEncoder.withIndent('  ');
    files.add(
      GeneratedFile(
        p.join('tokens', 'tokens.resolved.json'),
        '${encoder.convert(resolvedDoc)}\n',
      ),
    );

    return PipelineResult(
      files: files,
      contrast: contrastResults,
      overrides: overrides,
    );
  }

  List<ParsedToken> _parsePrimitiveFile(
    GeneratedClass spec,
    String sourceFile,
    Map<String, ParsedToken> global,
  ) {
    final parsed = parseTokenDocument(
      _readJsonObject(sourceFile),
      rootPath: spec.root,
      file: _rel(sourceFile),
    );
    for (final entry in parsed.entries) {
      if (global.containsKey(entry.key)) {
        throw TokenError(
          'duplicate token path across files',
          file: _rel(sourceFile),
          path: entry.key,
        );
      }
      global[entry.key] = entry.value;
    }
    return parsed.values.toList(growable: false);
  }

  List<GeneratedFile> _emitClassFiles({
    required GeneratedClass spec,
    required String packageDir,
    required List<ParsedToken> tokens,
    required String sourceFile,
  }) {
    final generatedPath = p.join(packageDir, '${spec.target}.g.dart');
    final reExportPath = p.join(packageDir, '${spec.target}.dart');
    final generatedBaseName = '${p.basename(spec.target)}.g.dart';
    final classDoc = _readClassDescription(sourceFile);
    return <GeneratedFile>[
      GeneratedFile(
        generatedPath,
        emitTokenClass(
          spec,
          tokens,
          sourcePath: _rel(sourceFile),
          classDescription: classDoc,
        ),
      ),
      GeneratedFile(
        reExportPath,
        emitReExport(generatedBaseName, sourcePath: _rel(sourceFile)),
      ),
    ];
  }

  void _collectOverrides(List<ParsedToken> tokens, List<AppliedOverride> out) {
    for (final token in tokens) {
      final override = token.extensions[dartNameExtensionKey];
      if (override is String) {
        out.add(AppliedOverride(tokenPath: token.path, dartName: override));
      }
    }
  }

  ColorValue _resolveSlotColor(
    ParsedToken slot,
    Map<String, ParsedToken> global, {
    required String file,
  }) {
    if (slot.isAlias) {
      final resolved = resolveToken(slot.alias!.target, global);
      final value = resolved.value;
      if (value is! ColorValue) {
        throw TokenError(
          'semantic slot must resolve to a colour',
          file: file,
          path: slot.path,
        );
      }
      return value;
    }
    final value = slot.value;
    if (value is! ColorValue) {
      throw TokenError(
        'semantic slot must be a colour',
        file: file,
        path: slot.path,
      );
    }
    return value;
  }

  String _aliasTarget(Object? raw, String file, String slot) {
    if (raw is! String) {
      throw TokenError(
        'mix operand must be an alias string',
        file: _rel(file),
        path: slot,
      );
    }
    final trimmed = raw.trim();
    if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) {
      throw TokenError(
        'mix operand must be wrapped in "{...}"',
        file: _rel(file),
        path: slot,
      );
    }
    return trimmed.substring(1, trimmed.length - 1).trim();
  }

  List<ContrastWaiver> _parseWaivers(
    Map<String, Object?> extensions, {
    required String file,
  }) {
    final raw = extensions[waiversExtensionKey];
    if (raw == null) return const <ContrastWaiver>[];
    if (raw is! List) {
      throw TokenError('"$waiversExtensionKey" must be an array', file: file);
    }
    return <ContrastWaiver>[
      for (final w in raw)
        if (w is Map<String, Object?>)
          ContrastWaiver(
            pair: w['pair']! as String,
            reason: w['reason']! as String,
            ratio: (w['ratio'] as num?)?.toDouble(),
          )
        else
          throw TokenError('a contrast waiver must be an object', file: file),
    ];
  }

  List<BrandManifest> _loadBrandManifests() {
    final brandsDir = Directory(p.join(_tokensDir, 'brands'));
    final manifests = <BrandManifest>[];
    final dirs = brandsDir.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final dir in dirs) {
      final manifestFile = p.join(dir.path, 'manifest.json');
      if (!File(manifestFile).existsSync()) continue;
      manifests.add(
        BrandManifest.fromJson(
          _readJsonObject(manifestFile),
          file: _rel(manifestFile),
        ),
      );
    }
    return manifests;
  }

  String? _readClassDescription(String file) {
    final json = _readJsonObject(file);
    return json[r'$description'] as String?;
  }

  Map<String, Object?> _readJsonObject(String file) {
    final f = File(file);
    if (!f.existsSync()) {
      throw TokenError('file not found', file: _rel(file));
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(f.readAsStringSync());
    } on FormatException catch (e) {
      throw TokenError('invalid JSON: ${e.message}', file: _rel(file));
    }
    if (decoded is! Map<String, Object?>) {
      throw TokenError('expected a JSON object at the root', file: _rel(file));
    }
    return decoded;
  }

  String _rel(String path) => p.relative(path, from: root);
}
