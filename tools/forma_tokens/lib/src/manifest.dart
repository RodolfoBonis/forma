/// Manifests tell the generator what it cannot infer from the token JSON:
/// the Dart class names, class modifiers, target file paths and (for brands)
/// the semantic modes.
library;

import 'package:forma_tokens/src/model.dart';
import 'package:path/path.dart' as p;

/// `$extensions` key marking a semantic slot as a two-colour mix
/// (`Color.lerp(a, b, t)`), used for derived interaction steps.
const mixExtensionKey = 'com.forma.mix';

/// `$extensions` key (on a mode document) holding the contrast waiver list.
const waiversExtensionKey = 'com.forma.contrast-waivers';

/// `$extensions` key (on a brand `fontFamily` token) opting the family into a
/// `wght` `FontVariation` alongside `fontWeight` in every style that uses it.
const weightAxisExtensionKey = 'com.forma.weightAxis';

/// `$extensions` key (on a brand `fontFamily` token) opting the family into
/// being emitted as `fontFamily: '<Family>', package: '<brand package>'`
/// instead of the fully-resolved `packages/<brand package>/<Family>` name, so a
/// family named later on top of a style resolves inside the brand package.
const packageScopedExtensionKey = 'com.forma.packageScoped';

/// `$extensions` key (on a `typography` token) carrying the authored px line
/// box height, kept next to the DTCG `lineHeight` multiple so the generated
/// `height` is bit-identical to a hand-written `lineHeightPx / fontSize`.
const lineHeightPxExtensionKey = 'com.forma.lineHeightPx';

/// A generated Dart token class: its source JSON, namespace root, class name,
/// modifier and output path.
class GeneratedClass {
  /// Creates a [GeneratedClass].
  const new({
    required this.source,
    required this.root,
    required this.className,
    required this.target,
    required this.classModifier,
  });

  /// Parses a `{source, root, class, target, classModifier?}` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final source = json['source'] as String?;
    final root = json['root'] as String?;
    final className = json['class'] as String?;
    final target = json['target'] as String?;
    if (source == null || root == null || className == null || target == null) {
      throw TokenError(
        'a generated class needs "source", "root", "class", "target"',
        file: file,
      );
    }
    return GeneratedClass(
      source: source,
      root: root,
      className: className,
      target: target,
      classModifier: json['classModifier'] as String? ?? 'abstract final class',
    );
  }

  /// JSON file (relative to the manifest dir) holding the tokens.
  final String source;

  /// The namespace root the tokens mount under (e.g. `plantao_facil`).
  final String root;

  /// The Dart class name (e.g. `PfColors`).
  final String className;

  /// Output path without extension, relative to the package dir
  /// (e.g. `lib/tokens/pf_colors`). The generator writes `<target>.g.dart` and
  /// a `<target>.dart` re-export.
  final String target;

  /// The class declaration modifier (e.g. `abstract class`).
  final String classModifier;
}

/// Core (foundation) manifest: the brand-agnostic scales.
class CoreManifest {
  /// Creates a [CoreManifest].
  const new({
    required this.packageDir,
    required this.packageName,
    required this.scales,
  });

  /// Parses `tokens/core/manifest.json`.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final packageDir = json['package'] as String?;
    final packageName = json['packageName'] as String?;
    final scalesRaw = json['scales'];
    if (packageDir == null || packageName == null || scalesRaw is! List) {
      throw TokenError(
        'core manifest needs "package", "packageName", "scales"',
        file: file,
      );
    }
    return CoreManifest(
      packageDir: packageDir,
      packageName: packageName,
      scales: <GeneratedClass>[
        for (final s in scalesRaw)
          GeneratedClass.fromJson(s! as Map<String, Object?>, file: file),
      ],
    );
  }

  /// Package directory relative to repo root.
  final String packageDir;

  /// Dart package name (for import URIs).
  final String packageName;

  /// The scale classes to generate.
  final List<GeneratedClass> scales;
}

/// One semantic mode (e.g. `light`) → its source file and Dart member name.
class SemanticMode {
  /// Creates a [SemanticMode].
  const new({required this.name, required this.member, required this.source});

  /// Parses a `{name, member?, source}` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final name = json['name'] as String?;
    final source = json['source'] as String?;
    if (name == null || source == null) {
      throw TokenError('a semantic mode needs "name" and "source"', file: file);
    }
    return SemanticMode(
      name: name,
      member: json['member'] as String? ?? name,
      source: source,
    );
  }

  /// Mode name (e.g. `light`, `dark`), used in diagnostics.
  final String name;

  /// Dart member name on the semantic holder class (e.g. `light`).
  final String member;

  /// JSON file (relative to manifest dir) with the slot → value mapping.
  final String source;
}

/// A generated holder class: its name, output path and class modifier.
class HolderSpec {
  /// Creates a [HolderSpec].
  const new({
    required this.className,
    required this.target,
    required this.classModifier,
  });

  /// Parses a `{class, target, classModifier?}` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final className = json['class'] as String?;
    final target = json['target'] as String?;
    if (className == null || target == null) {
      throw TokenError('a holder needs "class" and "target"', file: file);
    }
    return HolderSpec(
      className: className,
      target: target,
      classModifier: json['classModifier'] as String? ?? 'abstract final class',
    );
  }

  /// The Dart class name.
  final String className;

  /// Output path without extension, relative to the package dir.
  final String target;

  /// Class declaration modifier.
  final String classModifier;
}

/// The typography section of a brand manifest: the per-brand `FormaTypeScale`
/// holder (class name, output path, modifier) and the `typography.json` source.
class TypographySpec {
  /// Creates a [TypographySpec].
  const new({
    required this.className,
    required this.target,
    required this.source,
    required this.classModifier,
  });

  /// Parses the `typography` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    // Read each field as a string with a TokenError on the wrong type, so a
    // manifest typo like `"class": 5` fails with a located message instead of
    // an uncaught TypeError from a bare `as String?` cast.
    final className = _string(json, 'class', file: file);
    final target = _string(json, 'target', file: file);
    final source = _string(json, 'source', file: file);
    if (className == null || target == null || source == null) {
      throw TokenError(
        'brand "typography" needs "class", "target", "source"',
        file: file,
      );
    }
    return TypographySpec(
      className: className,
      target: target,
      source: source,
      classModifier:
          _string(json, 'classModifier', file: file) ?? 'abstract final class',
    );
  }

  /// Reads a string field, or `null` when absent. A present non-string value is
  /// a [TokenError] (not a raw `TypeError` from an `as String?` cast).
  static String? _string(
    Map<String, Object?> json,
    String key, {
    required String file,
  }) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) {
      throw TokenError(
        'brand "typography" "$key" must be a string',
        file: file,
      );
    }
    return value;
  }

  /// The holder class name (e.g. `PfTypeScale`).
  final String className;

  /// Output path without extension, relative to the package dir.
  final String target;

  /// The `typography.json` file (relative to the brand token dir).
  final String source;

  /// Class declaration modifier.
  final String classModifier;
}

/// The shape section of a brand manifest: the per-brand `FormaShape`/
/// `FormaDensity` holder (class name, output path, modifier) and the
/// `shape.json` source.
class ShapeSpec {
  /// Creates a [ShapeSpec].
  const new({
    required this.className,
    required this.target,
    required this.source,
    required this.classModifier,
  });

  /// Parses the `shape` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    // Read each field as a string with a TokenError on the wrong type, so a
    // manifest typo like `"class": 5` fails with a located message instead of
    // an uncaught TypeError from a bare `as String?` cast.
    final className = _string(json, 'class', file: file);
    final target = _string(json, 'target', file: file);
    final source = _string(json, 'source', file: file);
    if (className == null || target == null || source == null) {
      throw TokenError(
        'brand "shape" needs "class", "target", "source"',
        file: file,
      );
    }
    return ShapeSpec(
      className: className,
      target: target,
      source: source,
      classModifier:
          _string(json, 'classModifier', file: file) ?? 'abstract final class',
    );
  }

  /// Reads a string field, or `null` when absent. A present non-string value is
  /// a [TokenError] (not a raw `TypeError` from an `as String?` cast).
  static String? _string(
    Map<String, Object?> json,
    String key, {
    required String file,
  }) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) {
      throw TokenError('brand "shape" "$key" must be a string', file: file);
    }
    return value;
  }

  /// The holder class name (e.g. `PfShape`).
  final String className;

  /// Output path without extension, relative to the package dir.
  final String target;

  /// The `shape.json` file (relative to the brand token dir).
  final String source;

  /// Class declaration modifier.
  final String classModifier;
}

/// The components section of a brand manifest: the per-brand
/// `<Prefix>Components` holder (class name, output path, modifier) and the
/// optional `components.json` source. A brand with no [source] inherits the
/// shared core defaults for every slot; a brand with one may author or
/// override any slot.
class ComponentsSpec {
  /// Creates a [ComponentsSpec].
  const new({
    required this.className,
    required this.target,
    required this.classModifier,
    this.source,
  });

  /// Parses the `components` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final className = _string(json, 'class', file: file);
    final target = _string(json, 'target', file: file);
    if (className == null || target == null) {
      throw TokenError(
        'brand "components" needs "class" and "target"',
        file: file,
      );
    }
    return ComponentsSpec(
      className: className,
      target: target,
      source: _string(json, 'source', file: file),
      classModifier:
          _string(json, 'classModifier', file: file) ?? 'abstract final class',
    );
  }

  /// Reads a string field, or `null` when absent. A present non-string value is
  /// a [TokenError] (not a raw `TypeError` from an `as String?` cast).
  static String? _string(
    Map<String, Object?> json,
    String key, {
    required String file,
  }) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) {
      throw TokenError(
        'brand "components" "$key" must be a string',
        file: file,
      );
    }
    return value;
  }

  /// The holder class name (e.g. `PfComponents`).
  final String className;

  /// Output path without extension, relative to the package dir.
  final String target;

  /// The optional `components.json` file (relative to the brand token dir);
  /// when absent the brand inherits the shared core defaults for every slot.
  final String? source;

  /// Class declaration modifier.
  final String classModifier;
}

/// The effects section of a brand manifest: the per-brand `FormaElevation`/
/// `FormaMotion` holder (class name, output path, modifier) and the optional
/// `effects.json` source. A brand with no [source] inherits the shared core
/// defaults for every slot; a brand with one may author or override any slot.
class EffectsSpec {
  /// Creates an [EffectsSpec].
  const new({
    required this.className,
    required this.target,
    required this.classModifier,
    this.source,
  });

  /// Parses the `effects` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final className = _string(json, 'class', file: file);
    final target = _string(json, 'target', file: file);
    if (className == null || target == null) {
      throw TokenError(
        'brand "effects" needs "class" and "target"',
        file: file,
      );
    }
    return EffectsSpec(
      className: className,
      target: target,
      source: _string(json, 'source', file: file),
      classModifier:
          _string(json, 'classModifier', file: file) ?? 'abstract final class',
    );
  }

  /// Reads a string field, or `null` when absent. A present non-string value is
  /// a [TokenError] (not a raw `TypeError` from an `as String?` cast).
  static String? _string(
    Map<String, Object?> json,
    String key, {
    required String file,
  }) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) {
      throw TokenError('brand "effects" "$key" must be a string', file: file);
    }
    return value;
  }

  /// The holder class name (e.g. `PfEffects`).
  final String className;

  /// Output path without extension, relative to the package dir.
  final String target;

  /// The optional `effects.json` file (relative to the brand token dir); when
  /// absent the brand inherits the shared core defaults for every slot.
  final String? source;

  /// Class declaration modifier.
  final String classModifier;
}

/// The semantic section of a brand manifest.
///
/// Describes the v4 `FormaColors` holder (this class's own fields) and — via
/// [legacy] — the legacy `FormaThemeExtension` holder generated through the
/// contract's legacy mapping, plus the modes both holders carry.
class SemanticSpec {
  /// Creates a [SemanticSpec].
  const new({
    required this.className,
    required this.target,
    required this.classModifier,
    required this.modes,
    this.legacy,
  });

  /// Parses the `semantics` object.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    for (final key in json.keys) {
      if (!_allowedKeys.contains(key)) {
        throw TokenError(
          'brand "semantics" has unknown key "$key" (allowed: '
          '${_allowedKeys.join(', ')}); a misspelt key would be silently '
          'ignored',
          file: file,
        );
      }
    }
    final className = json['class'] as String?;
    final target = json['target'] as String?;
    final modesRaw = json['modes'];
    if (className == null || target == null || modesRaw is! List) {
      throw TokenError(
        'brand "semantics" needs "class", "target", "modes"',
        file: file,
      );
    }
    final legacyRaw = json['legacy'];
    final HolderSpec? legacy;
    if (legacyRaw == null) {
      legacy = null;
    } else if (legacyRaw is Map<String, Object?>) {
      legacy = HolderSpec.fromJson(legacyRaw, file: file);
    } else {
      throw TokenError(
        'brand "semantics" "legacy" must be an object (the legacy holder '
        'spec), not a ${legacyRaw.runtimeType}',
        file: file,
      );
    }
    return SemanticSpec(
      className: className,
      target: target,
      classModifier: json['classModifier'] as String? ?? 'abstract final class',
      legacy: legacy,
      modes: <SemanticMode>[
        for (final m in modesRaw)
          SemanticMode.fromJson(m! as Map<String, Object?>, file: file),
      ],
    );
  }

  /// Keys the `semantics` object may carry; anything else is a typo and
  /// rejected, so a misspelt `legacy` cannot silently drop the legacy holder.
  static const _allowedKeys = <String>{
    'class',
    'target',
    'classModifier',
    'legacy',
    'modes',
  };

  /// The v4 holder class name (e.g. `PfSemanticColors`).
  final String className;

  /// Output path without extension, relative to the package dir.
  final String target;

  /// Class declaration modifier.
  final String classModifier;

  /// The legacy `FormaThemeExtension` holder, generated via the legacy mapping.
  final HolderSpec? legacy;

  /// The modes this brand ships.
  final List<SemanticMode> modes;
}

/// A brand manifest: primitives + semantics for one brand package.
class BrandManifest {
  /// Creates a [BrandManifest].

  const new({
    required this.brand,
    required this.packageDir,
    required this.packageName,
    required this.primitives,
    required this.semantics,
    required this.typography,
    required this.shape,
    required this.effects,
    required this.components,
  });

  /// Parses `tokens/brands/<brand>/manifest.json`.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final brand = json['brand'] as String?;
    final packageDir = json['package'] as String?;
    final packageName = json['packageName'] as String?;
    final primitivesRaw = json['primitives'];
    final semanticsRaw = json['semantics'];
    final typographyRaw = json['typography'];
    final shapeRaw = json['shape'];
    final effectsRaw = json['effects'];
    final componentsRaw = json['components'];
    if (brand == null ||
        packageDir == null ||
        packageName == null ||
        primitivesRaw is! Map<String, Object?> ||
        semanticsRaw is! Map<String, Object?> ||
        typographyRaw is! Map<String, Object?> ||
        shapeRaw is! Map<String, Object?> ||
        effectsRaw is! Map<String, Object?> ||
        componentsRaw is! Map<String, Object?>) {
      throw TokenError(
        'brand manifest needs "brand", "package", "packageName", '
        '"primitives", "semantics", "typography", "shape", "effects", '
        '"components"',
        file: file,
      );
    }
    return BrandManifest(
      brand: brand,
      packageDir: packageDir,
      packageName: packageName,
      primitives: GeneratedClass.fromJson(primitivesRaw, file: file),
      semantics: SemanticSpec.fromJson(semanticsRaw, file: file),
      typography: TypographySpec.fromJson(typographyRaw, file: file),
      shape: ShapeSpec.fromJson(shapeRaw, file: file),
      effects: EffectsSpec.fromJson(effectsRaw, file: file),
      components: ComponentsSpec.fromJson(componentsRaw, file: file),
    );
  }

  /// Brand id (e.g. `plantao_facil`).
  final String brand;

  /// Package directory relative to repo root.
  final String packageDir;

  /// Dart package name (for import URIs).
  final String packageName;

  /// The colour-primitive class.
  final GeneratedClass primitives;

  /// The semantic-colour holder.
  final SemanticSpec semantics;

  /// The per-brand typography holder.
  final TypographySpec typography;

  /// The per-brand shape/density holder.
  final ShapeSpec shape;

  /// The per-brand elevation/motion holder.
  final EffectsSpec effects;

  /// The per-brand component-token holder.
  final ComponentsSpec components;

  /// The `package:` import URI for the brand's primitives re-export file.
  String get primitivesImport {
    final libRelative = p.relative(primitives.target, from: 'lib');
    return 'package:$packageName/$libRelative.dart';
  }
}
