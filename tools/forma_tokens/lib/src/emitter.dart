/// Emits the committed Dart sources from the resolved token model.
///
/// Every generated file carries a "do not edit" header and is formatted with
/// `dart_style` so `dart format --set-exit-if-changed` is a no-op.
library;

import 'package:dart_style/dart_style.dart';
import 'package:forma_tokens/src/color_contract.dart';
import 'package:forma_tokens/src/components_contract.dart';
import 'package:forma_tokens/src/effects_contract.dart';
import 'package:forma_tokens/src/manifest.dart';
import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';
import 'package:forma_tokens/src/shape_contract.dart';
import 'package:forma_tokens/src/typography_contract.dart';
import 'package:forma_tokens/src/values.dart';

/// Resolves an alias target path to its Dart reference (`ClassName.member`).
class DartRefs {
  /// Creates a [DartRefs] over the global token map and the root → class map.
  new({
    required this.tokens,
    required this.rootToClass,
    this.rootToImport = const <String, String>{},
  });

  /// Every primitive/scale token, keyed by dot path.
  final Map<String, ParsedToken> tokens;

  /// Maps a namespace root (e.g. `plantao_facil`) to its Dart class.
  final Map<String, String> rootToClass;

  /// Maps a namespace root to the `package:` import of the generated file that
  /// owns its class, so a caller can add the import a reference needs.
  final Map<String, String> rootToImport;

  /// The `ClassName.member` reference for the token at [path].
  String refFor(String path) {
    final ref = tryRefFor(path);
    if (ref == null) {
      throw TokenError('no generated class owns token "$path"', path: path);
    }
    return ref;
  }

  /// The `ClassName.member` reference for the token at [path], or `null` when
  /// no generated class owns it (e.g. the target is not a primitive but another
  /// token that is emitted only as a literal, such as an effects slot).
  String? tryRefFor(String path) {
    final root = _rootForOrNull(path);
    if (root == null) return null;
    final token = tokens[path];
    final override = token == null ? null : _dartNameOverride(token);
    final member = memberName(path, rootPath: root, override: override);
    return '${rootToClass[root]}.$member';
  }

  /// The `package:` import of the generated file that owns [path]'''s class, or
  /// `null` when no generated class owns it.
  String? importFor(String path) {
    final root = _rootForOrNull(path);
    if (root == null) return null;
    return rootToImport[root];
  }

  String? _rootForOrNull(String path) {
    String? best;
    for (final root in rootToClass.keys) {
      if (path == root || path.startsWith('$root.')) {
        if (best == null || root.length > best.length) best = root;
      }
    }
    return best;
  }
}

String? _dartNameOverride(ParsedToken token) =>
    token.extensions[dartNameExtensionKey] as String?;

final _formatter = DartFormatter(
  languageVersion: DartFormatter.latestLanguageVersion,
);

/// Formats [source] with `dart_style`, naming [file] in any failure.
String formatDart(String source, {required String file}) {
  try {
    return _formatter.format(source);
  } on FormatterException catch (e) {
    throw TokenError('generated Dart did not parse: $e', file: file);
  }
}

/// Emits the `.g.dart` class for a scale or colour-primitive token set.
String emitTokenClass(
  GeneratedClass spec,
  List<ParsedToken> tokens, {
  required String sourcePath,
  String? classDescription,
}) {
  final hasColor = tokens.any((t) => t.type == TokenType.color);
  final byPath = <String, ParsedToken>{for (final t in tokens) t.path: t};
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln();
  if (hasColor) {
    buffer
      ..writeln("import 'package:flutter/painting.dart';")
      ..writeln();
  }
  _writeDoc(buffer, classDescription, indent: '');
  buffer.writeln('${spec.classModifier} ${spec.className} {');
  final seen = <String, String>{};
  for (final token in tokens) {
    final name = memberName(
      token.path,
      rootPath: spec.root,
      override: _dartNameOverride(token),
    );
    validateMemberName(name, file: token.file, path: token.path);
    final clash = seen[name];
    if (clash != null) {
      throw TokenError(
        'two tokens map to the same Dart member "$name" in '
        '${spec.className}: "$clash" and "${token.path}". Restructure one '
        'path or add a "$dartNameExtensionKey" override.',
        file: token.file,
        path: token.path,
      );
    }
    seen[name] = token.path;
    _writeDoc(buffer, token.description, indent: '  ');
    buffer.writeln(
      '  static const ${_dartType(token.type)} $name = '
      '${_literal(token, spec: spec, byPath: byPath)};',
    );
  }
  buffer.writeln('}');
  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// Emits the re-export shim kept at the original file path.
String emitReExport(String generatedBaseName, {required String sourcePath}) {
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("export '$generatedBaseName';");
  return formatDart(buffer.toString(), file: sourcePath);
}

/// A single slot's value within a mode, ready to emit, with the optional
/// reasoning comment to place above it.
class SemanticSlotValue {
  /// Creates a [SemanticSlotValue].
  const new({required this.slot, required this.expr, this.description});

  /// The contract slot name (the `FormaThemeExtension` field).
  final String slot;

  /// The Dart expression for this slot's value.
  final String expr;

  /// The slot's `$description`, emitted as `//` comments above the argument.
  final String? description;
}

/// A single mode's slot → value mapping, ready to emit.
class SemanticMember {
  /// Creates a [SemanticMember].
  const new({
    required this.member,
    required this.description,
    required this.slots,
    required this.isConst,
  });

  /// The Dart member name (e.g. `light`).
  final String member;

  /// Dartdoc for the member.
  final String? description;

  /// Ordered slot values.
  final List<SemanticSlotValue> slots;

  /// Whether the whole expression is a compile-time constant.
  final bool isConst;
}

/// Emits the `.g.dart` holder of `FormaThemeExtension` constants for a brand
/// (the legacy colour contract, generated through the legacy mapping).
String emitSemanticHolder(
  SemanticSpec spec, {
  required String sourcePath,
  required String primitivesImport,
  required String classDescription,
  required List<SemanticMember> members,
  required bool needsColorImport,
}) {
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln();
  if (needsColorImport) {
    buffer.writeln("import 'package:flutter/painting.dart';");
  }
  buffer
    ..writeln("import 'package:forma_foundation/forma_foundation.dart';")
    ..writeln("import '$primitivesImport';")
    ..writeln();
  _writeDoc(buffer, classDescription, indent: '');
  buffer.writeln('${spec.classModifier} ${spec.className} {');
  for (final m in members) {
    _writeDoc(buffer, m.description, indent: '  ');
    final keyword = m.isConst ? 'static const' : 'static final';
    // No explicit `const` on the constructor: in a const initializer it is
    // implied, and an explicit one trips `unnecessary_const`.
    buffer.writeln(
      '  $keyword FormaThemeExtension ${m.member} = FormaThemeExtension(',
    );
    // When the holder member is `static final` (a derived mix forced it off
    // `const`), a plain `Color(0x…)` literal argument is no longer in a const
    // context, so it needs an explicit `const` to satisfy
    // `prefer_const_constructors`.
    for (final slot in m.slots) {
      _writeLineComment(buffer, slot.description, indent: '    ');
      buffer.writeln('    ${slot.slot}: ${_leaf(slot.expr, m.isConst)},');
    }
    buffer.writeln('  );');
  }
  buffer.writeln('}');
  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// A single mode's v4 colour values, keyed by dotted v4 token path.
class ColorsMember {
  /// Creates a [ColorsMember].
  const new({
    required this.member,
    required this.description,
    required this.isConst,
    required this.exprByPath,
    this.descByPath = const <String, String>{},
  });

  /// The Dart member name (e.g. `light`).
  final String member;

  /// Dartdoc for the member.
  final String? description;

  /// Whether the whole expression is a compile-time constant.
  final bool isConst;

  /// v4 token path → Dart expression.
  final Map<String, String> exprByPath;

  /// v4 token path → its `$description` (emitted as a `//` comment), if any.
  final Map<String, String> descByPath;
}

/// Emits the `.g.dart` holder of `FormaColors` constants for a brand (the v4
/// contract). Structure follows [contract]'s groups/tokens/tones.
String emitColorsHolder(
  ColorContract contract, {
  required String className,
  required String classModifier,
  required String sourcePath,
  required String primitivesImport,
  required String classDescription,
  required List<ColorsMember> members,
  required bool needsColorImport,
}) {
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln();
  if (needsColorImport) {
    buffer.writeln("import 'package:flutter/painting.dart';");
  }
  buffer
    ..writeln("import 'package:forma_foundation/forma_foundation.dart';")
    ..writeln("import '$primitivesImport';")
    ..writeln();
  _writeDoc(buffer, classDescription, indent: '');
  buffer.writeln('$classModifier $className {');
  for (final m in members) {
    _writeDoc(buffer, m.description, indent: '  ');
    final keyword = m.isConst ? 'static const' : 'static final';
    buffer.writeln(
      '  $keyword ${contract.rootClass} ${m.member} = '
      '${contract.rootClass}(',
    );
    for (final group in contract.groups) {
      // `const` is placed at the outermost level that is itself a compile-time
      // constant. When the member is `static const`, every nested constructor
      // is already in a const context. When it is `static final` (a mix forced
      // it off `const`), a fully-constant group (or, within a non-const
      // feedback group, a fully-constant tone) is marked `const` on its own, so
      // the generated code satisfies `prefer_const_constructors` whether the
      // mix sits in a plain group, a single feedback tone, or a v4-only token.
      final groupConst = !m.isConst && _groupIsConst(group, m.exprByPath);
      final groupCtx = m.isConst || groupConst;
      final gp = groupConst ? 'const ' : '';
      buffer.writeln('    ${group.field}: $gp${group.className}(');
      if (group.isFeedback) {
        for (final token in group.tokens) {
          final toneConst =
              !groupCtx && _toneIsConst(group, token, m.exprByPath);
          final toneCtx = groupCtx || toneConst;
          final tp = toneConst ? 'const ' : '';
          buffer.writeln('      ${token.name}: $tp${group.toneClass}(');
          for (final tone in group.tones) {
            final path = '${group.field}.${token.name}.${tone.name}';
            _writeLineComment(buffer, m.descByPath[path], indent: '        ');
            buffer.writeln(
              '        ${tone.name}: ${_leaf(m.exprByPath[path]!, toneCtx)},',
            );
          }
          buffer.writeln('      ),');
        }
      } else {
        for (final token in group.tokens) {
          final path = '${group.field}.${token.name}';
          _writeLineComment(buffer, m.descByPath[path], indent: '      ');
          buffer.writeln(
            '      ${token.name}: ${_leaf(m.exprByPath[path]!, groupCtx)},',
          );
        }
      }
      buffer.writeln('    ),');
    }
    buffer.writeln('  );');
  }
  buffer.writeln('}');
  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// Wraps a leaf colour expression in `const` when it is a const-constructible
/// literal (`Color(0x…)`) that would otherwise sit outside a const context (so
/// `prefer_const_constructors` stays satisfied). References and `Color.lerp`
/// are left untouched.
String _leaf(String expr, bool inConstContext) {
  if (!inConstContext && expr.startsWith('Color(0x')) return 'const $expr';
  return expr;
}

/// Whether every token in [group] is a const-constructible value (no
/// `Color.lerp` mix), so its nested constructor can be marked `const` inside a
/// non-const holder member.
bool _groupIsConst(ColorGroup group, Map<String, String> exprByPath) {
  for (final path in group.paths) {
    if (exprByPath[path]?.contains('Color.lerp(') ?? false) return false;
  }
  return true;
}

/// Whether a single feedback [token]'s tone-triple is const-constructible (no
/// `Color.lerp` mix among its tones), so its `FormaFeedbackTone(...)` can be
/// marked `const` inside a non-const feedback group.
bool _toneIsConst(
  ColorGroup group,
  ColorTokenDef token,
  Map<String, String> exprByPath,
) {
  for (final tone in group.tones) {
    final path = '${group.field}.${token.name}.${tone.name}';
    if (exprByPath[path]?.contains('Color.lerp(') ?? false) return false;
  }
  return true;
}

/// A field on a generated contract class: its name, Dart type and dartdoc, and
/// whether the type is a nested contract class (which lerps via its own
/// `lerp`) rather than a plain `Color` (which lerps via `Color.lerp`).
class _ClassField {
  const new(this.name, this.type, this.description, {this.isNested = false});

  final String name;
  final String type;
  final String description;
  final bool isNested;
}

/// Emits `forma_colors.g.dart`: the `FormaColors` root plus one class per group
/// (and the feedback tone class). Each is an immutable `final class` with a
/// const constructor of required named parameters, `copyWith`, a `lerp`
/// factory, and `==`/`hashCode`. The root also carries a `fromLegacy` factory.
String emitColorContractClasses(
  ColorContract contract, {
  required String sourcePath,
  required String foundationPackage,
}) {
  final note = _constructorNote(contract.rootClass);
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("import 'package:flutter/foundation.dart';")
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln(
      "import 'package:$foundationPackage/src/theme/forma_theme_extension.dart';",
    )
    ..writeln();

  // The feedback tone class first (groups reference it).
  for (final group in contract.groups) {
    if (!group.isFeedback) continue;
    _emitValueClass(
      buffer,
      className: group.toneClass!,
      description: group.toneDescription ?? 'A status tone.',
      note: note,
      fields: <_ClassField>[
        for (final tone in group.tones)
          _ClassField(tone.name, 'Color', tone.description),
      ],
    );
  }

  // One class per group.
  for (final group in contract.groups) {
    if (group.isFeedback) {
      _emitValueClass(
        buffer,
        className: group.className,
        description: group.description,
        note: note,
        fields: <_ClassField>[
          for (final token in group.tokens)
            _ClassField(
              token.name,
              group.toneClass!,
              token.description,
              isNested: true,
            ),
        ],
      );
    } else {
      _emitValueClass(
        buffer,
        className: group.className,
        description: group.description,
        note: note,
        fields: <_ClassField>[
          for (final token in group.tokens)
            _ClassField(token.name, 'Color', token.description),
        ],
      );
    }
  }

  // The root FormaColors, with the fromLegacy factory.
  _emitValueClass(
    buffer,
    className: contract.rootClass,
    description: contract.rootDescription ?? 'The Forma v4 colour contract.',
    note: note,
    extraConstructor: _buildFromLegacyFactory(contract),
    fields: <_ClassField>[
      for (final group in contract.groups)
        _ClassField(
          group.field,
          group.className,
          group.description,
          isNested: true,
        ),
    ],
  );

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// The shared dartdoc note (appended to every generated contract class) that
/// states the constructor-compatibility contract truthfully.
String _constructorNote(String rootClass) =>
    'Constructed by brand packages and by [$rootClass.fromLegacy]. Adding a '
    'token or field is a minor-version change that requires every direct '
    'constructor call to pass it, so prefer starting from a brand holder and '
    'using [copyWith] over calling the constructor directly.';

/// Builds the `FormaColors.fromLegacy(FormaThemeExtension legacy)` factory,
/// filling each v4 token from the legacy slot the contract maps it to (or, for
/// a v4-only token, from its `legacyFallback`), reading the `resolved*` getter
/// for an optional slot.
String _buildFromLegacyFactory(ColorContract contract) {
  final buffer = StringBuffer();
  void ln([String line = '']) => buffer.writeln(line);

  ln(
    '  /// Creates a [${contract.rootClass}] from a legacy '
    '[FormaThemeExtension].',
  );
  ln('  ///');
  ln('  /// Maps each v4 token to the legacy slot the contract pairs it with');
  ln('  /// (reading the `resolved*` getter for an optional slot), and fills');
  ln('  /// each v4-only token from its declared `legacyFallback`. Lets');
  ln('  /// `context.forma` work for a theme built from the legacy contract');
  ln('  /// alone.');
  ln('  factory fromLegacy(FormaThemeExtension legacy) {');
  ln('    return ${contract.rootClass}(');
  for (final group in contract.groups) {
    ln('      ${group.field}: ${group.className}(');
    if (group.isFeedback) {
      for (final token in group.tokens) {
        ln('        ${token.name}: ${group.toneClass}(');
        for (final tone in group.tones) {
          final path = '${group.field}.${token.name}.${tone.name}';
          ln('          ${tone.name}: ${contract.legacyExprFor(path)},');
        }
        ln('        ),');
      }
    } else {
      for (final token in group.tokens) {
        final path = '${group.field}.${token.name}';
        ln('        ${token.name}: ${contract.legacyExprFor(path)},');
      }
    }
    ln('      ),');
  }
  ln('    );');
  ln('  }');
  return buffer.toString();
}

void _emitValueClass(
  StringBuffer buffer, {
  required String className,
  required String description,
  required String note,
  required List<_ClassField> fields,
  String? extraConstructor,
}) {
  // A local sink keeps every line a plain function call (not a repeated
  // `buffer.writeln`), so the generated classes stay cascade-lint clean.
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, '$description\n\n$note', indent: '');
  ln('@immutable');
  ln('final class $className {');

  // Constructor.
  ln('  /// Creates a [$className].');
  ln('  const new({');
  for (final f in fields) {
    ln('    required this.${f.name},');
  }
  ln('  });');
  if (extraConstructor != null) {
    ln();
    buffer.write(extraConstructor);
  }
  ln();

  // lerp factory (a constructor, so it is declared before the fields to
  // satisfy `sort_constructors_first`; the class name is omitted per the
  // declaring-constructor syntax, so call it as `$className.lerp`).
  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  factory lerp($className a, $className b, double t) {');
  ln('    return $className(');
  for (final f in fields) {
    if (f.isNested) {
      ln('      ${f.name}: ${f.type}.lerp(a.${f.name}, b.${f.name}, t),');
    } else {
      ln('      ${f.name}: Color.lerp(a.${f.name}, b.${f.name}, t)!,');
    }
  }
  ln('    );');
  ln('  }');
  ln();

  // Fields.
  for (final f in fields) {
    _writeDoc(buffer, f.description, indent: '  ');
    ln('  final ${f.type} ${f.name};');
    ln();
  }

  // copyWith.
  ln('  /// Returns a copy with the given fields replaced.');
  ln('  $className copyWith({');
  for (final f in fields) {
    ln('    ${f.type}? ${f.name},');
  }
  ln('  }) {');
  ln('    return $className(');
  for (final f in fields) {
    ln('      ${f.name}: ${f.name} ?? this.${f.name},');
  }
  ln('    );');
  ln('  }');
  ln();

  // ==.
  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $className');
  for (final f in fields) {
    final last = f == fields.last;
    ln('        && other.${f.name} == ${f.name}${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  // hashCode.
  ln('  @override');
  ln('  int get hashCode =>');
  ln('      Object.hash(${fields.map((f) => f.name).join(', ')});');
  ln('}');
  ln();
}

String _header(String sourcePath) =>
    '// GENERATED by tools/forma_tokens — do not edit by hand.\n'
    '// Source: $sourcePath\n'
    '// Regenerate with: melos run tokens:build';

/// Writes [doc] as dartdoc at [indent], word-wrapping each line so that no
/// generated comment line exceeds the 80-column limit.
void _writeDoc(StringBuffer buffer, String? doc, {required String indent}) {
  _writeWrapped(buffer, doc, indent: indent, prefix: '/// ');
}

/// Writes [doc] as `//` line comments at [indent], word-wrapped to 80 columns.
void _writeLineComment(
  StringBuffer buffer,
  String? doc, {
  required String indent,
}) {
  _writeWrapped(buffer, doc, indent: indent, prefix: '// ');
}

void _writeWrapped(
  StringBuffer buffer,
  String? doc, {
  required String indent,
  required String prefix,
}) {
  if (doc == null || doc.isEmpty) return;
  // Normalise line endings first: a lone CR (or a CRLF) left inside a comment
  // acts as a line terminator in the generated Dart and would break the file
  // (the rest of the "comment" becomes code). Split only after normalising.
  final normalised = doc.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final width = 80 - indent.length - prefix.length;
  final blank = '$indent${prefix.trimRight()}';
  for (final paragraph in normalised.split('\n')) {
    if (paragraph.isEmpty) {
      buffer.writeln(blank);
      continue;
    }
    final words = paragraph.split(RegExp(' +'));
    var line = '';
    for (final word in words) {
      if (line.isEmpty) {
        line = word;
      } else if (line.length + 1 + word.length <= width) {
        line = '$line $word';
      } else {
        buffer.writeln('$indent$prefix$line');
        line = word;
      }
    }
    if (line.isNotEmpty) buffer.writeln('$indent$prefix$line');
  }
}

String _dartType(TokenType type) => switch (type) {
  TokenType.color => 'Color',
  TokenType.dimension => 'double',
  TokenType.duration => 'Duration',

  // fontWeight/fontFamily/typography/shadow/cubicBezier tokens are not emitted
  // as plain token-class members; they drive the FormaTypeScale /
  // FormaElevation / FormaMotion / FormaComponents contracts and per-brand
  // holders instead.
  TokenType.fontWeight ||
  TokenType.fontFamily ||
  TokenType.typography ||
  TokenType.shadow ||
  TokenType.cubicBezier => throw TokenError(
    'internal: ${type.wire} tokens are not emitted as a plain token class',
  ),
};

String _literal(
  ParsedToken token, {
  required GeneratedClass spec,
  required Map<String, ParsedToken> byPath,
}) {
  final value = token.value;
  if (value == null) {
    // An alias token: emit a reference to the member of the same class.
    return _aliasReference(token, spec: spec, byPath: byPath);
  }
  return switch (value) {
    ColorValue() => colorLiteral(value),
    DimensionValue() => numLiteral(value.value),
    DurationValue() => 'Duration(milliseconds: ${value.milliseconds})',
    FontWeightValue() ||
    FontFamilyValue() ||
    TypographyValue() ||
    ShadowValue() ||
    CubicBezierValue() => throw TokenError(
      'internal: ${value.type.wire} tokens are not emitted as a plain token '
      'class member',
      file: token.file,
      path: token.path,
    ),
  };
}

String _aliasReference(
  ParsedToken token, {
  required GeneratedClass spec,
  required Map<String, ParsedToken> byPath,
}) {
  final target = token.alias!.target;
  final withinClass = target == spec.root || target.startsWith('${spec.root}.');
  if (!withinClass) {
    throw TokenError(
      'alias "{$target}" crosses namespaces: a primitives/scale file may only '
      'alias within its own class (${spec.className}). A brand must not depend '
      'on another brand.',
      file: token.file,
      path: token.path,
    );
  }
  final targetToken = byPath[target];
  if (targetToken == null) {
    throw TokenError(
      'dangling alias: "{$target}" references a token that does not exist in '
      '${spec.className}',
      file: token.file,
      path: token.path,
    );
  }
  return memberName(
    target,
    rootPath: spec.root,
    override: _dartNameOverride(targetToken),
  );
}

/// A single typography role's generated `TextStyle`, ready to emit, with the
/// concrete family string, owning package and height expression resolved.
class TypeStyleValue {
  /// Creates a [TypeStyleValue].
  const new({
    required this.role,
    required this.family,
    required this.package,
    required this.fontSize,
    required this.fontWeight,
    required this.weightAxis,
    required this.packageScoped,
    this.letterSpacing,
    this.heightExpr,
  });

  /// The role name (the `FormaTypeScale` field).
  final String role;

  /// The concrete font family string (e.g. `Inter`, `DM Sans`).
  final String family;

  /// The owning package the font asset is bundled in.
  final String package;

  /// Font size in logical pixels.
  final double fontSize;

  /// OpenType weight (100..900, multiple of 100).
  final int fontWeight;

  /// Whether this family opts into a `wght` `FontVariation` alongside
  /// `fontWeight` (see `com.forma.weightAxis`).
  final bool weightAxis;

  /// Whether this style is emitted with a separate `package:` argument
  /// (`fontFamily: '<Family>', package: '<package>'`) rather than the
  /// resolved `packages/<package>/<Family>` name (see
  /// `com.forma.packageScoped`).
  final bool packageScoped;

  /// Optional tracking in logical pixels.
  final double? letterSpacing;

  /// Optional `TextStyle.height` expression (e.g. `44 / 40`, or a bare
  /// multiple), already resolved by the pipeline; `null` for no height.
  final String? heightExpr;
}

/// A single-quoted Dart string literal for [value].
///
/// Escapes the characters that would otherwise break the literal or inject an
/// interpolation (`\`, `$`, `'`, and the common control characters), so an
/// arbitrary family name (e.g. `O'Neil Sans`, `Inter$x`) always emits valid
/// Dart rather than failing late as "generated Dart did not parse".
String dartStringLiteral(String value) {
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll(r'$', r'\$')
      .replaceAll("'", r"\'")
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r')
      .replaceAll('\t', r'\t');
  return "'$escaped'";
}

/// Emits a `TextStyle(...)` literal for one typography role.
///
/// By default the family is emitted as the fully-resolved string
/// `packages/<brand package>/<Family>` with **no** `package:` argument. That is
/// exactly the string Flutter's `TextStyle` constructor computes from a
/// `fontFamily` + `package` pair, so rendering is identical — but because the
/// package is not stored separately, a later `copyWith(fontFamily:)` or a
/// `TextStyle(fontFamily:)` merged on top replaces the family cleanly instead
/// of being re-prefixed with the package. When the family opts into
/// `com.forma.packageScoped`, the style is instead emitted as
/// `fontFamily: '<Family>', package: '<brand package>'`, so a bare family named
/// later on top of the style resolves inside the brand package. Emits a `wght`
/// `FontVariation` next to `fontWeight` only when the family opts in via the
/// `weightAxis` flag.
String _textStyleLiteral(TypeStyleValue v) {
  final buffer = StringBuffer('TextStyle(');
  if (v.packageScoped) {
    buffer
      ..write('fontFamily: ${dartStringLiteral(v.family)}, ')
      ..write('package: ${dartStringLiteral(v.package)}, ');
  } else {
    final resolvedFamily = 'packages/${v.package}/${v.family}';
    buffer.write('fontFamily: ${dartStringLiteral(resolvedFamily)}, ');
  }
  buffer.write('fontSize: ${numLiteral(v.fontSize)}, ');
  if (v.heightExpr != null) {
    buffer.write('height: ${v.heightExpr}, ');
  }
  buffer.write('fontWeight: FontWeight.w${v.fontWeight}, ');
  if (v.weightAxis) {
    buffer.write(
      "fontVariations: <FontVariation>[FontVariation('wght', "
      '${v.fontWeight})], ',
    );
  }
  if (v.letterSpacing != null) {
    buffer.write('letterSpacing: ${numLiteral(v.letterSpacing!)}, ');
  }
  buffer.write(')');
  return buffer.toString();
}

/// Emits `forma_type_scale.g.dart`: the `FormaTypeScale` contract class. An
/// immutable `final class` with a const constructor of required named
/// `TextStyle` parameters, `copyWith`, a `lerp` factory (per-role
/// `TextStyle.lerp`), `==`/`hashCode`, a `fromLegacy` factory and a
/// `toLegacy` method bridging the legacy `FormaTypographyExtension`.
String emitTypeScaleContract(
  TypographyContract contract, {
  required String sourcePath,
  required String foundationPackage,
}) {
  final cls = contract.rootClass;
  final roles = contract.roles;
  final note =
      'Constructed by brand packages and by [$cls.fromLegacy]. Adding a role '
      'is a minor-version change that requires every direct constructor call '
      'to pass it, so prefer starting from a brand scale and using [copyWith] '
      'over calling the constructor directly.';

  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("import 'package:flutter/foundation.dart';")
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln(
      "import 'package:$foundationPackage/src/theme/forma_typography_extension.dart';",
    )
    ..writeln();
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(
    buffer,
    '${contract.rootDescription ?? 'The Forma v4 type scale.'}'
    '\n\n$note',
    indent: '',
  );
  ln('@immutable');
  ln('final class $cls {');

  // Constructor.
  ln('  /// Creates a [$cls].');
  ln('  const new({');
  for (final r in roles) {
    ln('    required this.${r.name},');
  }
  ln('  });');
  ln();

  // fromLegacy factory.
  ln('  /// Creates a [$cls] from a legacy [FormaTypographyExtension].');
  ln('  ///');
  ln(
    '  /// Maps each role to the legacy slot the contract pairs it with, so a',
  );
  ln('  /// theme built from the legacy extension alone still exposes the v4');
  ln('  /// scale via `context.forma.typography`.');
  ln('  factory fromLegacy(FormaTypographyExtension legacy) {');
  ln('    return $cls(');
  for (final r in roles) {
    ln('      ${r.name}: legacy.${r.legacy},');
  }
  ln('    );');
  ln('  }');
  ln();

  // lerp factory.
  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  factory lerp($cls a, $cls b, double t) {');
  ln('    return $cls(');
  for (final r in roles) {
    ln('      ${r.name}: TextStyle.lerp(a.${r.name}, b.${r.name}, t)!,');
  }
  ln('    );');
  ln('  }');
  ln();

  // Fields.
  for (final r in roles) {
    _writeDoc(buffer, r.description, indent: '  ');
    ln('  final TextStyle ${r.name};');
    ln();
  }

  // copyWith.
  ln('  /// Returns a copy with the given roles replaced.');
  ln('  $cls copyWith({');
  for (final r in roles) {
    ln('    TextStyle? ${r.name},');
  }
  ln('  }) {');
  ln('    return $cls(');
  for (final r in roles) {
    ln('      ${r.name}: ${r.name} ?? this.${r.name},');
  }
  ln('    );');
  ln('  }');
  ln();

  // toLegacy.
  ln(
    '  /// Projects this scale back onto the legacy [FormaTypographyExtension]',
  );
  ln('  /// slots, for themes and the engine scaffolding that still read the');
  ln('  /// extension.');
  ln('  FormaTypographyExtension toLegacy() {');
  ln('    return FormaTypographyExtension(');
  for (final r in roles) {
    ln('      ${r.legacy}: ${r.name},');
  }
  ln('    );');
  ln('  }');
  ln();

  // ==.
  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $cls');
  for (final r in roles) {
    final last = r == roles.last;
    ln('        && other.${r.name} == ${r.name}${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  // hashCode.
  final roleNames = roles.map((r) => r.name).join(', ');
  ln('  @override');
  ln('  int get hashCode =>');
  ln('      Object.hashAll(<Object?>[$roleNames]);');
  ln('}');

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// Emits a per-brand `FormaTypeScale` holder (e.g. `PfTypeScale`) carrying the
/// brand's single `scale`. Each role's `TextStyle` resolves from the brand's
/// bundled fonts via `package:`.
String emitTypeScaleHolder(
  TypographyContract contract, {
  required String className,
  required String classModifier,
  required String sourcePath,
  required String foundationImport,
  required String classDescription,
  required List<TypeStyleValue> styles,
}) {
  final byRole = <String, TypeStyleValue>{for (final s in styles) s.role: s};
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln("import '$foundationImport';")
    ..writeln();
  _writeDoc(buffer, classDescription, indent: '');
  buffer
    ..writeln('$classModifier $className {')
    ..writeln('  /// The $className type scale.')
    ..writeln(
      '  static const ${contract.rootClass} scale = '
      '${contract.rootClass}(',
    );
  for (final role in contract.roles) {
    final v = byRole[role.name]!;
    buffer.writeln('    ${role.name}: ${_textStyleLiteral(v)},');
  }
  buffer
    ..writeln('  );')
    ..writeln('}');
  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// Emits `forma_shape.g.dart`: the `FormaShape` and `FormaDensity` contract
/// classes plus the `FormaDensityMode` enum. Each class is an immutable
/// `final class` with a const constructor of required named parameters,
/// `copyWith`, a `lerp` factory, `==`/`hashCode`, and the `fromLegacy`/
/// `toLegacy` bridges to the legacy `FormaShapeExtension`.
String emitShapeContract(
  ShapeContract contract, {
  required String sourcePath,
  required String foundationPackage,
}) {
  final shapeNote = _constructorNote(contract.shapeClass);
  final densityNote = _constructorNote(contract.densityClass);

  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("import 'dart:ui' show lerpDouble;")
    ..writeln()
    ..writeln("import '${contract.foundationImport}';")
    ..writeln("import 'package:material_ui/material_ui.dart';")
    ..writeln();
  void ln([String line = '']) => buffer.writeln(line);

  // The FormaDensityMode enum.
  _writeDoc(buffer, contract.modeEnumDescription, indent: '');
  ln('enum ${contract.modeEnum} {');
  for (final value in contract.modeValues) {
    final last = value == contract.modeValues.last;
    _writeDoc(buffer, value.description, indent: '  ');
    ln('  ${value.name}${last ? ';' : ','}');
    if (!last) ln();
  }
  ln('}');
  ln();

  _emitShapeClass(buffer, contract, note: shapeNote);
  ln();
  _emitDensityClass(buffer, contract, note: densityNote);

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

void _emitShapeClass(
  StringBuffer buffer,
  ShapeContract c, {
  required String note,
}) {
  final cls = c.shapeClass;
  final radii = c.radii;
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, '${c.shapeDescription}\n\n$note', indent: '');
  ln('@immutable');
  ln('final class $cls {');

  // Constructor.
  ln('  /// Creates a [$cls].');
  ln('  const new({');
  for (final s in radii) {
    ln('    required this.${s.name},');
  }
  ln('  });');
  ln();

  // fromLegacy.
  ln('  /// Creates a [$cls] from a legacy [FormaShapeExtension].');
  ln('  ///');
  ln(
    '  /// Fills each radius from the legacy field the contract pairs it with,',
  );
  ln(
    '  /// so a theme built from the legacy extension alone still exposes the',
  );
  ln('  /// v4 shape via `context.forma.shape`.');
  ln('  factory fromLegacy(FormaShapeExtension legacy) {');
  ln('    return $cls(');
  for (final s in radii) {
    ln('      ${s.name}: legacy.${s.legacy},');
  }
  ln('    );');
  ln('  }');
  ln();

  // lerp.
  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  factory lerp($cls a, $cls b, double t) {');
  ln('    return $cls(');
  for (final s in radii) {
    ln('      ${s.name}: lerpDouble(a.${s.name}, b.${s.name}, t)!,');
  }
  ln('    );');
  ln('  }');
  ln();

  // Fields.
  for (final s in radii) {
    _writeDoc(buffer, s.description, indent: '  ');
    ln('  final double ${s.name};');
    ln();
  }

  // toLegacy (combines with density, since the legacy extension spans both).
  ln('  /// Projects this shape and [density] back onto the legacy');
  ln(
    '  /// [FormaShapeExtension], for themes and the engine scaffolding that read it.',
  );
  ln('  FormaShapeExtension toLegacy(${c.densityClass} density) {');
  ln('    return FormaShapeExtension(');
  for (final s in radii) {
    ln('      ${s.legacy}: ${s.name},');
  }
  for (final s in c.sizes) {
    ln('      ${s.legacy}: density.${s.name},');
  }
  ln('      ${c.fullWidthLegacy}: density.${c.fullWidthName},');
  ln('      ${c.modeLegacy}: density.visualDensity,');
  ln('    );');
  ln('  }');
  ln();

  // copyWith.
  ln('  /// Returns a copy with the given radii replaced.');
  ln('  $cls copyWith({');
  for (final s in radii) {
    ln('    double? ${s.name},');
  }
  ln('  }) {');
  ln('    return $cls(');
  for (final s in radii) {
    ln('      ${s.name}: ${s.name} ?? this.${s.name},');
  }
  ln('    );');
  ln('  }');
  ln();

  // ==.
  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $cls');
  for (final s in radii) {
    final last = s == radii.last;
    ln('        && other.${s.name} == ${s.name}${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  // hashCode.
  ln('  @override');
  ln('  int get hashCode =>');
  ln('      Object.hash(${radii.map((s) => s.name).join(', ')});');
  ln('}');
}

void _emitDensityClass(
  StringBuffer buffer,
  ShapeContract c, {
  required String note,
}) {
  final cls = c.densityClass;
  final sizes = c.sizes;
  final mode = c.modeName;
  final flag = c.fullWidthName;
  // Field order: mode, sizes..., fullWidthButtons.
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, '${c.densityDescription}\n\n$note', indent: '');
  ln('@immutable');
  ln('final class $cls {');

  // Constructor.
  ln('  /// Creates a [$cls].');
  ln('  const new({');
  ln('    required this.$mode,');
  for (final s in sizes) {
    ln('    required this.${s.name},');
  }
  ln('    required this.$flag,');
  ln('  });');
  ln();

  // fromLegacy.
  ln('  /// Creates a [$cls] from a legacy [FormaShapeExtension].');
  ln('  ///');
  ln('  /// Fills each slot from the legacy field the contract pairs it with,');
  ln(
    '  /// so a theme built from the legacy extension alone still exposes the',
  );
  ln('  /// v4 density via `context.forma.density`.');
  ln('  ///');
  ln('  /// The mapping of `${c.modeLegacy}` to `$mode` is lossy: any');
  ln('  /// `VisualDensity` the contract does not name maps to');
  ln('  /// [${c.modeEnum}.${c.modeDefault}], so a legacy extension whose');
  ln("  /// density is outside the contract's modes does not round-trip.");
  ln('  factory fromLegacy(FormaShapeExtension legacy) {');
  ln('    return $cls(');
  ln('      $mode: _${mode}FromLegacy(legacy.${c.modeLegacy}),');
  for (final s in sizes) {
    ln('      ${s.name}: legacy.${s.legacy},');
  }
  ln('      $flag: legacy.${c.fullWidthLegacy},');
  ln('    );');
  ln('  }');
  ln();

  // lerp.
  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  factory lerp($cls a, $cls b, double t) {');
  ln('    return $cls(');
  ln('      $mode: t < 0.5 ? a.$mode : b.$mode,');
  for (final s in sizes) {
    ln('      ${s.name}: lerpDouble(a.${s.name}, b.${s.name}, t)!,');
  }
  ln('      $flag: t < 0.5 ? a.$flag : b.$flag,');
  ln('    );');
  ln('  }');
  ln();

  // Fields.
  _writeDoc(buffer, c.modeDescription, indent: '  ');
  ln('  final ${c.modeEnum} $mode;');
  ln();
  for (final s in sizes) {
    _writeDoc(buffer, s.description, indent: '  ');
    ln('  final double ${s.name};');
    ln();
  }
  _writeDoc(buffer, c.fullWidthDescription, indent: '  ');
  ln('  final bool $flag;');
  ln();

  // visualDensity getter.
  ln('  /// The Material [VisualDensity] for [$mode].');
  ln('  VisualDensity get visualDensity => switch ($mode) {');
  for (final value in c.modeValues) {
    ln(
      '    ${c.modeEnum}.${value.name} => '
      'VisualDensity.${value.visualDensity},',
    );
  }
  ln('  };');
  ln();

  // copyWith.
  ln('  /// Returns a copy with the given slots replaced.');
  ln('  $cls copyWith({');
  ln('    ${c.modeEnum}? $mode,');
  for (final s in sizes) {
    ln('    double? ${s.name},');
  }
  ln('    bool? $flag,');
  ln('  }) {');
  ln('    return $cls(');
  ln('      $mode: $mode ?? this.$mode,');
  for (final s in sizes) {
    ln('      ${s.name}: ${s.name} ?? this.${s.name},');
  }
  ln('      $flag: $flag ?? this.$flag,');
  ln('    );');
  ln('  }');
  ln();

  // ==.
  final allFields = <String>[mode, for (final s in sizes) s.name, flag];
  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $cls');
  for (final f in allFields) {
    final last = f == allFields.last;
    ln('        && other.$f == $f${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  // hashCode.
  ln('  @override');
  ln('  int get hashCode => Object.hash(${allFields.join(', ')});');
  ln();

  // Private reverse mode mapping (VisualDensity -> mode), for fromLegacy.
  ln('  static ${c.modeEnum} _${mode}FromLegacy(VisualDensity density) {');
  for (final value in c.modeValues) {
    if (value.name == c.modeDefault) continue;
    ln('    if (density == VisualDensity.${value.visualDensity}) {');
    ln('      return ${c.modeEnum}.${value.name};');
    ln('    }');
  }
  ln('    return ${c.modeEnum}.${c.modeDefault};');
  ln('  }');
  ln('}');
}

/// Emits a per-brand shape/density holder (e.g. `PfShape`) carrying the brand's
/// single `shape` ([ShapeContract.shapeClass]) and `density`
/// ([ShapeContract.densityClass]) constants.
String emitShapeHolder(
  ShapeContract contract, {
  required String className,
  required String classModifier,
  required String sourcePath,
  required String foundationImport,
  required String classDescription,
  required Map<String, String> radiusExprByName,
  required String modeExpr,
  required Map<String, String> sizeExprByName,
  required String fullWidthExpr,
}) {
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("import '$foundationImport';")
    ..writeln();
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, classDescription, indent: '');
  ln('$classModifier $className {');

  // shape.
  ln('  /// The $className shape.');
  ln('  static const ${contract.shapeClass} shape = ${contract.shapeClass}(');
  for (final s in contract.radii) {
    ln('    ${s.name}: ${radiusExprByName[s.name]},');
  }
  ln('  );');
  ln();

  // density.
  ln('  /// The $className density.');
  ln(
    '  static const ${contract.densityClass} density = '
    '${contract.densityClass}(',
  );
  ln('    ${contract.modeName}: $modeExpr,');
  for (final s in contract.sizes) {
    ln('    ${s.name}: ${sizeExprByName[s.name]},');
  }
  ln('    ${contract.fullWidthName}: $fullWidthExpr,');
  ln('  );');

  ln('}');
  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// The `Color` literal for a shadow colour, preserving the authored alpha
/// exactly.
///
/// A colour whose authored opacity is byte-exact (equal to `alphaByte / 255`)
/// emits the compact `Color(0xAARRGGBB)`. A fractional opacity (e.g. Gestalar's
/// `0.06`, which is **not** `15 / 255`) emits `Color.fromRGBO(r, g, b, opacity)`
/// so the stored alpha float — and thus the rendered shadow — matches the
/// authored value byte-for-byte, the way `Color.fromRGBO` does and `Color(int)`
/// cannot (the latter stores `alphaByte / 255`).
String shadowColorLiteral(ColorValue v) {
  if (v.alphaComponent == v.alpha / 255.0) {
    return colorLiteral(v);
  }
  return 'Color.fromRGBO(${v.red}, ${v.green}, ${v.blue}, '
      '${numLiteral(v.alphaComponent)})';
}

/// A `<BoxShadow>[...]` list literal for a [ShadowValue]'s layers. Always used
/// in a const context, so the inner `BoxShadow`/`Offset`/`Color` constructors
/// are implicitly const. `spreadRadius` is emitted only when non-zero (the
/// `BoxShadow` default is `0`), matching the hand-written component shadows.
String boxShadowListLiteral(ShadowValue v) {
  final buffer = StringBuffer('<BoxShadow>[');
  for (final layer in v.layers) {
    buffer
      ..write('BoxShadow(color: ${shadowColorLiteral(layer.color)}, ')
      ..write(
        'offset: Offset(${numLiteral(layer.offsetX)}, '
        '${numLiteral(layer.offsetY)}), ',
      )
      ..write('blurRadius: ${numLiteral(layer.blur)}');
    if (layer.spread != 0) {
      buffer.write(', spreadRadius: ${numLiteral(layer.spread)}');
    }
    buffer.write('), ');
  }
  buffer.write(']');
  return buffer.toString();
}

/// A `Cubic(x1, y1, x2, y2)` literal for a [CubicBezierValue], typed as a
/// `Curve` where it is stored.
String cubicLiteral(CubicBezierValue v) =>
    'Cubic(${numLiteral(v.x1)}, ${numLiteral(v.y1)}, ${numLiteral(v.x2)}, '
    '${numLiteral(v.y2)})';

/// Emits `forma_effects.g.dart`: the `FormaElevation` and `FormaMotion`
/// contract classes. Each is an immutable `final class` with a const
/// constructor of required named parameters, `copyWith`, a `lerp` factory and
/// `==`/`hashCode`. There is no legacy `forma_foundation` extension to bridge,
/// so neither class has a `fromLegacy`/`toLegacy`.
String emitEffectsContract(
  EffectsContract contract, {
  required String sourcePath,
}) {
  String note(String cls) =>
      'Constructed by brand packages and the generated '
      '${contract.defaultsClass}. Adding a token or field is a minor-version '
      'change that requires every direct constructor call to pass it, so '
      'prefer starting from a brand holder (or $cls values from a theme) and '
      'using [copyWith] over calling the constructor directly.';

  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln()
    ..writeln("import 'dart:ui' show lerpDouble;")
    ..writeln()
    ..writeln("import 'package:flutter/foundation.dart';")
    ..writeln("import 'package:material_ui/material_ui.dart';")
    ..writeln();
  void ln([String line = '']) => buffer.writeln(line);

  // FormaElevation.
  final eCls = contract.elevationClass;
  final levels = contract.levels;

  _writeDoc(
    buffer,
    '${contract.elevationDescription}\n\n${note(eCls)}',
    indent: '',
  );
  ln('@immutable');
  ln('final class $eCls {');
  ln('  /// Creates a [$eCls].');
  ln('  const new({');
  for (final s in levels) {
    ln('    required this.${s.name},');
  }
  ln('  });');
  ln();
  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  ///');
  ln('  /// Each level interpolates with [BoxShadow.lerpList], which pads the');
  ln('  /// shorter layer list with zero-size shadows, so two levels with a');
  ln('  /// different number of layers still blend smoothly.');
  ln('  factory lerp($eCls a, $eCls b, double t) {');
  ln('    return $eCls(');
  for (final s in levels) {
    ln('      ${s.name}: BoxShadow.lerpList(a.${s.name}, b.${s.name}, t)!,');
  }
  ln('    );');
  ln('  }');
  ln();
  for (final s in levels) {
    _writeDoc(buffer, s.description, indent: '  ');
    ln('  final List<BoxShadow> ${s.name};');
    ln();
  }
  ln('  /// Returns a copy with the given levels replaced.');
  ln('  $eCls copyWith({');
  for (final s in levels) {
    ln('    List<BoxShadow>? ${s.name},');
  }
  ln('  }) {');
  ln('    return $eCls(');
  for (final s in levels) {
    ln('      ${s.name}: ${s.name} ?? this.${s.name},');
  }
  ln('    );');
  ln('  }');
  ln();
  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $eCls');
  for (final s in levels) {
    final last = s == levels.last;
    ln('        && listEquals(other.${s.name}, ${s.name})${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  ln('  @override');
  ln('  int get hashCode =>');
  final levelHashes = levels.map((s) => 'Object.hashAll(${s.name})').join(', ');
  ln('      Object.hash($levelHashes);');
  ln('}');
  ln();

  // FormaMotion.
  final mCls = contract.motionClass;
  final durations = contract.durations;
  final easing = contract.easing;
  final all = <EffectsSlot>[...durations, ...easing];

  _writeDoc(
    buffer,
    '${contract.motionDescription}\n\n${note(mCls)}',
    indent: '',
  );
  ln('@immutable');
  ln('final class $mCls {');
  ln('  /// Creates a [$mCls].');
  ln('  const new({');
  for (final s in all) {
    ln('    required this.${s.name},');
  }
  ln('  });');
  ln();
  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  ///');
  ln('  /// Durations interpolate numerically; easing curves switch at the');
  ln('  /// midpoint (`t < 0.5` keeps [a]’s, from `0.5` takes [b]’s),');
  ln('  /// since a `Curve` has no meaningful numeric interpolation.');
  ln('  factory lerp($mCls a, $mCls b, double t) {');
  ln('    return $mCls(');
  for (final s in durations) {
    ln('      ${s.name}: _lerpDuration(a.${s.name}, b.${s.name}, t),');
  }
  for (final s in easing) {
    ln('      ${s.name}: t < 0.5 ? a.${s.name} : b.${s.name},');
  }
  ln('    );');
  ln('  }');
  ln();
  for (final s in durations) {
    _writeDoc(buffer, s.description, indent: '  ');
    ln('  final Duration ${s.name};');
    ln();
  }
  for (final s in easing) {
    _writeDoc(buffer, s.description, indent: '  ');
    ln('  final Curve ${s.name};');
    ln();
  }
  ln('  /// Returns a copy with the given values replaced.');
  ln('  $mCls copyWith({');
  for (final s in durations) {
    ln('    Duration? ${s.name},');
  }
  for (final s in easing) {
    ln('    Curve? ${s.name},');
  }
  ln('  }) {');
  ln('    return $mCls(');
  for (final s in all) {
    ln('      ${s.name}: ${s.name} ?? this.${s.name},');
  }
  ln('    );');
  ln('  }');
  ln();
  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $mCls');
  for (final s in all) {
    final last = s == all.last;
    ln('        && other.${s.name} == ${s.name}${last ? ';' : ''}');
  }
  ln('  }');
  ln();
  ln('  @override');
  ln(
    '  int get hashCode => Object.hash(${all.map((s) => s.name).join(', ')});',
  );
  ln();

  ln('  static Duration _lerpDuration(Duration a, Duration b, double t) {');
  ln('    return Duration(');
  ln('      microseconds: lerpDouble(');
  ln('        a.inMicroseconds,');
  ln('        b.inMicroseconds,');
  ln('        t,');
  ln('      )!.round(),');
  ln('    );');
  ln('  }');
  ln('}');

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// Emits a holder of the composed `FormaElevation`/`FormaMotion` constants.
///
/// Used for both the foundation core-defaults holder ([EffectsContract.
/// defaultsClass]) and each per-brand holder. A per-brand holder additionally
/// exposes each elevation level, duration and easing curve as its own named
/// `const`, so brand code can reference a single value in a const context
/// (e.g. a brand's `List<BoxShadow>` constant) without reaching through the
/// composed object (an instance-field read, which is not a const expression).

String emitEffectsHolder(
  EffectsContract contract, {
  required String className,
  required String classModifier,
  required String sourcePath,
  required String classDescription,
  required List<String> foundationImports,
  required Map<String, String> levelExprByName,
  required Map<String, String> durationExprByName,
  required Map<String, String> easingExprByName,
  required bool exposeMembers,
}) {
  final imports = <String>[
    ...foundationImports,
    'package:material_ui/material_ui.dart',
  ]..sort();
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln();
  for (final import in imports) {
    buffer.writeln("import '$import';");
  }
  buffer.writeln();
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, classDescription, indent: '');
  ln('$classModifier $className {');

  String elevationExpr(String name) =>
      exposeMembers ? name : levelExprByName[name]!;
  String durationExpr(String name) =>
      exposeMembers ? name : durationExprByName[name]!;
  String easingExpr(String name) =>
      exposeMembers ? name : easingExprByName[name]!;

  if (exposeMembers) {
    for (final s in contract.levels) {
      _writeDoc(buffer, s.description, indent: '  ');
      ln(
        '  static const List<BoxShadow> ${s.name} = '
        '${levelExprByName[s.name]};',
      );
      ln();
    }
    for (final s in contract.durations) {
      _writeDoc(buffer, s.description, indent: '  ');
      ln('  static const Duration ${s.name} = ${durationExprByName[s.name]};');
      ln();
    }
    for (final s in contract.easing) {
      _writeDoc(buffer, s.description, indent: '  ');
      ln('  static const Curve ${s.name} = ${easingExprByName[s.name]};');
      ln();
    }
  }

  ln('  /// The $className elevation.');
  ln(
    '  static const ${contract.elevationClass} elevation = '
    '${contract.elevationClass}(',
  );
  for (final s in contract.levels) {
    ln('    ${s.name}: ${elevationExpr(s.name)},');
  }
  ln('  );');
  ln();
  ln('  /// The $className motion.');
  ln(
    '  static const ${contract.motionClass} motion = '
    '${contract.motionClass}(',
  );
  for (final s in contract.durations) {
    ln('    ${s.name}: ${durationExpr(s.name)},');
  }
  for (final s in contract.easing) {
    ln('    ${s.name}: ${easingExpr(s.name)},');
  }
  ln('  );');
  ln('}');

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

/// Emits `forma_components.g.dart`: the aggregate [ComponentsContract.
/// aggregateClass] plus one token class per component. Each is an immutable
/// `final class` with a const constructor of required named parameters,
/// `copyWith`, a `lerp` factory and `==`/`hashCode`. The contract drives every
/// class, field and type, so a new component or slot is a JSON change only.
String emitComponentsContract(
  ComponentsContract contract, {
  required String sourcePath,
}) {
  String note(String cls) =>
      'Constructed by brand packages and the generated '
      '${contract.defaultsClass}. Adding a component or a slot is a '
      'minor-version change that requires every direct constructor call to '
      'pass it, so prefer starting from a brand holder (or the component '
      'tokens from a theme) and using [copyWith] over calling the constructor '
      'directly.';

  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln();
  // Imports come from the component-slot-type table (the Dart type and its
  // interpolation), plus `@immutable`'s source; see
  // [ComponentsContract.contractImports].
  contract.contractImports.forEach(buffer.writeln);
  buffer.writeln();

  for (final c in contract.components) {
    _emitComponentClass(buffer, c, note: note(c.className));
    buffer.writeln();
  }
  _emitAggregateClass(buffer, contract, note: note(contract.aggregateClass));

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}

String _componentSlotType(ComponentSlot s) => s.kind.dartType;

String _componentSlotLerp(ComponentSlot s) => s.kind.lerp(s.name);

void _emitComponentClass(
  StringBuffer buffer,
  ComponentDef c, {
  required String note,
}) {
  final cls = c.className;
  final slots = c.slots;
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, '${c.description}\n\n$note', indent: '');
  ln('@immutable');
  ln('final class $cls {');

  ln('  /// Creates a [$cls].');
  ln('  const new({');
  for (final s in slots) {
    ln('    required this.${s.name},');
  }
  ln('  });');
  ln();

  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  factory lerp($cls a, $cls b, double t) {');
  ln('    return $cls(');
  for (final s in slots) {
    ln('      ${s.name}: ${_componentSlotLerp(s)},');
  }
  ln('    );');
  ln('  }');
  ln();

  for (final s in slots) {
    _writeDoc(buffer, s.description, indent: '  ');
    ln('  final ${_componentSlotType(s)} ${s.name};');
    ln();
  }

  ln('  /// Returns a copy with the given slots replaced.');
  ln('  $cls copyWith({');
  for (final s in slots) {
    ln('    ${_componentSlotType(s)}? ${s.name},');
  }
  ln('  }) {');
  ln('    return $cls(');
  for (final s in slots) {
    ln('      ${s.name}: ${s.name} ?? this.${s.name},');
  }
  ln('    );');
  ln('  }');
  ln();

  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $cls');
  for (final s in slots) {
    final last = s == slots.last;
    ln('        && other.${s.name} == ${s.name}${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  ln('  @override');
  ln('  int get hashCode =>');
  ln(
    '      Object.hashAll(<Object?>[${slots.map((s) => s.name).join(', ')}]);',
  );
  ln('}');
}

void _emitAggregateClass(
  StringBuffer buffer,
  ComponentsContract c, {
  required String note,
}) {
  final cls = c.aggregateClass;
  final comps = c.components;
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, '${c.aggregateDescription}\n\n$note', indent: '');
  ln('@immutable');
  ln('final class $cls {');

  ln('  /// Creates a [$cls].');
  ln('  const new({');
  for (final comp in comps) {
    ln('    required this.${comp.field},');
  }
  ln('  });');
  ln();

  ln('  /// Linearly interpolates between [a] and [b] by [t].');
  ln('  factory lerp($cls a, $cls b, double t) {');
  ln('    return $cls(');
  for (final comp in comps) {
    ln(
      '      ${comp.field}: '
      '${comp.className}.lerp(a.${comp.field}, b.${comp.field}, t),',
    );
  }
  ln('    );');
  ln('  }');
  ln();

  for (final comp in comps) {
    _writeDoc(buffer, comp.description, indent: '  ');
    ln('  final ${comp.className} ${comp.field};');
    ln();
  }

  ln('  /// Returns a copy with the given components replaced.');
  ln('  $cls copyWith({');
  for (final comp in comps) {
    ln('    ${comp.className}? ${comp.field},');
  }
  ln('  }) {');
  ln('    return $cls(');
  for (final comp in comps) {
    ln('      ${comp.field}: ${comp.field} ?? this.${comp.field},');
  }
  ln('    );');
  ln('  }');
  ln();

  ln('  @override');
  ln('  bool operator ==(Object other) {');
  ln('    if (identical(this, other)) return true;');
  ln('    return other is $cls');
  for (final comp in comps) {
    final last = comp == comps.last;
    ln('        && other.${comp.field} == ${comp.field}${last ? ';' : ''}');
  }
  ln('  }');
  ln();

  ln('  @override');
  final compFields = comps.map((comp) => comp.field).join(', ');
  ln('  int get hashCode =>');
  ln('      Object.hashAll(<Object?>[$compFields]);');
  ln('}');
}

/// Emits a holder of the composed [ComponentsContract.aggregateClass] constant.
///
/// Used for both the foundation core-defaults holder
/// ([ComponentsContract.defaultsClass]) and each per-brand holder.
/// [needsMaterialImport] controls whether `material_ui` is imported for a
/// literal that names a Flutter type (a `FontWeight` or a `Color`), and
/// [foundationImports] carries the import of the contract classes (plus any
/// import an aliased slot value needs).
String emitComponentsHolder(
  ComponentsContract contract, {
  required String className,
  required String classModifier,
  required String sourcePath,
  required String classDescription,
  required List<String> foundationImports,
  required bool needsMaterialImport,
  required Map<String, Map<String, String>> exprByComponentSlot,
}) {
  final imports = <String>{
    ...foundationImports,
    if (needsMaterialImport) 'package:material_ui/material_ui.dart',
  }.toList()..sort();
  final buffer = StringBuffer()
    ..writeln(_header(sourcePath))
    ..writeln();
  for (final import in imports) {
    buffer.writeln("import '$import';");
  }
  buffer.writeln();
  void ln([String line = '']) => buffer.writeln(line);

  _writeDoc(buffer, classDescription, indent: '');
  ln('$classModifier $className {');
  ln('  /// The $className component tokens.');
  ln(
    '  static const ${contract.aggregateClass} components = '
    '${contract.aggregateClass}(',
  );
  for (final comp in contract.components) {
    final bySlot = exprByComponentSlot[comp.field]!;
    ln('    ${comp.field}: ${comp.className}(');
    for (final s in comp.slots) {
      ln('      ${s.name}: ${bySlot[s.name]},');
    }
    ln('    ),');
  }
  ln('  );');
  ln('}');

  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
}
