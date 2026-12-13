/// The Forma v4 grouped colour contract: the `FormaColors` groups every brand
/// x mode fills, the legacy `FormaThemeExtension` slot -> v4 token mapping used
/// to generate the legacy holder, and the contrast pairs (in v4 names).
///
/// This is the v4-shaped front end; [Contract] remains the generic slot/contrast
/// engine the pipeline validates against (built via `toValidationContract`).
library;

import 'package:forma_tokens/src/contract.dart';
import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

/// The canonical set of `FormaThemeExtension` slots the legacy mapping must
/// cover exactly (26 required + 5 optional). A mapping that misses one, or adds
/// one that is not a real legacy slot, fails the build — the mapping is total.
const canonicalLegacySlots = <String>{
  'appBackground',
  'cardBackground',
  'primaryColor',
  'primarySurface',
  'primaryBorder',
  'secondaryColor',
  'secondarySurface',
  'accentColor',
  'accentSurface',
  'textPrimary',
  'textMuted',
  'textHint',
  'border',
  'borderStrong',
  'successColor',
  'successSurface',
  'successText',
  'warningColor',
  'warningSurface',
  'warningText',
  'urgencySurface',
  'errorColor',
  'errorSurface',
  'errorText',
  'infoSurface',
  'infoText',
  'primaryHover',
  'primaryPress',
  'primarySubtle',
  'onPrimary',
  'surfaceElevated',
};

/// The legacy `FormaThemeExtension` slots that are nullable (optional) fields,
/// read through a `resolved*` getter so an unset optional falls back to what
/// components actually render today.
const optionalLegacySlots = <String>{
  'primaryHover',
  'primaryPress',
  'primarySubtle',
  'onPrimary',
  'surfaceElevated',
};

/// The `FormaThemeExtension.resolved*` getter name for an optional legacy slot
/// (e.g. `primaryHover` -> `resolvedPrimaryHover`).
String resolvedLegacyGetter(String slot) =>
    'resolved${slot[0].toUpperCase()}${slot.substring(1)}';

/// One token within a v4 colour group (its name and dartdoc description).
class ColorTokenDef {
  /// Creates a [ColorTokenDef].
  const new({required this.name, required this.description});

  /// The token's member name within its group class (e.g. `canvas`).
  final String name;

  /// One-line description, emitted as dartdoc.
  final String description;
}

/// One v4 colour group: a field on `FormaColors` backed by its own class.
///
/// A plain group (e.g. `bg`) carries a flat list of [tokens]. The `feedback`
/// group additionally carries [tones] and a [toneClass]: each of its tokens is
/// a tone-triple (`solid`/`soft`/`onSoft`), not a single colour.
class ColorGroup {
  /// Creates a [ColorGroup].
  const new({
    required this.field,
    required this.className,
    required this.description,
    required this.tokens,
    this.toneClass,
    this.toneDescription,
    this.tones = const <ColorTokenDef>[],
  });

  /// The `FormaColors` field name (e.g. `bg`, `feedback`).
  final String field;

  /// The group's Dart class (e.g. `FormaBgColors`).
  final String className;

  /// Class-level dartdoc.
  final String description;

  /// The group's tokens (colours, or — for feedback — tone-triples).
  final List<ColorTokenDef> tokens;

  /// For the feedback group: the per-token tone class (`FormaFeedbackTone`).
  final String? toneClass;

  /// For the feedback group: the tone class's dartdoc.
  final String? toneDescription;

  /// For the feedback group: the tones (`solid`, `soft`, `onSoft`).
  final List<ColorTokenDef> tones;

  /// Whether this group's tokens are tone-triples rather than single colours.
  bool get isFeedback => toneClass != null;

  /// The dotted v4 token paths this group contributes, in order.
  Iterable<String> get paths sync* {
    for (final t in tokens) {
      if (isFeedback) {
        for (final tone in tones) {
          yield '$field.${t.name}.${tone.name}';
        }
      } else {
        yield '$field.${t.name}';
      }
    }
  }
}

/// The parsed v4 colour contract.
class ColorContract {
  /// Creates a [ColorContract].
  const new({
    required this.rootClass,
    required this.rootTarget,
    required this.rootDescription,
    required this.groups,
    required this.legacyMap,
    required this.legacyOnly,
    required this.legacyOrder,
    required this.legacyFallbacks,
    required this.contrast,
  });

  /// Parses `tokens/contract/forma_contract.json` (v4 shape).
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final rootRaw = json['root'];
    if (rootRaw is! Map<String, Object?>) {
      throw TokenError('contract "root" must be an object', file: file);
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
    // The root class name must be a legal Dart identifier.
    validateMemberName(rootClass, file: file, path: 'root.class');

    final groupsRaw = json['groups'];
    if (groupsRaw is! List) {
      throw TokenError('contract "groups" must be an array', file: file);
    }
    final groups = <ColorGroup>[
      for (final g in groupsRaw) _parseGroup(g, file: file),
    ];

    // Reject anything that would collide on a generated Dart name: two groups
    // on the same field or class, a group token/tone colliding within its
    // group, or a class name reused across groups / the tone class / the root.
    _validateNameUniqueness(groups, rootClass: rootClass, file: file);

    // Build the v4 path set to validate the mapping/contrast against.
    final v4Paths = <String>{for (final g in groups) ...g.paths};

    final legacyRaw = json['legacy'];
    if (legacyRaw is! Map<String, Object?>) {
      throw TokenError('contract "legacy" must be an object', file: file);
    }
    final legacyMap = <String, String>{};
    final legacyOnly = <String, String>{};
    final legacyOrder = <String>[];
    // v4 token -> the single legacy slot that maps to it, to enforce that the
    // mapping is one-to-one as well as total.
    final mappedBy = <String, String>{};
    for (final entry in legacyRaw.entries) {
      legacyOrder.add(entry.key);
      final v = entry.value;
      if (v is String) {
        if (!v4Paths.contains(v)) {
          throw TokenError(
            'legacy slot "${entry.key}" maps to "$v", which is not a v4 token',
            file: file,
          );
        }
        final existing = mappedBy[v];
        if (existing != null) {
          throw TokenError(
            'legacy slots "$existing" and "${entry.key}" both map to the v4 '
            'token "$v"; the mapping must be one-to-one',
            file: file,
          );
        }
        mappedBy[v] = entry.key;
        legacyMap[entry.key] = v;
      } else if (v is Map<String, Object?> && v['legacyOnly'] == true) {
        final desc = v['description'];
        legacyOnly[entry.key] = desc is String ? desc : '';
      } else {
        throw TokenError(
          'legacy slot "${entry.key}" must map to a v4 token path (string) or '
          'be declared {"legacyOnly": true}',
          file: file,
        );
      }
    }

    // The mapping must be total over the canonical legacy slot set.
    final covered = <String>{...legacyMap.keys, ...legacyOnly.keys};
    final missing = canonicalLegacySlots.difference(covered);
    if (missing.isNotEmpty) {
      throw TokenError(
        'legacy mapping is not total: missing slot(s) ${missing.join(', ')}',
        file: file,
      );
    }
    final unknown = covered.difference(canonicalLegacySlots);
    if (unknown.isNotEmpty) {
      throw TokenError(
        'legacy mapping has unknown slot(s) ${unknown.join(', ')} that are not '
        'FormaThemeExtension fields',
        file: file,
      );
    }

    final legacyFallbacks = _parseLegacyFallbacks(
      json['legacyFallbacks'],
      v4Paths: v4Paths,
      mappingTargets: mappedBy.keys.toSet(),
      file: file,
    );

    // Every v4 token must be reachable from the legacy contract: either a
    // legacy slot maps to it, or it declares a `legacyFallback` to a token that
    // one does. Exactly one — never both, never neither.
    final targets = mappedBy.keys.toSet();
    for (final path in v4Paths) {
      final isTarget = targets.contains(path);
      final hasFallback = legacyFallbacks.containsKey(path);
      if (isTarget && hasFallback) {
        throw TokenError(
          'v4 token "$path" is both a legacy mapping target and has a '
          'legacyFallback; it must be exactly one',
          file: file,
        );
      }
      if (!isTarget && !hasFallback) {
        throw TokenError(
          'v4 token "$path" has no legacy mapping and no legacyFallback; add a '
          'legacyFallback to the v4 token a legacy slot does map to',
          file: file,
        );
      }
    }

    final contrastRaw = json['contrast'];
    if (contrastRaw is! List) {
      throw TokenError('contract "contrast" must be an array', file: file);
    }
    final pairs = <ContrastPair>[];
    final seenPairIds = <String>{};
    for (final raw in contrastRaw) {
      if (raw is! Map<String, Object?>) {
        throw TokenError('contrast entry must be an object', file: file);
      }
      final fg = _optionalString(
        raw,
        'foreground',
        file: file,
        in_: 'contrast',
      );
      final bg = _optionalString(
        raw,
        'background',
        file: file,
        in_: 'contrast',
      );
      final min = raw['minRatio'];
      if (fg == null || bg == null || min is! num) {
        throw TokenError(
          'contrast entry needs "foreground", "background", "minRatio"',
          file: file,
        );
      }
      if (!v4Paths.contains(fg) || !v4Paths.contains(bg)) {
        throw TokenError(
          'contrast entry references unknown v4 token(s): $fg / $bg',
          file: file,
        );
      }
      final id =
          _optionalString(raw, 'id', file: file, in_: 'contrast') ??
          '$fg-on-$bg';
      if (!seenPairIds.add(id)) {
        throw TokenError('duplicate contrast pair id "$id"', file: file);
      }
      pairs.add(
        ContrastPair(
          id: id,
          foreground: fg,
          background: bg,
          minRatio: min.toDouble(),
        ),
      );
    }

    return ColorContract(
      rootClass: rootClass,
      rootTarget: rootTarget,
      rootDescription: rootDescription,
      groups: groups,
      legacyMap: legacyMap,
      legacyOnly: legacyOnly,
      legacyOrder: legacyOrder,
      legacyFallbacks: legacyFallbacks,
      contrast: pairs,
    );
  }

  /// The `FormaColors` root class name.
  final String rootClass;

  /// Output path (without extension) for the contract classes, relative to the
  /// foundation package dir.
  final String rootTarget;

  /// The root class dartdoc.
  final String? rootDescription;

  /// The v4 groups, in order.
  final List<ColorGroup> groups;

  /// Legacy slot -> v4 token path, for every mapped legacy slot.
  final Map<String, String> legacyMap;

  /// Legacy-only slot -> its description (not part of the v4 contract).
  final Map<String, String> legacyOnly;

  /// The legacy slots in authoring order (used to emit the legacy holder).
  final List<String> legacyOrder;

  /// v4 token (that no legacy slot maps to) -> the v4 token a legacy slot does
  /// map to, used to fill it in `FormaColors.fromLegacy`.
  final Map<String, String> legacyFallbacks;

  /// The contrast pairs (in v4 token names).
  final List<ContrastPair> contrast;

  /// Every v4 token dotted path, in group/token order.
  List<String> get v4Paths => <String>[for (final g in groups) ...g.paths];

  /// v4 token path -> the legacy slot that maps to it (the inverse of
  /// [legacyMap]; one-to-one by construction).
  Map<String, String> get _mappedBy => <String, String>{
    for (final e in legacyMap.entries) e.value: e.key,
  };

  /// The `FormaThemeExtension` expression (e.g. `legacy.primaryColor` or
  /// `legacy.resolvedOnPrimary`) that fills the v4 token [path] in
  /// `FormaColors.fromLegacy`.
  String legacyExprFor(String path) {
    final mappedBy = _mappedBy;
    final slot = mappedBy[path] ?? mappedBy[legacyFallbacks[path]];
    if (slot == null) {
      throw TokenError(
        'internal: v4 token "$path" has no legacy source',
        file: 'contract',
      );
    }
    return optionalLegacySlots.contains(slot)
        ? 'legacy.${resolvedLegacyGetter(slot)}'
        : 'legacy.$slot';
  }

  /// Builds the generic [Contract] the pipeline validates each mode against:
  /// every v4 token plus every legacy-only slot is a required slot, and the
  /// contrast pairs carry over unchanged.
  Contract toValidationContract() {
    final slots = <String, SlotSpec>{};
    for (final path in v4Paths) {
      slots[path] = SlotSpec(name: path, required: true);
    }
    for (final slot in legacyOnly.keys) {
      slots[slot] = SlotSpec(name: slot, required: true);
    }
    return Contract(slots: slots, contrast: contrast);
  }

  static Map<String, String> _parseLegacyFallbacks(
    Object? raw, {
    required Set<String> v4Paths,
    required Set<String> mappingTargets,
    required String file,
  }) {
    if (raw == null) return const <String, String>{};
    if (raw is! Map<String, Object?>) {
      throw TokenError(
        'contract "legacyFallbacks" must be an object',
        file: file,
      );
    }
    final out = <String, String>{};
    for (final entry in raw.entries) {
      final target = entry.value;
      if (target is! String) {
        throw TokenError(
          'legacyFallback for "${entry.key}" must be a string (a v4 token '
          'path)',
          file: file,
        );
      }
      if (!v4Paths.contains(entry.key)) {
        throw TokenError(
          'legacyFallback key "${entry.key}" is not a v4 token',
          file: file,
        );
      }
      if (!v4Paths.contains(target)) {
        throw TokenError(
          'legacyFallback for "${entry.key}" points at "$target", which is not '
          'a v4 token',
          file: file,
        );
      }
      if (!mappingTargets.contains(target)) {
        throw TokenError(
          'legacyFallback for "${entry.key}" points at "$target", which is not '
          'itself a legacy mapping target; a fallback must resolve to a mapped '
          'token directly (no chains)',
          file: file,
        );
      }
      out[entry.key] = target;
    }
    return out;
  }

  static ColorGroup _parseGroup(Object? raw, {required String file}) {
    if (raw is! Map<String, Object?>) {
      throw TokenError('contract group must be an object', file: file);
    }
    final field = _requiredString(raw, 'field', file: file, in_: 'group');
    final className = _requiredString(raw, 'class', file: file, in_: 'group');
    final description = _requiredString(
      raw,
      'description',
      file: file,
      in_: 'group',
    );
    final tokensRaw = raw['tokens'];
    if (tokensRaw is! List) {
      throw TokenError(
        'contract group "$field" needs "tokens" to be an array',
        file: file,
      );
    }
    // The field is a FormaColors member; the class is a Dart class name. Both
    // must be legal Dart identifiers.
    validateMemberName(field, file: file, path: 'group.$field');
    validateMemberName(className, file: file, path: 'group.$field.class');

    final tokens = <ColorTokenDef>[
      for (final t in tokensRaw) _parseToken(t, file: file, group: field),
    ];
    _validateTokenNamesUnique(tokens, group: field, what: 'token', file: file);

    final toneClass = _optionalString(
      raw,
      'toneClass',
      file: file,
      in_: 'group',
    );
    final tonesRaw = raw['tones'];
    if (tonesRaw != null && tonesRaw is! List) {
      throw TokenError(
        'contract group "$field" "tones" must be an array',
        file: file,
      );
    }
    final tones = <ColorTokenDef>[
      if (tonesRaw is List)
        for (final t in tonesRaw) _parseToken(t, file: file, group: field),
    ];
    if (toneClass != null) {
      if (tones.isEmpty) {
        throw TokenError(
          'feedback group "$field" needs non-empty "tones"',
          file: file,
        );
      }
      validateMemberName(toneClass, file: file, path: 'group.$field.toneClass');
      _validateTokenNamesUnique(tones, group: field, what: 'tone', file: file);
    }
    return ColorGroup(
      field: field,
      className: className,
      description: description,
      tokens: tokens,
      toneClass: toneClass,
      toneDescription: _optionalString(
        raw,
        'toneDescription',
        file: file,
        in_: 'group',
      ),
      tones: tones,
    );
  }

  static ColorTokenDef _parseToken(
    Object? raw, {
    required String file,
    required String group,
  }) {
    if (raw is! Map<String, Object?>) {
      throw TokenError('contract token must be an object', file: file);
    }
    final name = _requiredString(raw, 'name', file: file, in_: 'token');
    final description = _requiredString(
      raw,
      'description',
      file: file,
      in_: 'token',
    );
    // The token name becomes a Dart member on its group class (and, in a mode
    // file, a path segment); reject a reserved word (`default`) or an illegal
    // identifier here rather than letting the generated Dart fail to parse.
    validateMemberName(name, file: file, path: '$group.$name');
    return ColorTokenDef(name: name, description: description);
  }

  /// Rejects two groups that would emit the same field or class name, and any
  /// group/tone class that collides with another class or the root class.
  static void _validateNameUniqueness(
    List<ColorGroup> groups, {
    required String rootClass,
    required String file,
  }) {
    final seenFields = <String>{};
    final seenClasses = <String, String>{rootClass: 'root'};
    for (final g in groups) {
      if (!seenFields.add(g.field)) {
        throw TokenError(
          'two contract groups share the field name "${g.field}"',
          file: file,
        );
      }
      final fieldOwner = seenClasses[g.className];
      if (fieldOwner != null) {
        throw TokenError(
          'contract class "${g.className}" (group "${g.field}") collides with '
          '$fieldOwner; each generated class needs a unique name',
          file: file,
        );
      }
      seenClasses[g.className] = 'group "${g.field}"';
      final toneClass = g.toneClass;
      if (toneClass != null) {
        final toneOwner = seenClasses[toneClass];
        if (toneOwner != null) {
          throw TokenError(
            'tone class "$toneClass" (group "${g.field}") collides with '
            '$toneOwner; each generated class needs a unique name',
            file: file,
          );
        }
        seenClasses[toneClass] = 'tone class of group "${g.field}"';
      }
    }
  }

  static void _validateTokenNamesUnique(
    List<ColorTokenDef> tokens, {
    required String group,
    required String what,
    required String file,
  }) {
    final seen = <String>{};
    for (final t in tokens) {
      if (!seen.add(t.name)) {
        throw TokenError(
          'duplicate $what name "${t.name}" in group "$group"',
          file: file,
        );
      }
    }
  }

  static String _requiredString(
    Map<String, Object?> m,
    String key, {
    required String file,
    required String in_,
  }) {
    final v = m[key];
    if (v is! String) {
      throw TokenError('contract $in_ "$key" must be a string', file: file);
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
      throw TokenError('contract $in_ "$key" must be a string', file: file);
    }
    return v;
  }
}
