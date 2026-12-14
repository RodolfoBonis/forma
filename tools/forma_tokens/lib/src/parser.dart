/// Turns a decoded DTCG JSON tree into a flat map of [ParsedToken].
///
/// Handles group `$type` inheritance, `$description`, `$extensions` and the
/// `{group.token}` alias syntax. Every token is mounted under a `rootPath`
/// (from the manifest), so the resulting paths are globally unique and aliases
/// across files resolve against one namespace.
///
/// Forma implements a deliberate subset of the DTCG 2025.10 format. Spec
/// features the pipeline does not support ([JSON Pointer `$ref`], `$root`
/// group tokens, `$extends` group extension) are rejected loudly rather than
/// silently ignored — see [_rejectUnsupportedDollarKey]. The rejection applies
/// at every level: the document, a group, inside a `$value`, and next to a
/// `$value` inside a token.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';
import 'package:forma_tokens/src/values.dart';

/// Reserved DTCG keys that are metadata, not child groups/tokens.
const _reservedKeys = <String>{
  r'$type',
  r'$value',
  r'$description',
  r'$extensions',
  r'$deprecated',
};

/// Parses one DTCG document into tokens keyed by dot path.
///
/// [rootPath] is prepended to every token path (e.g. `plantao_facil`). The
/// top-level object of [json] is treated as a group.
Map<String, ParsedToken> parseTokenDocument(
  Map<String, Object?> json, {
  required String rootPath,
  required String file,
}) {
  final out = <String, ParsedToken>{};
  _walk(
    json,
    segments: <String>[rootPath],
    inheritedType: null,
    file: file,
    out: out,
  );
  return out;
}

/// A parsed semantic-mode document: the ordered slot tokens plus the
/// document-level metadata the pipeline needs (contrast waivers live in
/// [extensions]).
class SemanticModeDocument {
  /// Creates a [SemanticModeDocument].
  new({required this.slots, required this.extensions, this.description});

  /// The slot tokens, in authoring order; each token's `path` is its slot name.
  final List<ParsedToken> slots;

  /// The document-level `$extensions` object.
  final Map<String, Object?> extensions;

  /// The document `$description`, carried into the Dart member dartdoc.
  final String? description;
}

/// Parses a semantic-mode document (a flat `slot → token` object).
SemanticModeDocument parseSemanticMode(
  Map<String, Object?> json, {
  required String file,
}) {
  final docType = _readType(json, file: file);
  final description = _readDescription(json, file: file);
  final extensions = _readExtensions(json, file: file);

  final slots = <ParsedToken>[];
  for (final entry in json.entries) {
    if (_reservedKeys.contains(entry.key)) continue;
    if (entry.key.startsWith(r'$')) {
      _rejectUnsupportedDollarKey(entry.key, file: file);
    }
    final value = entry.value;
    if (value is! Map<String, Object?> || !value.containsKey(r'$value')) {
      throw TokenError(
        'semantic slot "${entry.key}" must be a token with a \$value',
        file: file,
        path: entry.key,
      );
    }
    slots.add(
      _parseToken(value, path: entry.key, inheritedType: docType, file: file),
    );
  }
  return SemanticModeDocument(
    slots: slots,
    extensions: extensions,
    description: description,
  );
}

void _walk(
  Map<String, Object?> node, {
  required List<String> segments,
  required TokenType? inheritedType,
  required String file,
  required Map<String, ParsedToken> out,
}) {
  final path = segments.join('.');
  final groupType = _readType(node, file: file, path: path) ?? inheritedType;
  // Validate (but ignore) a group's own metadata so a non-string slips through
  // as a loud error rather than being silently dropped.
  _readDescription(node, file: file, path: path);
  _readExtensions(node, file: file, path: path);

  for (final entry in node.entries) {
    final key = entry.key;
    if (_reservedKeys.contains(key)) continue;
    if (key.startsWith(r'$')) {
      _rejectUnsupportedDollarKey(key, file: file, path: path);
    }
    if (key.contains('.') || key.contains('{') || key.contains('}')) {
      throw TokenError(
        'token/group name "$key" must not contain ".", "{" or "}"',
        file: file,
        path: path,
      );
    }
    final value = entry.value;
    if (value is! Map<String, Object?>) {
      throw TokenError(
        'expected a group or token object at "$key"',
        file: file,
        path: <String>[...segments, key].join('.'),
      );
    }
    final childSegments = <String>[...segments, key];
    if (value.containsKey(r'$value')) {
      out[childSegments.join('.')] = _parseToken(
        value,
        path: childSegments.join('.'),
        inheritedType: groupType,
        file: file,
      );
    } else {
      _walk(
        value,
        segments: childSegments,
        inheritedType: groupType,
        file: file,
        out: out,
      );
    }
  }
}

ParsedToken _parseToken(
  Map<String, Object?> node, {
  required String path,
  required TokenType? inheritedType,
  required String file,
}) {
  // A token is a leaf: it carries a `$value` plus metadata and nothing else.
  // Reject any other key — an unsupported `$ref`/`$root`/`$extends` sibling of
  // `$value`, an unknown `$`-prefixed key, or a stray child key that would be
  // silently ignored (and might mean the author expected a group here).
  for (final key in node.keys) {
    if (_reservedKeys.contains(key)) continue;
    if (key.startsWith(r'$')) {
      _rejectUnsupportedDollarKey(key, file: file, path: path);
    }
    throw TokenError(
      'token "$path" has an unexpected child key "$key"; a token is a leaf '
      r'($value plus metadata), not a group',
      file: file,
      path: path,
    );
  }

  final rawValue = node[r'$value'];
  final description = _readDescription(node, file: file, path: path);
  final extensions = _readExtensions(node, file: file, path: path);

  if (rawValue is Map && rawValue.containsKey(r'$ref')) {
    throw TokenError(
      r'JSON Pointer "$ref" references (DTCG 2025.10 §6.6.2) are not supported '
      'by this pipeline; use a "{group.token}" alias instead',
      file: file,
      path: path,
    );
  }

  final type = _readType(node, file: file, path: path) ?? inheritedType;

  if (rawValue is String) {
    final trimmed = rawValue.trim();
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      final target = trimmed.substring(1, trimmed.length - 1).trim();
      if (target.isEmpty) {
        throw TokenError('empty alias "{}"', file: file, path: path);
      }
      if (type == null) {
        throw TokenError(
          r'alias token has no resolvable $type (set it on the token or a '
          'parent group)',
          file: file,
          path: path,
        );
      }
      return ParsedToken(
        path: path,
        type: type,
        alias: AliasReference(target),
        source: rawValue,
        file: file,
        description: description,
        extensions: extensions,
      );
    }
    // A bare (non-alias) string is only valid for a fontFamily token; every
    // other type's $value is an object.
    if (type == TokenType.fontFamily) {
      return ParsedToken(
        path: path,
        type: TokenType.fontFamily,
        value: FontFamilyValue(rawValue),
        source: rawValue,
        file: file,
        description: description,
        extensions: extensions,
      );
    }
    throw TokenError(
      'string value must be an alias wrapped in "{...}" (got "$rawValue")',
      file: file,
      path: path,
    );
  }

  if (type == null) {
    throw TokenError(
      r'token has no resolvable $type (set it on the token or a parent group)',
      file: file,
      path: path,
    );
  }

  final TokenValue parsed;
  switch (type) {
    case TokenType.color:
      parsed = parseColorValue(rawValue, file: file, path: path);
    case TokenType.dimension:
      parsed = parseDimensionValue(rawValue, file: file, path: path);
    case TokenType.duration:
      parsed = parseDurationValue(rawValue, file: file, path: path);
    case TokenType.fontWeight:
      parsed = parseFontWeightValue(rawValue, file: file, path: path);
    case TokenType.fontFamily:
      throw TokenError(
        r'fontFamily $value must be a family name string',
        file: file,
        path: path,
      );

    case TokenType.typography:
      parsed = parseTypographyValue(rawValue, file: file, path: path);
    case TokenType.shadow:
      parsed = parseShadowValue(rawValue, file: file, path: path);
    case TokenType.cubicBezier:
      parsed = parseCubicBezierValue(rawValue, file: file, path: path);
  }

  return ParsedToken(
    path: path,
    type: type,
    value: parsed,
    source: rawValue,
    file: file,
    description: description,
    extensions: extensions,
  );
}

/// Reads a `$type`, rejecting a non-string value with a [TokenError] instead
/// of letting a raw cast error escape. Returns `null` when absent.
TokenType? _readType(
  Map<String, Object?> node, {
  required String file,
  String? path,
}) {
  if (!node.containsKey(r'$type')) return null;
  final raw = node[r'$type'];
  if (raw is! String) {
    throw TokenError(r'$type must be a string', file: file, path: path);
  }
  return TokenType.parse(raw, file: file, path: path);
}

/// Reads a `$description`, rejecting a non-string value with a [TokenError]
/// instead of letting a raw cast error escape.
String? _readDescription(
  Map<String, Object?> node, {
  required String file,
  String? path,
}) {
  final raw = node[r'$description'];
  if (raw == null) return null;
  if (raw is! String) {
    throw TokenError(r'$description must be a string', file: file, path: path);
  }
  return raw;
}

/// Reads an `$extensions` object, rejecting a non-object (and a non-string
/// `com.forma.dartName`) with a [TokenError] instead of a raw cast error.
Map<String, Object?> _readExtensions(
  Map<String, Object?> node, {
  required String file,
  String? path,
}) {
  final raw = node[r'$extensions'];
  if (raw == null) return const <String, Object?>{};
  if (raw is! Map<String, Object?>) {
    throw TokenError(r'$extensions must be an object', file: file, path: path);
  }
  final dartName = raw[dartNameExtensionKey];
  if (dartName != null && dartName is! String) {
    throw TokenError(
      '"$dartNameExtensionKey" must be a string',
      file: file,
      path: path,
    );
  }
  return raw;
}

/// Rejects a `$`-prefixed key the pipeline does not implement, naming the
/// specific DTCG 2025.10 feature where there is one.
Never _rejectUnsupportedDollarKey(
  String key, {
  required String file,
  String? path,
}) {
  switch (key) {
    case r'$root':
      throw TokenError(
        r'"$root" group tokens (DTCG 2025.10 §6.2) are not supported by this '
        'pipeline',
        file: file,
        path: path,
      );
    case r'$extends':
      throw TokenError(
        r'"$extends" group extension (DTCG 2025.10 §6.4) is not supported by '
        'this pipeline',
        file: file,
        path: path,
      );
    case r'$ref':
      throw TokenError(
        r'JSON Pointer "$ref" references (DTCG 2025.10 §6.6.2) are not '
        'supported by this pipeline; use a "{group.token}" alias instead',
        file: file,
        path: path,
      );
    default:
      throw TokenError(
        'unsupported reserved key "$key"',
        file: file,
        path: path,
      );
  }
}
