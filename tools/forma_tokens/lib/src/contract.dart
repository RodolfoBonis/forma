/// The semantic-slot contract: which slots exist, which are required, the
/// optional-slot fallbacks, and the foreground/background contrast pairs every
/// brand × mode must satisfy (or waive).
library;

import 'package:forma_tokens/src/contrast.dart';
import 'package:forma_tokens/src/model.dart';

/// One semantic slot of the `FormaThemeExtension` contract.
class SlotSpec {
  /// Creates a [SlotSpec].
  const new({
    required this.name,
    required this.required,
    this.description,
    this.fallbackSlot,
    this.fallbackHex,
  });

  /// The slot name (equals the `FormaThemeExtension` field).
  final String name;

  /// Whether a brand × mode must fill this slot.
  final bool required;

  /// Dartdoc-worthy description (unused for generation in this phase).
  final String? description;

  /// For an optional slot: the slot its value falls back to when unset.
  final String? fallbackSlot;

  /// For an optional slot: a literal fallback hex when unset (e.g. onPrimary).
  final String? fallbackHex;
}

/// A foreground-on-background pair that must meet [minRatio].
class ContrastPair {
  /// Creates a [ContrastPair].
  const new({
    required this.id,
    required this.foreground,
    required this.background,
    required this.minRatio,
  });

  /// Stable id, used to match a waiver.
  final String id;

  /// Foreground slot name.
  final String foreground;

  /// Background slot name.
  final String background;

  /// Minimum acceptable WCAG ratio.
  final double minRatio;
}

/// A declared exception to a contrast pair, with a written reason.
class ContrastWaiver {
  /// Creates a [ContrastWaiver].
  const new({required this.pair, required this.reason, this.ratio});

  /// The [ContrastPair.id] this waiver covers.
  final String pair;

  /// The written justification (should state the measured ratio).
  final String reason;

  /// The measured ratio the author recorded, if any.
  final double? ratio;
}

/// The parsed slot contract.
class Contract {
  /// Creates a [Contract].
  const new({required this.slots, required this.contrast});

  /// Parses the contract JSON document.
  factory fromJson(Map<String, Object?> json, {required String file}) {
    final slotsRaw = json['slots'];
    if (slotsRaw is! Map<String, Object?>) {
      throw TokenError('contract "slots" must be an object', file: file);
    }
    final slots = <String, SlotSpec>{};
    for (final entry in slotsRaw.entries) {
      final spec = entry.value;
      if (spec is! Map<String, Object?>) {
        throw TokenError(
          'contract slot "${entry.key}" must be an object',
          file: file,
        );
      }
      slots[entry.key] = SlotSpec(
        name: entry.key,
        required: spec['required'] as bool? ?? false,
        description: spec['description'] as String?,
        fallbackSlot: spec['fallbackSlot'] as String?,
        fallbackHex: spec['fallbackHex'] as String?,
      );
    }

    final contrastRaw = json['contrast'];
    if (contrastRaw is! List) {
      throw TokenError('contract "contrast" must be an array', file: file);
    }
    final pairs = <ContrastPair>[];
    for (final raw in contrastRaw) {
      if (raw is! Map<String, Object?>) {
        throw TokenError(
          'contract contrast entry must be an object',
          file: file,
        );
      }
      final fg = raw['foreground'] as String?;
      final bg = raw['background'] as String?;
      final min = raw['minRatio'];
      if (fg == null || bg == null || min is! num) {
        throw TokenError(
          'contrast entry needs "foreground", "background", "minRatio"',
          file: file,
        );
      }
      if (!slots.containsKey(fg) || !slots.containsKey(bg)) {
        throw TokenError(
          'contrast entry references unknown slot(s): $fg / $bg',
          file: file,
        );
      }
      pairs.add(
        ContrastPair(
          id: raw['id'] as String? ?? '$fg-on-$bg',
          foreground: fg,
          background: bg,
          minRatio: min.toDouble(),
        ),
      );
    }

    return Contract(slots: slots, contrast: pairs);
  }

  /// All slots keyed by name.
  final Map<String, SlotSpec> slots;

  /// The contrast pairs to check.
  final List<ContrastPair> contrast;

  /// Required slot names.
  Iterable<String> get requiredSlots =>
      slots.values.where((s) => s.required).map((s) => s.name);

  /// Validates that [provided] fills every required slot and no unknown slot,
  /// throwing a [TokenError] naming [brand]/[mode] on the first problem.
  void validateSlots(
    Set<String> provided, {
    required String brand,
    required String mode,
    required String file,
  }) {
    for (final name in requiredSlots) {
      if (!provided.contains(name)) {
        throw TokenError(
          'brand "$brand" mode "$mode" leaves required slot "$name" empty',
          file: file,
        );
      }
    }
    for (final name in provided) {
      if (!slots.containsKey(name)) {
        throw TokenError(
          'brand "$brand" mode "$mode" fills unknown slot "$name"',
          file: file,
        );
      }
    }
  }

  /// Checks every contrast pair for a brand × mode.
  ///
  /// [resolved] maps slot name → its resolved colour. [waivers] are the
  /// author-declared exceptions. Returns the per-pair results; throws a
  /// [TokenError] on the first unwaived failure.
  List<ContrastResult> checkContrast(
    Map<String, ColorValue> resolved, {
    required List<ContrastWaiver> waivers,
    required String brand,
    required String mode,
    required String file,
  }) {
    final waiverById = <String, ContrastWaiver>{
      for (final w in waivers) w.pair: w,
    };
    for (final w in waivers) {
      if (!contrast.any((p) => p.id == w.pair)) {
        throw TokenError(
          'contrast waiver for unknown pair "${w.pair}"',
          file: file,
        );
      }
      if (w.reason.trim().isEmpty) {
        throw TokenError(
          'contrast waiver for "${w.pair}" has an empty reason',
          file: file,
        );
      }
    }

    final results = <ContrastResult>[];
    for (final pair in contrast) {
      final fg = _effective(pair.foreground, resolved);
      final bg = _effective(pair.background, resolved);
      if (fg == null || bg == null) {
        // One side is an optional slot with no value and no fallback: the pair
        // does not apply to this mode.
        continue;
      }
      final ratio = contrastRatio(fg, bg);
      final waiver = waiverById[pair.id];
      final passes = ratio >= pair.minRatio - 1e-9;
      if (!passes && waiver == null) {
        throw TokenError(
          'contrast ${roundRatio(ratio)}:1 is below the required '
          '${pair.minRatio}:1 for "${pair.id}" (${pair.foreground} on '
          '${pair.background}) in brand "$brand" mode "$mode". Fix the colours '
          'or declare a waiver with a reason.',
          file: file,
        );
      }
      results.add(
        ContrastResult(
          pair: pair,
          ratio: ratio,
          passes: passes,
          waiver: waiver,
          brand: brand,
          mode: mode,
        ),
      );
    }
    return results;
  }

  ColorValue? _effective(String slot, Map<String, ColorValue> resolved) {
    final direct = resolved[slot];
    if (direct != null) return direct;
    final spec = slots[slot];
    if (spec == null) return null;
    if (spec.fallbackHex != null) {
      return _fromHex(spec.fallbackHex!);
    }
    if (spec.fallbackSlot != null) {
      return _effective(spec.fallbackSlot!, resolved);
    }
    return null;
  }
}

/// The outcome of checking one contrast pair.
class ContrastResult {
  /// Creates a [ContrastResult].
  const new({
    required this.pair,
    required this.ratio,
    required this.passes,
    required this.brand,
    required this.mode,
    this.waiver,
  });

  /// The pair that was checked.
  final ContrastPair pair;

  /// The measured ratio.
  final double ratio;

  /// Whether the ratio met the threshold.
  final bool passes;

  /// The waiver covering this pair, if any.
  final ContrastWaiver? waiver;

  /// The brand checked.
  final String brand;

  /// The mode checked.
  final String mode;

  /// Whether this result relied on a waiver (failed but waived).
  bool get waived => !passes && waiver != null;
}

ColorValue _fromHex(String hex) {
  var h = hex.trim();
  if (h.startsWith('#')) h = h.substring(1);
  final r = int.parse(h.substring(0, 2), radix: 16);
  final g = int.parse(h.substring(2, 4), radix: 16);
  final b = int.parse(h.substring(4, 6), radix: 16);
  final a = h.length == 8 ? int.parse(h.substring(6, 8), radix: 16) : 0xFF;
  return ColorValue(
    red: r,
    green: g,
    blue: b,
    alpha: a,
    components: <double>[r / 255, g / 255, b / 255],
    alphaComponent: a / 255,
  );
}
