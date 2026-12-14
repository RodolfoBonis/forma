/// The Forma v4 elevation & motion contract: the `FormaElevation` levels and
/// the `FormaMotion` durations and easing curves every brand fills, each slot's
/// dartdoc, and the class names/paths the generator emits. Unlike shape, there
/// is no legacy `forma_foundation` extension to bridge, so there is no
/// `fromLegacy`/`toLegacy` here — brands take the shared core defaults (authored
/// under `tokens/core/`) and may override any slot.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

/// Member names that would clash with a member every generated
/// `FormaElevation`/`FormaMotion` already declares, so a slot of that name
/// would not compile.
const _reservedEffectsNames = <String>{'copyWith', 'lerp'};

/// Member names that collide with a static every generated effects *holder*
/// (the core defaults and each per-brand holder) already declares, so a slot of
/// that name would emit two members and not compile.
const _reservedHolderStatics = <String>{'elevation', 'motion'};

/// Identifiers the generated `lerp` factory and `==`/`hashCode` bodies use as
/// locals, parameters or `dart:core` calls; a slot of that name would shadow
/// them and fail to compile (or silently mis-compile). `identical` is the
/// `dart:core` call in `==`; `a`, `b` and `t` are the `lerp` parameters;
/// `other` is the `==` parameter (the unqualified `other.x == x` pattern, kept
/// lint-clean under `unnecessary_this`, would compare the field to the whole
/// object when the slot is `other`).
const _reservedLocals = <String>{'identical', 'a', 'b', 't', 'other'};

/// One slot on a generated effects class: the member name and its dartdoc.
class EffectsSlot {
  /// Creates an [EffectsSlot].
  const new({required this.name, required this.description});

  /// The slot name (the generated field name, e.g. `level1`, `fast`).
  final String name;

  /// One-line description, emitted as dartdoc.
  final String description;
}

/// The parsed v4 elevation & motion contract.
class EffectsContract {
  /// Creates an [EffectsContract].
  const new({
    required this.rootTarget,
    required this.defaultsTarget,
    required this.defaultsClass,
    required this.elevationClass,
    required this.elevationDescription,
    required this.levels,
    required this.motionClass,
    required this.motionDescription,
    required this.durations,
    required this.easing,
  });

  /// Parses `tokens/contract/forma_effects_contract.json`.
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
    validateMemberName(defaultsClass, file: file, path: 'root.defaultsClass');

    final elevation = _object(json, 'elevation', file: file);
    final elevationClass = _string(
      elevation,
      'class',
      file: file,
      in_: 'elevation',
    );
    final elevationDescription = _string(
      elevation,
      'description',
      file: file,
      in_: 'elevation',
    );
    validateMemberName(elevationClass, file: file, path: 'elevation.class');
    final levels = _slots(
      elevation['levels'],
      file: file,
      in_: 'elevation.levels',
    );

    final motion = _object(json, 'motion', file: file);
    final motionClass = _string(motion, 'class', file: file, in_: 'motion');
    final motionDescription = _string(
      motion,
      'description',
      file: file,
      in_: 'motion',
    );
    validateMemberName(motionClass, file: file, path: 'motion.class');
    final durations = _slots(
      motion['durations'],
      file: file,
      in_: 'motion.durations',
    );
    final easing = _slots(motion['easing'], file: file, in_: 'motion.easing');

    final allSlots = <EffectsSlot>[...levels, ...durations, ...easing];
    _rejectReserved(allSlots, file: file);
    _rejectLocals(allSlots, file: file);
    _rejectHolderStatics(allSlots, file: file);
    // Every slot is exposed as a sibling static on each generated holder, so a
    // name used by two slots anywhere — even one in elevation and one in motion
    // — would emit two members with the same name and not compile.
    _rejectDuplicates(allSlots, what: 'effects', file: file);
    // Each contract class'''s generated hashCode calls Object.hash, which takes
    // two or more arguments, so a group with a single slot would not compile.
    _requireHashable(levels, group: elevationClass, file: file);
    _requireHashable(
      <EffectsSlot>[...durations, ...easing],
      group: motionClass,
      file: file,
    );

    return EffectsContract(
      rootTarget: rootTarget,
      defaultsTarget: defaultsTarget,
      defaultsClass: defaultsClass,
      elevationClass: elevationClass,
      elevationDescription: elevationDescription,
      levels: levels,
      motionClass: motionClass,
      motionDescription: motionDescription,
      durations: durations,
      easing: easing,
    );
  }

  /// Output path (without extension) for the generated contract classes,
  /// relative to the foundation package dir.
  final String rootTarget;

  /// Output path (without extension) for the generated core-defaults holder.
  final String defaultsTarget;

  /// The core-defaults holder class name (e.g. `FormaEffectsDefaults`).
  final String defaultsClass;

  /// The `FormaElevation` class name.
  final String elevationClass;

  /// The `FormaElevation` class dartdoc.
  final String elevationDescription;

  /// The elevation level slots, in authoring order.
  final List<EffectsSlot> levels;

  /// The `FormaMotion` class name.
  final String motionClass;

  /// The `FormaMotion` class dartdoc.
  final String motionDescription;

  /// The motion duration slots, in authoring order.
  final List<EffectsSlot> durations;

  /// The motion easing (curve) slots, in authoring order.
  final List<EffectsSlot> easing;

  /// The elevation level names, in order.
  List<String> get levelNames => <String>[for (final s in levels) s.name];

  /// The motion duration names, in order.
  List<String> get durationNames => <String>[for (final s in durations) s.name];

  /// The motion easing names, in order.
  List<String> get easingNames => <String>[for (final s in easing) s.name];

  static List<EffectsSlot> _slots(
    Object? raw, {
    required String file,
    required String in_,
  }) {
    if (raw is! List || raw.isEmpty) {
      throw TokenError(
        'effects contract "$in_" must be a non-empty array',
        file: file,
      );
    }
    final out = <EffectsSlot>[];
    for (final entry in raw) {
      if (entry is! Map<String, Object?>) {
        throw TokenError('a "$in_" slot must be an object', file: file);
      }
      final name = _string(entry, 'name', file: file, in_: in_);
      final description = _string(entry, 'description', file: file, in_: in_);
      validateMemberName(name, file: file, path: '$in_.$name');
      out.add(EffectsSlot(name: name, description: description));
    }
    return out;
  }

  static void _rejectReserved(List<EffectsSlot> slots, {required String file}) {
    for (final slot in slots) {
      if (_reservedEffectsNames.contains(slot.name)) {
        throw TokenError(
          'effects slot "${slot.name}" collides with a member every generated '
          'FormaElevation/FormaMotion declares (copyWith, lerp); rename the slot',
          file: file,
        );
      }
    }
  }

  static void _rejectLocals(List<EffectsSlot> slots, {required String file}) {
    for (final slot in slots) {
      if (_reservedLocals.contains(slot.name)) {
        throw TokenError(
          'effects slot "${slot.name}" collides with a local the generated '
          'lerp/== bodies use (${_reservedLocals.join(', ')}); rename the slot',
          file: file,
        );
      }
    }
  }

  static void _rejectHolderStatics(
    List<EffectsSlot> slots, {
    required String file,
  }) {
    for (final slot in slots) {
      if (_reservedHolderStatics.contains(slot.name)) {
        throw TokenError(
          'effects slot "${slot.name}" collides with a static every generated '
          'effects holder declares (elevation, motion); rename the slot',
          file: file,
        );
      }
    }
  }

  static void _requireHashable(
    List<EffectsSlot> slots, {
    required String group,
    required String file,
  }) {
    if (slots.length < 2) {
      throw TokenError(
        '$group needs at least two slots: its generated hashCode calls '
        'Object.hash, which takes two or more arguments',
        file: file,
      );
    }
  }

  static void _rejectDuplicates(
    List<EffectsSlot> slots, {
    required String what,
    required String file,
  }) {
    final seen = <String>{};
    for (final slot in slots) {
      if (!seen.add(slot.name)) {
        throw TokenError('duplicate $what slot "${slot.name}"', file: file);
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
      throw TokenError('effects contract "$key" must be an object', file: file);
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
        'effects contract $in_ "$key" must be a string',
        file: file,
      );
    }
    return v;
  }
}
