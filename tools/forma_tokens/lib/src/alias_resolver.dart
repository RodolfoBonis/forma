/// Resolves `{group.token}` aliases to their final concrete value.
///
/// Handles multi-hop alias chains, and fails loudly on a cycle or a dangling
/// reference, always naming the file and token path.
library;

import 'package:forma_tokens/src/model.dart';

/// A token paired with its fully-resolved value and the alias chain walked to
/// reach it.
class ResolvedToken {
  /// Creates a [ResolvedToken].
  new({required this.token, required this.value, required this.aliasChain});

  /// The original parsed token.
  final ParsedToken token;

  /// The concrete value the token ultimately resolves to.
  final TokenValue value;

  /// The ordered list of target paths followed from this token to the literal
  /// (empty when the token is itself a literal).
  final List<String> aliasChain;

  /// Whether this token reached its value through at least one alias.
  bool get isAlias => aliasChain.isNotEmpty;
}

/// Resolves every token in [tokens], returning a map keyed by the same paths.
Map<String, ResolvedToken> resolveAll(Map<String, ParsedToken> tokens) {
  final out = <String, ResolvedToken>{};
  for (final path in tokens.keys) {
    out[path] = resolveToken(path, tokens);
  }
  return out;
}

/// Resolves a single token [path] against [tokens].
ResolvedToken resolveToken(String path, Map<String, ParsedToken> tokens) {
  final start = tokens[path];
  if (start == null) {
    throw TokenError('no such token to resolve', path: path);
  }

  final chain = <String>[];
  final seen = <String>{path};
  var current = start;

  while (current.isAlias) {
    final target = current.alias!.target;
    chain.add(target);
    final next = tokens[target];
    if (next == null) {
      throw TokenError(
        'dangling alias: "{$target}" references a token that does not exist',
        file: current.file,
        path: current.path,
      );
    }
    if (!seen.add(target)) {
      throw TokenError(
        'alias cycle detected: ${<String>[...seen, target].join(' → ')}',
        file: current.file,
        path: current.path,
      );
    }
    if (next.type != start.type) {
      throw TokenError(
        'alias type mismatch: ${start.path} is ${start.type.wire} but '
        '${next.path} is ${next.type.wire}',
        file: start.file,
        path: start.path,
      );
    }
    current = next;
  }

  return ResolvedToken(token: start, value: current.value!, aliasChain: chain);
}
