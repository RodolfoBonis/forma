/// The Forma v4 typography contract: the `FormaTypeScale` roles every brand
/// fills, each role's dartdoc, and the legacy `FormaTypographyExtension` slot
/// it replaces. The contract drives both the generated `FormaTypeScale` class
/// (in `forma_foundation`) and the `fromLegacy`/`toLegacy` bridge to the legacy
/// extension, so a role is defined once.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

/// The canonical set of `FormaTypographyExtension` slots the role mapping must
/// cover exactly (18 slots, one per legacy field). A mapping that misses one,
/// or names a slot that is not a real legacy field, fails the build.
const canonicalTypographySlots = <String>{
  'displayHero',
  'h1',
  'h2',
  'h3',
  'h4',
  'title18',
  'title16',
  'title15',
  'body16',
  'body14',
  'body14Medium',
  'body13',
  'body13Bold',
  'caption12',
  'caption12Med',
  'overline10',
  'nav10',
  'nav10Bold',
};

/// Role names that are valid identifiers but collide with a member every
/// generated `FormaTypeScale` (and its brand holder) already declares, so a
/// role of that name would not compile. `validateMemberName` already rejects
/// reserved words, `Object` members (`hashCode`, `toString`, …) and the
/// emitted type names (`Color`, `FormaThemeExtension`, …); these are the extra
/// names the generated type scale introduces.
const _reservedRoleNames = <String>{
  'copyWith',
  'fromLegacy',
  'toLegacy',
  'lerp',
  'TextStyle',
};

/// One typography role: a `TextStyle` field on `FormaTypeScale`, its dartdoc,
/// and the legacy slot it maps to.
class TypeRole {
  /// Creates a [TypeRole].
  const new({
    required this.name,
    required this.legacy,
    required this.description,
  });

  /// The role (the `FormaTypeScale` field name, e.g. `bodyMd`).
  final String name;

  /// The legacy `FormaTypographyExtension` slot this role maps to one-to-one.
  final String legacy;

  /// One-line description, emitted as dartdoc.
  final String description;
}

/// The parsed v4 typography contract.
class TypographyContract {
  /// Creates a [TypographyContract].
  const new({
    required this.rootClass,
    required this.rootTarget,
    required this.rootDescription,
    required this.roles,
  });

  /// Parses `tokens/contract/forma_typography_contract.json`.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final rootRaw = json['root'];
    if (rootRaw is! Map<String, Object?>) {
      throw TokenError(
        'typography contract "root" must be an object',
        file: file,
      );
    }
    final rootClass = _requiredString(
      rootRaw,
      'class',
      file: file,
      in_: 'root',
    );
    final rootTarget = _requiredString(
      rootRaw,
      'target',
      file: file,
      in_: 'root',
    );
    final rootDescription = _optionalString(
      rootRaw,
      'description',
      file: file,
      in_: 'root',
    );
    validateMemberName(rootClass, file: file, path: 'root.class');

    final rolesRaw = json['roles'];
    if (rolesRaw is! List) {
      throw TokenError(
        'typography contract "roles" must be an array',
        file: file,
      );
    }
    final roles = <TypeRole>[];
    final seenNames = <String>{};
    final mappedBy = <String, String>{};
    for (final raw in rolesRaw) {
      if (raw is! Map<String, Object?>) {
        throw TokenError('typography role must be an object', file: file);
      }
      final name = _requiredString(raw, 'name', file: file, in_: 'role');
      final legacy = _requiredString(raw, 'legacy', file: file, in_: 'role');
      final description = _requiredString(
        raw,
        'description',
        file: file,
        in_: 'role',
      );
      // The role name is a Dart member on FormaTypeScale; reject a reserved
      // word or illegal identifier rather than letting generated Dart fail.
      validateMemberName(name, file: file, path: 'role.$name');
      if (_reservedRoleNames.contains(name)) {
        throw TokenError(
          'typography role "$name" collides with a member every generated '
          'FormaTypeScale declares (copyWith, lerp, fromLegacy, toLegacy) or '
          'with the TextStyle type; rename the role',
          file: file,
        );
      }
      if (!seenNames.add(name)) {
        throw TokenError('duplicate typography role "$name"', file: file);
      }
      if (!canonicalTypographySlots.contains(legacy)) {
        throw TokenError(
          'typography role "$name" maps to legacy slot "$legacy", which is not '
          'a FormaTypographyExtension field',
          file: file,
        );
      }
      final existing = mappedBy[legacy];
      if (existing != null) {
        throw TokenError(
          'typography roles "$existing" and "$name" both map to the legacy '
          'slot "$legacy"; the mapping must be one-to-one',
          file: file,
        );
      }
      mappedBy[legacy] = name;
      roles.add(TypeRole(name: name, legacy: legacy, description: description));
    }

    final missing = canonicalTypographySlots.difference(mappedBy.keys.toSet());
    if (missing.isNotEmpty) {
      throw TokenError(
        'typography mapping is not total: no role maps to legacy slot(s) '
        '${missing.join(', ')}',
        file: file,
      );
    }

    return TypographyContract(
      rootClass: rootClass,
      rootTarget: rootTarget,
      rootDescription: rootDescription,
      roles: roles,
    );
  }

  /// The `FormaTypeScale` root class name.
  final String rootClass;

  /// Output path (without extension) for the contract class, relative to the
  /// foundation package dir.
  final String rootTarget;

  /// The root class dartdoc.
  final String? rootDescription;

  /// The roles, in authoring order.
  final List<TypeRole> roles;

  /// The role names, in order.
  List<String> get roleNames => <String>[for (final r in roles) r.name];

  static String _requiredString(
    Map<String, Object?> m,
    String key, {
    required String file,
    required String in_,
  }) {
    final v = m[key];
    if (v is! String) {
      throw TokenError(
        'typography contract $in_ "$key" must be a string',
        file: file,
      );
    }
    return v;
  }

  static String? _optionalString(
    Map<String, Object?> m,
    String key, {
    required String file,
    required String in_,
  }) {
    final v = m[key];
    if (v == null) return null;
    if (v is! String) {
      throw TokenError(
        'typography contract $in_ "$key" must be a string',
        file: file,
      );
    }
    return v;
  }
}
