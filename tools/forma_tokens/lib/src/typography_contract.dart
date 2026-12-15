/// The Forma v4 typography contract: the `FormaTypeScale` roles every brand
/// fills and each role's dartdoc. The contract drives the generated
/// `FormaTypeScale` class (in `forma_foundation`), so a role is defined once.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

/// Role names that are valid identifiers but collide with a member every
/// generated `FormaTypeScale` (and its brand holder) already declares, so a
/// role of that name would not compile. `validateMemberName` already rejects
/// reserved words, `Object` members (`hashCode`, `toString`, …) and the
/// emitted type names (`Color`, …); these are the extra names the generated
/// type scale introduces.
const _reservedRoleNames = <String>{'copyWith', 'lerp', 'TextStyle'};

/// One typography role: a `TextStyle` field on `FormaTypeScale`, and its
/// dartdoc.
class TypeRole {
  /// Creates a [TypeRole].
  const new({required this.name, required this.description});

  /// The role (the `FormaTypeScale` field name, e.g. `bodyMd`).
  final String name;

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
    for (final raw in rolesRaw) {
      if (raw is! Map<String, Object?>) {
        throw TokenError('typography role must be an object', file: file);
      }
      final name = _requiredString(raw, 'name', file: file, in_: 'role');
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
          'FormaTypeScale declares (copyWith, lerp) or with the TextStyle '
          'type; rename the role',
          file: file,
        );
      }
      if (!seenNames.add(name)) {
        throw TokenError('duplicate typography role "$name"', file: file);
      }
      roles.add(TypeRole(name: name, description: description));
    }

    if (roles.isEmpty) {
      throw TokenError(
        'typography contract "roles" must not be empty',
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
