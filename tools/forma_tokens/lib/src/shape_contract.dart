/// The Forma v4 shape & density contract: the `FormaShape` radii and the
/// `FormaDensity` slots every brand fills, each slot's dartdoc, and the legacy
/// `FormaShapeExtension` field it replaces. The contract drives the generated
/// `FormaShape`/`FormaDensity` classes (and the `FormaDensityMode` enum) in
/// `forma_foundation`, and the `fromLegacy`/`toLegacy` bridges to the legacy
/// extension, so a value is defined once.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

/// The canonical set of `FormaShapeExtension` fields the legacy mapping must
/// cover exactly (11 fields). A mapping that misses one, or names a field that
/// is not a real `FormaShapeExtension` slot, fails the build — the mapping is
/// total and one-to-one.
const canonicalShapeSlots = <String>{
  'buttonRadius',
  'inputRadius',
  'cardRadius',
  'chipRadius',
  'dialogRadius',
  'buttonHeight',
  'buttonHeightSmall',
  'inputHeight',
  'minTouchTarget',
  'expandButtons',
  'visualDensity',
};

/// The `VisualDensity` static constants a density mode may map to. Keeping this
/// explicit means an invalid mapping (e.g. a typo, or a non-const field) fails
/// the build instead of emitting Dart that does not compile.
const _allowedVisualDensities = <String>{'standard', 'comfortable', 'compact'};

/// Slot names that are valid identifiers but collide with a member every
/// generated `FormaShape`/`FormaDensity` already declares, so a slot of that
/// name would not compile. `validateMemberName` already rejects reserved words,
/// `Object` members and emitted type names; these are the extra names these
/// contract classes introduce.
const _reservedShapeNames = <String>{
  'copyWith',
  'fromLegacy',
  'toLegacy',
  'lerp',
  'visualDensity',
  // Locals/parameters the generated `lerp` factory and `==`/`hashCode` bodies
  // use: `identical` is the `dart:core` call in `==`; `a`, `b` and `t` are the
  // `lerp` parameters; `other` is the `==` parameter (the unqualified
  // `other.x == x` pattern, kept lint-clean under `unnecessary_this`, would
  // compare the field to the whole object when the slot is `other`).
  'identical',
  'a',
  'b',
  't',
  'other',
};

/// One shape/density slot: a `double` field on `FormaShape` or `FormaDensity`,
/// its dartdoc, and the legacy `FormaShapeExtension` field it maps to.
class ShapeSlot {
  /// Creates a [ShapeSlot].
  const new({
    required this.name,
    required this.legacy,
    required this.description,
  });

  /// The slot name (the generated field name, e.g. `button`, `buttonHeight`).
  final String name;

  /// The legacy `FormaShapeExtension` field this slot maps to one-to-one.
  final String legacy;

  /// One-line description, emitted as dartdoc.
  final String description;
}

/// One `FormaDensityMode` value: its name, the `VisualDensity` constant it maps
/// to, and its dartdoc.
class DensityModeValue {
  /// Creates a [DensityModeValue].
  const new({
    required this.name,
    required this.visualDensity,
    required this.description,
  });

  /// The enum value name (e.g. `comfortable`).
  final String name;

  /// The `VisualDensity` static constant this mode maps to (e.g. `standard`).
  final String visualDensity;

  /// One-line description, emitted as dartdoc.
  final String description;
}

/// The parsed v4 shape & density contract.
class ShapeContract {
  /// Creates a [ShapeContract].
  const new({
    required this.rootTarget,
    required this.foundationImport,
    required this.shapeClass,
    required this.shapeDescription,
    required this.radii,
    required this.densityClass,
    required this.densityDescription,
    required this.modeName,
    required this.modeLegacy,
    required this.modeEnum,
    required this.modeEnumDescription,
    required this.modeDescription,
    required this.modeDefault,
    required this.modeValues,
    required this.fullWidthName,
    required this.fullWidthLegacy,
    required this.fullWidthDescription,
    required this.sizes,
  });

  /// Parses `tokens/contract/forma_shape_contract.json`.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final rootRaw = _object(json, 'root', file: file);
    final rootTarget = _requiredString(
      rootRaw,
      'target',
      file: file,
      in_: 'root',
    );
    final foundationImport = _requiredString(
      rootRaw,
      'foundationImport',
      file: file,
      in_: 'root',
    );

    final shapeRaw = _object(json, 'shape', file: file);
    final shapeClass = _requiredString(
      shapeRaw,
      'class',
      file: file,
      in_: 'shape',
    );
    final shapeDescription = _requiredString(
      shapeRaw,
      'description',
      file: file,
      in_: 'shape',
    );
    validateMemberName(shapeClass, file: file, path: 'shape.class');
    final radii = _parseSlots(
      shapeRaw['radii'],
      file: file,
      in_: 'shape.radii',
    );

    final densityRaw = _object(json, 'density', file: file);
    final densityClass = _requiredString(
      densityRaw,
      'class',
      file: file,
      in_: 'density',
    );
    final densityDescription = _requiredString(
      densityRaw,
      'description',
      file: file,
      in_: 'density',
    );
    validateMemberName(densityClass, file: file, path: 'density.class');
    final sizes = _parseSlots(
      densityRaw['sizes'],
      file: file,
      in_: 'density.sizes',
    );

    // The mode slot (maps to an enum, not a double).
    final modeRaw = _object(densityRaw, 'mode', file: file);
    final modeName = _requiredString(modeRaw, 'name', file: file, in_: 'mode');
    final modeLegacy = _requiredString(
      modeRaw,
      'legacy',
      file: file,
      in_: 'mode',
    );
    final modeEnum = _requiredString(modeRaw, 'enum', file: file, in_: 'mode');
    final modeEnumDescription = _requiredString(
      modeRaw,
      'enumDescription',
      file: file,
      in_: 'mode',
    );
    final modeDescription = _requiredString(
      modeRaw,
      'description',
      file: file,
      in_: 'mode',
    );
    final modeDefault = _requiredString(
      modeRaw,
      'default',
      file: file,
      in_: 'mode',
    );
    validateMemberName(modeName, file: file, path: 'density.mode.name');
    validateMemberName(modeEnum, file: file, path: 'density.mode.enum');
    final modeValues = _parseModeValues(modeRaw['values'], file: file);
    if (!modeValues.any((v) => v.name == modeDefault)) {
      throw TokenError(
        'density mode "default" "$modeDefault" is not one of the declared mode '
        'values (${modeValues.map((v) => v.name).join(', ')})',
        file: file,
      );
    }

    // The full-width-buttons flag (maps to a bool).
    final flagRaw = _object(densityRaw, 'fullWidthButtons', file: file);
    final fullWidthName = _requiredString(
      flagRaw,
      'name',
      file: file,
      in_: 'fullWidthButtons',
    );
    final fullWidthLegacy = _requiredString(
      flagRaw,
      'legacy',
      file: file,
      in_: 'fullWidthButtons',
    );
    final fullWidthDescription = _requiredString(
      flagRaw,
      'description',
      file: file,
      in_: 'fullWidthButtons',
    );
    validateMemberName(
      fullWidthName,
      file: file,
      path: 'density.fullWidthButtons.name',
    );

    // Validate the generated-member names across both classes for reserved
    // collisions, and that the legacy mapping is total + one-to-one.
    final shapeMembers = <String>[for (final s in radii) s.name];
    final densityMembers = <String>[
      modeName,
      fullWidthName,
      for (final s in sizes) s.name,
    ];
    _rejectReserved(shapeMembers, file: file);
    _rejectReserved(densityMembers, file: file);
    _rejectDuplicates(shapeMembers, what: 'FormaShape', file: file);
    _rejectDuplicates(densityMembers, what: 'FormaDensity', file: file);

    final mappedBy = <String, String>{};
    void map(String legacySlot, String owner) {
      if (!canonicalShapeSlots.contains(legacySlot)) {
        throw TokenError(
          'shape slot "$owner" maps to legacy field "$legacySlot", which is '
          'not a FormaShapeExtension field',
          file: file,
        );
      }
      final existing = mappedBy[legacySlot];
      if (existing != null) {
        throw TokenError(
          'shape slots "$existing" and "$owner" both map to the legacy field '
          '"$legacySlot"; the mapping must be one-to-one',
          file: file,
        );
      }
      mappedBy[legacySlot] = owner;
    }

    for (final s in radii) {
      map(s.legacy, s.name);
    }
    for (final s in sizes) {
      map(s.legacy, s.name);
    }
    map(modeLegacy, modeName);
    map(fullWidthLegacy, fullWidthName);

    final missing = canonicalShapeSlots.difference(mappedBy.keys.toSet());
    if (missing.isNotEmpty) {
      throw TokenError(
        'shape mapping is not total: no slot maps to legacy field(s) '
        '${missing.join(', ')}',
        file: file,
      );
    }

    return ShapeContract(
      rootTarget: rootTarget,
      foundationImport: foundationImport,
      shapeClass: shapeClass,
      shapeDescription: shapeDescription,
      radii: radii,
      densityClass: densityClass,
      densityDescription: densityDescription,
      modeName: modeName,
      modeLegacy: modeLegacy,
      modeEnum: modeEnum,
      modeEnumDescription: modeEnumDescription,
      modeDescription: modeDescription,
      modeDefault: modeDefault,
      modeValues: modeValues,
      fullWidthName: fullWidthName,
      fullWidthLegacy: fullWidthLegacy,
      fullWidthDescription: fullWidthDescription,
      sizes: sizes,
    );
  }

  /// Output path (without extension) for the generated foundation file,
  /// relative to the foundation package dir.
  final String rootTarget;

  /// The `package:` import of the legacy `FormaShapeExtension` the generated
  /// contract classes bridge to.
  final String foundationImport;

  /// The `FormaShape` root class name.
  final String shapeClass;

  /// The `FormaShape` class dartdoc.
  final String shapeDescription;

  /// The radius slots, in authoring order.
  final List<ShapeSlot> radii;

  /// The `FormaDensity` root class name.
  final String densityClass;

  /// The `FormaDensity` class dartdoc.
  final String densityDescription;

  /// The `mode` field name on `FormaDensity`.
  final String modeName;

  /// The legacy `FormaShapeExtension` field `mode` maps to (`visualDensity`).
  final String modeLegacy;

  /// The `FormaDensityMode` enum name.
  final String modeEnum;

  /// The enum class dartdoc.
  final String modeEnumDescription;

  /// The `mode` field dartdoc.
  final String modeDescription;

  /// The default mode (used as the `fromLegacy` fallback).
  final String modeDefault;

  /// The mode values, in authoring order.
  final List<DensityModeValue> modeValues;

  /// The full-width-buttons flag field name on `FormaDensity`.
  final String fullWidthName;

  /// The legacy `FormaShapeExtension` field the flag maps to (`expandButtons`).
  final String fullWidthLegacy;

  /// The flag field dartdoc.
  final String fullWidthDescription;

  /// The density size slots, in authoring order.
  final List<ShapeSlot> sizes;

  /// The radius slot names, in order.
  List<String> get radiusNames => <String>[for (final s in radii) s.name];

  /// The density size slot names, in order.
  List<String> get sizeNames => <String>[for (final s in sizes) s.name];

  static List<ShapeSlot> _parseSlots(
    Object? raw, {
    required String file,
    required String in_,
  }) {
    if (raw is! List) {
      throw TokenError('shape contract "$in_" must be an array', file: file);
    }
    final out = <ShapeSlot>[];
    for (final entry in raw) {
      if (entry is! Map<String, Object?>) {
        throw TokenError('a "$in_" slot must be an object', file: file);
      }
      final name = _requiredString(entry, 'name', file: file, in_: in_);
      final legacy = _requiredString(entry, 'legacy', file: file, in_: in_);
      final description = _requiredString(
        entry,
        'description',
        file: file,
        in_: in_,
      );
      validateMemberName(name, file: file, path: '$in_.$name');
      out.add(ShapeSlot(name: name, legacy: legacy, description: description));
    }
    return out;
  }

  static List<DensityModeValue> _parseModeValues(
    Object? raw, {
    required String file,
  }) {
    if (raw is! List || raw.isEmpty) {
      throw TokenError(
        'density mode "values" must be a non-empty array',
        file: file,
      );
    }
    final out = <DensityModeValue>[];
    final seen = <String>{};
    final seenVisualDensities = <String>{};
    for (final entry in raw) {
      if (entry is! Map<String, Object?>) {
        throw TokenError('a density mode value must be an object', file: file);
      }
      final name = _requiredString(
        entry,
        'name',
        file: file,
        in_: 'mode value',
      );
      final visualDensity = _requiredString(
        entry,
        'visualDensity',
        file: file,
        in_: 'mode value',
      );
      final description = _requiredString(
        entry,
        'description',
        file: file,
        in_: 'mode value',
      );
      validateMemberName(name, file: file, path: 'density.mode.values.$name');
      if (!seen.add(name)) {
        throw TokenError('duplicate density mode value "$name"', file: file);
      }
      if (!_allowedVisualDensities.contains(visualDensity)) {
        throw TokenError(
          'density mode "$name" maps to VisualDensity.$visualDensity, which is '
          'not a supported constant (${_allowedVisualDensities.join(', ')})',
          file: file,
        );
      }
      if (!seenVisualDensities.add(visualDensity)) {
        throw TokenError(
          'two density modes map to VisualDensity.$visualDensity; each mode '
          'needs a distinct VisualDensity so the reverse (fromLegacy) mapping '
          'is unambiguous',
          file: file,
        );
      }
      out.add(
        DensityModeValue(
          name: name,
          visualDensity: visualDensity,
          description: description,
        ),
      );
    }
    return out;
  }

  static void _rejectReserved(List<String> names, {required String file}) {
    for (final name in names) {
      if (_reservedShapeNames.contains(name)) {
        throw TokenError(
          'shape slot "$name" collides with a member every generated '
          'FormaShape/FormaDensity declares, or a local its lerp/== bodies use '
          '(copyWith, lerp, fromLegacy, toLegacy, visualDensity, identical, a, '
          'b, t, other); rename the slot',
          file: file,
        );
      }
    }
  }

  static void _rejectDuplicates(
    List<String> names, {
    required String what,
    required String file,
  }) {
    final seen = <String>{};
    for (final name in names) {
      if (!seen.add(name)) {
        throw TokenError('duplicate $what slot "$name"', file: file);
      }
    }
  }

  static Map<String, Object?> _object(
    Map<String, Object?> json,
    String key, {
    required String file,
  }) {
    final v = json[key];
    if (v is! Map<String, Object?>) {
      throw TokenError('shape contract "$key" must be an object', file: file);
    }
    return v;
  }

  static String _requiredString(
    Map<String, Object?> m,
    String key, {
    required String file,
    required String in_,
  }) {
    final v = m[key];
    if (v is! String) {
      throw TokenError(
        'shape contract $in_ "$key" must be a string',
        file: file,
      );
    }
    return v;
  }
}
