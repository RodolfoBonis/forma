/// The Forma v4 component-token contract: the components the generator emits,
/// each with its aggregate field name, its token class and its typed slots.
///
/// A component stops hard-coding a design decision and reads it from the theme;
/// the contract gives a core default (authored under `tokens/core/`) and a
/// brand overrides only the slots that differ (in
/// `tokens/brands/<brand>/components.json`). Adding a fourth component or a slot
/// is a JSON change only — the emitter and the pipeline are driven entirely by
/// this contract and the [componentSlotKinds] table.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';
import 'package:forma_tokens/src/values.dart';

/// How the generator treats one component-slot [TokenType]: the Dart type it
/// emits for the field, the imports that type and its interpolation need, the
/// literal it emits for a resolved value (validating it on the way), and how
/// two values interpolate in the generated `lerp`.
///
/// This table is the single source of truth shared by the contract (the
/// whitelist of allowed slot types), the pipeline (literal emission and
/// validation) and the emitter (field type, lerp expression and imports). A
/// slot type absent from [componentSlotKinds] is rejected by the contract, so
/// the emitter and pipeline never fall back to a default type — adding a new
/// slot type is a single new entry here plus the value parser/literal it needs.
class ComponentSlotKind {
  /// Creates a [ComponentSlotKind].
  const new({
    required this.dartType,
    required this.imports,
    required this.literal,
    required this.lerp,
  });

  /// The Dart type the emitter writes for a slot field (e.g. `FontWeight`).
  final String dartType;

  /// The import statements the generated file needs to name [dartType] and to
  /// interpolate it (e.g. `dart:ui show lerpDouble` for a `double`).
  final List<String> imports;

  /// Emits the Dart literal for a resolved [TokenValue], throwing a
  /// [TokenError] (naming `file`/`path`) when the value is out of range for the
  /// type.
  final String Function(TokenValue value, {required String file, String? path})
  literal;

  /// The `lerp` expression interpolating the field named `field` between the
  /// two operands the generated `lerp` factory binds to `a` and `b`.
  final String Function(String field) lerp;
}

String _dimensionLiteral(
  TokenValue value, {
  required String file,
  String? path,
}) {
  if (value is! DimensionValue) {
    throw TokenError(
      'internal: expected a dimension, got ${value.type.wire}',
      file: file,
      path: path,
    );
  }
  if (!value.value.isFinite || value.value < 0) {
    throw TokenError(
      'component slot "$path" must be a finite, non-negative dimension (got '
      '${numLiteral(value.value)})',
      file: file,
      path: path,
    );
  }
  return numLiteral(value.value);
}

String _fontWeightLiteral(
  TokenValue value, {
  required String file,
  String? path,
}) {
  if (value is! FontWeightValue) {
    throw TokenError(
      'internal: expected a fontWeight, got ${value.type.wire}',
      file: file,
      path: path,
    );
  }
  final weight = value.weight;
  if (weight < 100 || weight > 900 || weight % 100 != 0) {
    throw TokenError(
      'component slot "$path" fontWeight $weight is not a Flutter FontWeight '
      'constant (the nine weights are 100..900 in steps of 100); author one of '
      'those',
      file: file,
      path: path,
    );
  }
  return 'FontWeight.w$weight';
}

String _colorLiteral(TokenValue value, {required String file, String? path}) {
  if (value is! ColorValue) {
    throw TokenError(
      'internal: expected a color, got ${value.type.wire}',
      file: file,
      path: path,
    );
  }
  return colorLiteral(value);
}

String _durationLiteral(
  TokenValue value, {
  required String file,
  String? path,
}) {
  if (value is! DurationValue) {
    throw TokenError(
      'internal: expected a duration, got ${value.type.wire}',
      file: file,
      path: path,
    );
  }
  return durationLiteral(value);
}

String _lerpDouble(String field) => 'lerpDouble(a.$field, b.$field, t)!';
String _lerpFontWeight(String field) =>
    'FontWeight.lerp(a.$field, b.$field, t)!';
String _lerpColor(String field) => 'Color.lerp(a.$field, b.$field, t)!';
String _lerpDuration(String field) => 'lerpDuration(a.$field, b.$field, t)';

const _dartUiLerpDouble = "import 'dart:ui' show lerpDouble;";
const _materialUi = "import 'package:material_ui/material_ui.dart';";

/// The component-slot types the generator supports, each described once. A
/// slot's `type` must be one of these; the contract rejects any other.
const componentSlotKinds = <TokenType, ComponentSlotKind>{
  TokenType.dimension: ComponentSlotKind(
    dartType: 'double',
    imports: <String>[_dartUiLerpDouble],
    literal: _dimensionLiteral,
    lerp: _lerpDouble,
  ),
  TokenType.fontWeight: ComponentSlotKind(
    dartType: 'FontWeight',
    imports: <String>[_materialUi],
    literal: _fontWeightLiteral,
    lerp: _lerpFontWeight,
  ),
  TokenType.color: ComponentSlotKind(
    dartType: 'Color',
    imports: <String>[_materialUi],
    literal: _colorLiteral,
    lerp: _lerpColor,
  ),
  TokenType.duration: ComponentSlotKind(
    dartType: 'Duration',
    imports: <String>[_materialUi],
    literal: _durationLiteral,
    lerp: _lerpDuration,
  ),
};

/// Member names every generated component token class and the aggregate
/// declare, so a slot or component field of that name would redeclare the
/// member and not compile.
const _reservedMembers = <String>{'copyWith', 'lerp'};

/// The capitalised Dart type names the emitter writes for a slot field (from
/// [componentSlotKinds]). A slot of one of these names would shadow the type it
/// is declared with — and the same type used by a sibling slot — so the class
/// would not compile. `double` is lower-case and already rejected by
/// [validateMemberName]'s emitted-type check.
final _emittedTypeNames = <String>{
  for (final kind in componentSlotKinds.values)
    if (kind.dartType[0].toUpperCase() == kind.dartType[0]) kind.dartType,
};

/// Identifiers the generated `lerp` factory and `==`/`hashCode` bodies use as
/// locals, parameters or `dart:core` calls, so a slot or field of that name
/// would shadow them and either fail to compile or silently mis-compile.
/// `identical` is the `dart:core` call in `==`; `a`, `b` and `t` are the `lerp`
/// parameters; `other` is the `==` parameter (the unqualified `other.x == x`
/// pattern — kept lint-clean under `unnecessary_this` — would compare the field
/// to the whole object when `x` is `other`).
const _reservedLocals = <String>{'identical', 'a', 'b', 't', 'other'};

/// One typed slot on a component token class: the member name, its DTCG type
/// and its dartdoc.
class ComponentSlot {
  /// Creates a [ComponentSlot].
  const new({
    required this.name,
    required this.type,
    required this.description,
  });

  /// The slot name (the generated field name, e.g. `labelWeight`).
  final String name;

  /// The slot's token type (one of [componentSlotKinds]).
  final TokenType type;

  /// One-line description, emitted as dartdoc.
  final String description;

  /// How the generator treats this slot's [type].
  ComponentSlotKind get kind => componentSlotKinds[type]!;
}

/// One component on the contract: its aggregate field name, its token class
/// name, its dartdoc and its slots (in authoring order).
class ComponentDef {
  /// Creates a [ComponentDef].
  const new({
    required this.field,
    required this.className,
    required this.description,
    required this.slots,
  });

  /// The field on the aggregate [ComponentsContract.aggregateClass]
  /// (e.g. `badge`), read as `context.forma.components.badge`.
  final String field;

  /// The token class name (e.g. `FormaBadgeTokens`).
  final String className;

  /// One-line description, emitted as the class dartdoc.
  final String description;

  /// The component's slots, in authoring order.
  final List<ComponentSlot> slots;

  /// The slot names, in order.
  List<String> get slotNames => <String>[for (final s in slots) s.name];
}

/// The parsed v4 component-token contract.
class ComponentsContract {
  /// Creates a [ComponentsContract].
  const new({
    required this.rootTarget,
    required this.defaultsTarget,
    required this.defaultsClass,
    required this.aggregateClass,
    required this.aggregateDescription,
    required this.components,
  });

  /// Parses `tokens/contract/forma_components_contract.json`.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final root = _object(json, 'root', file: file);
    final rootTarget = _string(root, 'target', file: file, in_: 'root');
    final defaultsTarget = _string(
      root,
      'defaultsTarget',
      file: file,
      in_: 'root',
    );
    final defaultsClass = _string(
      root,
      'defaultsClass',
      file: file,
      in_: 'root',
    );
    final aggregateClass = _string(root, 'class', file: file, in_: 'root');
    final aggregateDescription = _string(
      root,
      'description',
      file: file,
      in_: 'root',
    );
    validateMemberName(defaultsClass, file: file, path: 'root.defaultsClass');
    validateMemberName(aggregateClass, file: file, path: 'root.class');
    if (defaultsClass == aggregateClass) {
      throw TokenError(
        'the aggregate class and the defaults class are both named '
        '"$aggregateClass"; they must differ',
        file: file,
      );
    }

    final rawComponents = json['components'];
    if (rawComponents is! List || rawComponents.isEmpty) {
      throw TokenError(
        'components contract "components" must be a non-empty array',
        file: file,
      );
    }

    // A component class may not reuse the aggregate or defaults class name, or
    // it would declare a second class of that name in the generated file.
    final structuralClasses = <String>{aggregateClass, defaultsClass};

    final components = <ComponentDef>[];
    final seenFields = <String>{};
    final seenClasses = <String>{};
    for (final raw in rawComponents) {
      if (raw is! Map<String, Object?>) {
        throw TokenError('a "components" entry must be an object', file: file);
      }
      final field = _string(raw, 'field', file: file, in_: 'components');
      final className = _string(raw, 'class', file: file, in_: 'components');
      final description = _string(
        raw,
        'description',
        file: file,
        in_: 'components',
      );
      validateMemberName(field, file: file, path: 'components.$field');
      _rejectReservedMember(field, what: 'component field', file: file);
      validateMemberName(className, file: file, path: 'components.$className');
      if (structuralClasses.contains(className)) {
        throw TokenError(
          'component class "$className" collides with the aggregate or '
          'defaults class of the same name; rename it',
          file: file,
        );
      }
      if (!seenFields.add(field)) {
        throw TokenError('duplicate component field "$field"', file: file);
      }
      if (!seenClasses.add(className)) {
        throw TokenError('duplicate component class "$className"', file: file);
      }

      final rawSlots = raw['slots'];
      if (rawSlots is! List || rawSlots.isEmpty) {
        throw TokenError(
          'component "$field" "slots" must be a non-empty array',
          file: file,
        );
      }
      final slots = <ComponentSlot>[];
      final seenSlots = <String>{};
      for (final rawSlot in rawSlots) {
        if (rawSlot is! Map<String, Object?>) {
          throw TokenError(
            'a slot of component "$field" must be an object',
            file: file,
          );
        }
        final name = _string(
          rawSlot,
          'name',
          file: file,
          in_: 'components.$field.slots',
        );
        final typeRaw = _string(
          rawSlot,
          'type',
          file: file,
          in_: 'components.$field.slots',
        );
        final slotDescription = _string(
          rawSlot,
          'description',
          file: file,
          in_: 'components.$field.slots',
        );
        validateMemberName(name, file: file, path: '$field.$name');
        _rejectReservedMember(name, what: 'slot', file: file);
        final type = TokenType.parse(typeRaw, file: file, path: '$field.$name');
        final kind = componentSlotKinds[type];
        if (kind == null) {
          throw TokenError(
            'component slot "$field.$name" has unsupported type "$typeRaw"; a '
            'component slot is one of '
            '${componentSlotKinds.keys.map((t) => t.wire).join(', ')}',
            file: file,
            path: '$field.$name',
          );
        }
        if (_emittedTypeNames.contains(name)) {
          throw TokenError(
            'slot "$name" collides with a Dart type the emitter writes for a '
            'slot field ($name); rename it',
            file: file,
          );
        }
        if (!seenSlots.add(name)) {
          throw TokenError(
            'duplicate slot "$name" in component "$field"',
            file: file,
          );
        }
        slots.add(
          ComponentSlot(name: name, type: type, description: slotDescription),
        );
      }
      components.add(
        ComponentDef(
          field: field,
          className: className,
          description: description,
          slots: slots,
        ),
      );
    }

    return ComponentsContract(
      rootTarget: rootTarget,
      defaultsTarget: defaultsTarget,
      defaultsClass: defaultsClass,
      aggregateClass: aggregateClass,
      aggregateDescription: aggregateDescription,
      components: components,
    );
  }

  /// Output path (without extension) for the generated aggregate + token
  /// classes, relative to the foundation package dir.
  final String rootTarget;

  /// Output path (without extension) for the generated core-defaults holder.
  final String defaultsTarget;

  /// The core-defaults holder class name (e.g. `FormaComponentDefaults`).
  final String defaultsClass;

  /// The aggregate class name (e.g. `FormaComponents`).
  final String aggregateClass;

  /// The aggregate class dartdoc.
  final String aggregateDescription;

  /// The components, in authoring order.
  final List<ComponentDef> components;

  /// The aggregate field names, in order.
  List<String> get fieldNames => <String>[for (final c in components) c.field];

  /// Every slot [TokenType] used anywhere in the contract.
  Set<TokenType> get slotTypesUsed => <TokenType>{
    for (final c in components)
      for (final s in c.slots) s.type,
  };

  /// Whether any slot anywhere is a dimension (so the generator needs
  /// `lerpDouble`).
  bool get hasDimension => slotTypesUsed.contains(TokenType.dimension);

  /// Whether any slot anywhere is a fontWeight (so the generator needs the
  /// `FontWeight` type).
  bool get hasFontWeight => slotTypesUsed.contains(TokenType.fontWeight);

  /// The import statements the generated contract-classes file needs: the union
  /// of each used slot type's imports, plus `@immutable`'s source (which
  /// `material_ui` already provides, so a plain `flutter/foundation` import is
  /// only added when no used type pulls `material_ui`). Sorted for a stable
  /// diff.
  List<String> get contractImports {
    final stmts = <String>{};
    var hasMaterialUi = false;
    for (final type in slotTypesUsed) {
      for (final imp in componentSlotKinds[type]!.imports) {
        stmts.add(imp);
        if (imp == _materialUi) hasMaterialUi = true;
      }
    }
    if (!hasMaterialUi) stmts.add("import 'package:flutter/foundation.dart';");
    return stmts.toList()..sort();
  }

  static void _rejectReservedMember(
    String name, {
    required String what,
    required String file,
  }) {
    if (_reservedMembers.contains(name)) {
      throw TokenError(
        '$what "$name" collides with a member every generated component token '
        'class declares (${_reservedMembers.join(', ')}); rename it',
        file: file,
      );
    }
    if (_reservedLocals.contains(name)) {
      throw TokenError(
        '$what "$name" collides with a local the generated lerp/== bodies use '
        '(${_reservedLocals.join(', ')}); rename it',
        file: file,
      );
    }
  }

  static Map<String, Object?> _object(
    Map<String, Object?> json,
    String key, {
    required String file,
  }) {
    final v = json[key];
    if (v is! Map<String, Object?>) {
      throw TokenError(
        'components contract "$key" must be an object',
        file: file,
      );
    }
    return v;
  }

  static String _string(
    Map<String, Object?> m,
    String key, {
    required String file,
    required String in_,
  }) {
    final v = m[key];
    if (v is! String) {
      throw TokenError(
        'components contract $in_ "$key" must be a string',
        file: file,
      );
    }
    return v;
  }
}
