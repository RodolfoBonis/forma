/// Emits the committed Dart sources from the resolved token model.
///
/// Every generated file carries a "do not edit" header and is formatted with
/// `dart_style` so `dart format --set-exit-if-changed` is a no-op.
library;

import 'package:dart_style/dart_style.dart';
import 'package:forma_tokens/src/manifest.dart';
import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

/// Resolves an alias target path to its Dart reference (`ClassName.member`).
class DartRefs {
  /// Creates a [DartRefs] over the global token map and the root → class map.
  new({required this.tokens, required this.rootToClass});

  /// Every primitive/scale token, keyed by dot path.
  final Map<String, ParsedToken> tokens;

  /// Maps a namespace root (e.g. `plantao_facil`) to its Dart class.
  final Map<String, String> rootToClass;

  /// The `ClassName.member` reference for the token at [path].
  String refFor(String path) {
    final root = _rootFor(path);
    final token = tokens[path];
    final override = token == null ? null : _dartNameOverride(token);
    final member = memberName(path, rootPath: root, override: override);
    return '${rootToClass[root]}.$member';
  }

  String _rootFor(String path) {
    String? best;
    for (final root in rootToClass.keys) {
      if (path == root || path.startsWith('$root.')) {
        if (best == null || root.length > best.length) best = root;
      }
    }
    if (best == null) {
      throw TokenError('no generated class owns token "$path"', path: path);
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

/// Emits the `.g.dart` holder of `FormaThemeExtension` constants for a brand.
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
    for (final slot in m.slots) {
      _writeLineComment(buffer, slot.description, indent: '    ');
      buffer.writeln('    ${slot.slot}: ${slot.expr},');
    }
    buffer.writeln('  );');
  }
  buffer.writeln('}');
  return formatDart(buffer.toString(), file: '$sourcePath (generated)');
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

/// The `Color(0x........)` literal for [value].
String colorLiteral(ColorValue value) {
  final hex = value.argb.toRadixString(16).padLeft(8, '0').toUpperCase();
  return 'Color(0x$hex)';
}

/// Emits a [num] as a Dart double literal without a needless `.0`.
String numLiteral(num value) {
  if (value is int) return value.toString();
  if (value == value.truncateToDouble()) return value.toInt().toString();
  return value.toString();
}
