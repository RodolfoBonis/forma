/// The Forma v4 grouped colour contract: the `FormaColors` groups every brand
/// x mode fills, and the contrast pairs (in v4 names).
///
/// This is the v4-shaped front end; [Contract] remains the generic slot/contrast
/// engine the pipeline validates against (built via `toValidationContract`).
library;

import 'package:forma_tokens/src/contract.dart';
import 'package:forma_tokens/src/model.dart';
import 'package:forma_tokens/src/names.dart';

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

    // The v4 path set, used to validate the contrast pairs.
    final v4Paths = <String>{for (final g in groups) ...g.paths};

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

  /// The contrast pairs (in v4 token names).
  final List<ContrastPair> contrast;

  /// Every v4 token dotted path, in group/token order.
  List<String> get v4Paths => <String>[for (final g in groups) ...g.paths];

  /// Builds the generic [Contract] the pipeline validates each mode against:
  /// every v4 token is a required slot, and the contrast pairs carry over
  /// unchanged.
  Contract toValidationContract() {
    final slots = <String, SlotSpec>{
      for (final path in v4Paths) path: SlotSpec(name: path, required: true),
    };
    return Contract(slots: slots, contrast: contrast);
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
