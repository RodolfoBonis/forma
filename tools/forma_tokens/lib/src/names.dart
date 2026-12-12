/// Shared naming rules: how a token's dot path becomes a Dart member name.
library;

import 'package:forma_tokens/src/model.dart';

/// Joins [segments] into a camelCase identifier.
///
/// The first segment is kept as-is; each subsequent segment has its first
/// character upper-cased. So `[neutral, 50]` → `neutral50`,
/// `[bg, surfaceElevated]` → `bgSurfaceElevated`.
String camelJoin(List<String> segments) {
  final buffer = StringBuffer();
  for (var i = 0; i < segments.length; i++) {
    final segment = segments[i];
    if (segment.isEmpty) continue;
    if (i == 0) {
      buffer.write(segment);
    } else {
      buffer
        ..write(segment[0].toUpperCase())
        ..write(segment.substring(1));
    }
  }
  return buffer.toString();
}

/// The Dart member name for a token [path] under [rootPath].
///
/// Honours a `$extensions` name override when present (keyed
/// `com.forma.dartName`); otherwise applies the [camelJoin] rule to the path
/// segments below the root.
String memberName(String path, {required String rootPath, String? override}) {
  if (override != null) return override;
  final pathSegments = path.split('.');
  final rootSegments = rootPath.split('.');
  final relative = pathSegments.sublist(rootSegments.length);
  return camelJoin(relative);
}

/// The `$extensions` key for a Dart member-name override.
const dartNameExtensionKey = 'com.forma.dartName';

/// Dart reserved words — these can never be an identifier, so a token whose
/// name resolves to one (e.g. `default`) cannot be a generated member name.
///
/// Built-in identifiers (`get`, `set`, `async`, …) are *not* listed: they are
/// legal as member names, so rejecting them would be a false positive.
const _reservedWords = <String>{
  'assert',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'else',
  'enum',
  'extends',
  'false',
  'final',
  'finally',
  'for',
  'if',
  'in',
  'is',
  'new',
  'null',
  'rethrow',
  'return',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'var',
  'void',
  'while',
  'with',
  'await',
  'yield',
};

/// Names that are syntactically valid identifiers but cannot be a generated
/// static member, because they would clash with something every generated
/// class already carries.
///
/// - `Object`'s instance members (`hashCode`, `runtimeType`, `toString`,
///   `noSuchMethod`): a static member of the same name conflicts with the
///   inherited instance member, so the class does not analyze.
/// - The types the emitter writes (`Color`, `Duration`, `double`,
///   `FormaThemeExtension`): a static member of that name shadows the type it
///   is declared with, producing code that does not compile.
const _reservedMemberNames = <String>{
  'hashCode',
  'runtimeType',
  'toString',
  'noSuchMethod',
  'Color',
  'Duration',
  'double',
  'FormaThemeExtension',
};

final _identifier = RegExp(r'^[a-zA-Z_$][a-zA-Z0-9_$]*$');

/// Validates that [name] is a legal Dart member identifier, throwing a
/// [TokenError] naming [file]/[path] when it is not.
///
/// Catches a token whose name starts with a digit (`2xl`), collides with a
/// Dart reserved word (`default`), clashes with an `Object` member
/// (`hashCode`) or shadows an emitted type (`Color`). The fix is a
/// `com.forma.dartName` override.
void validateMemberName(String name, {required String file, String? path}) {
  if (!_identifier.hasMatch(name)) {
    throw TokenError(
      'token yields "$name", which is not a valid Dart member name (it must '
      'start with a letter or underscore and contain no "-", "." or space). '
      'Restructure the token path or add a "$dartNameExtensionKey" override.',
      file: file,
      path: path,
    );
  }
  if (_reservedWords.contains(name)) {
    throw TokenError(
      'token yields "$name", a Dart reserved word that cannot be a member '
      'name. Restructure the token path or add a "$dartNameExtensionKey" '
      'override.',
      file: file,
      path: path,
    );
  }
  if (_reservedMemberNames.contains(name)) {
    throw TokenError(
      'token yields "$name", which cannot be a generated member: it clashes '
      'with an Object member or an emitted type and the class would not '
      'compile. Restructure the token path or add a "$dartNameExtensionKey" '
      'override.',
      file: file,
      path: path,
    );
  }
}
