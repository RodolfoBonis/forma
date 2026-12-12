/// The semantic-slot contract: which slots exist, which are required, the
/// optional-slot fallbacks, and the foreground/background contrast pairs every
/// brand × mode must satisfy (or waive).
library;

import 'package:forma_tokens/src/contrast.dart';
import 'package:forma_tokens/src/model.dart';

/// Keys a slot definition may carry; anything else is a typo and rejected so a
/// misspelt `required` cannot silently make a slot optional.
const _allowedSlotKeys = <String>{
  'required',
  'description',
  'fallbackSlot',
  'fallbackHex',
};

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

/// A declared exception to a contrast pair, with a written reason and the
/// measured ratio it was recorded against.
class ContrastWaiver {
  /// Creates a [ContrastWaiver].
  const new({required this.pair, required this.reason, required this.ratio});

  /// The [ContrastPair.id] this waiver covers.
  final String pair;

  /// The written justification.
  final String reason;

  /// The measured ratio the author recorded when granting the waiver.
  final double ratio;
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
      for (final key in spec.keys) {
        if (!_allowedSlotKeys.contains(key)) {
          throw TokenError(
            'contract slot "${entry.key}" has unknown key "$key" (allowed: '
            '${_allowedSlotKeys.join(', ')}). A misspelt "required" would '
            'silently make the slot optional.',
            file: file,
          );
        }
      }
      final required = spec['required'];
      if (required != null && required is! bool) {
        throw TokenError(
          'contract slot "${entry.key}" "required" must be a boolean',
          file: file,
        );
      }
      final description = spec['description'];
      if (description != null && description is! String) {
        throw TokenError(
          'contract slot "${entry.key}" "description" must be a string',
          file: file,
        );
      }
      final fallbackHex = spec['fallbackHex'];
      if (fallbackHex != null) {
        if (fallbackHex is! String) {
          throw TokenError(
            'contract slot "${entry.key}" "fallbackHex" must be a string',
            file: file,
          );
        }
        _validateHex(fallbackHex, slot: entry.key, file: file);
      }
      final fallbackSlot = spec['fallbackSlot'];
      if (fallbackSlot != null && fallbackSlot is! String) {
        throw TokenError(
          'contract slot "${entry.key}" "fallbackSlot" must be a string',
          file: file,
        );
      }
      slots[entry.key] = SlotSpec(
        name: entry.key,
        required: required as bool? ?? false,
        description: description as String?,
        fallbackSlot: fallbackSlot as String?,
        fallbackHex: fallbackHex as String?,
      );
    }

    _validateFallbacks(slots, file: file);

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
  /// [TokenError] on the first unwaived failure, on a stale waiver (one whose
  /// pair now passes or no longer applies to this mode), on a waiver whose
  /// recorded ratio no longer matches the measured one, or on two waivers for
  /// the same pair.
  List<ContrastResult> checkContrast(
    Map<String, ColorValue> resolved, {
    required List<ContrastWaiver> waivers,
    required String brand,
    required String mode,
    required String file,
  }) {
    final waiverById = <String, ContrastWaiver>{};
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
      if (waiverById.containsKey(w.pair)) {
        throw TokenError(
          'duplicate contrast waiver for pair "${w.pair}" in brand "$brand" '
          'mode "$mode"; declare it once',
          file: file,
        );
      }
      waiverById[w.pair] = w;
    }

    final results = <ContrastResult>[];
    // Pairs that actually applied to this mode (both sides had a colour), so a
    // waiver left over for a pair that did not apply can be flagged.
    final applied = <String>{};
    for (final pair in contrast) {
      final fgRaw = _effective(pair.foreground, resolved);
      final bgRaw = _effective(pair.background, resolved);
      if (fgRaw == null || bgRaw == null) {
        // One side is an optional slot with no value and no fallback: the pair
        // does not apply to this mode.
        continue;
      }
      applied.add(pair.id);
      if (bgRaw.alphaComponent < 1) {
        throw TokenError(
          'contrast background "${pair.background}" in brand "$brand" mode '
          '"$mode" is translucent (${bgRaw.hex}); a background must be opaque '
          'for its contrast to be defined.',
          file: file,
        );
      }
      // A translucent foreground is composited over its background, so the
      // measured ratio is the one a viewer actually sees.
      final fg = compositeOver(fgRaw, bgRaw);
      final ratio = contrastRatio(fg, bgRaw);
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
      if (waiver != null) {
        if (passes) {
          throw TokenError(
            'stale contrast waiver for "${pair.id}" in brand "$brand" mode '
            '"$mode": the pair now passes at ${roundRatio(ratio)}:1 '
            '(≥ ${pair.minRatio}:1). Remove the waiver.',
            file: file,
          );
        }
        if ((ratio - waiver.ratio).abs() > 0.01) {
          throw TokenError(
            'contrast waiver for "${pair.id}" in brand "$brand" mode "$mode" '
            'records ${waiver.ratio}:1 but the measured ratio is now '
            '${roundRatio(ratio)}:1. Update the waiver to the measured ratio '
            '(and re-check the reason).',
            file: file,
          );
        }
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

    // A waiver left for a pair that did not apply to this mode (an optional
    // slot with no value) is dead weight that would mask a later regression.
    for (final w in waivers) {
      if (!applied.contains(w.pair)) {
        throw TokenError(
          'contrast waiver for "${w.pair}" in brand "$brand" mode "$mode" '
          'does not apply: the pair is skipped here (an optional slot has no '
          'value). Remove the waiver.',
          file: file,
        );
      }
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

/// Validates every slot's `fallbackSlot` target exists and that the fallback
/// chains terminate (no cycle), throwing a [TokenError] on the first problem.
void _validateFallbacks(Map<String, SlotSpec> slots, {required String file}) {
  for (final spec in slots.values) {
    final fallback = spec.fallbackSlot;
    if (fallback == null) continue;
    final seen = <String>{spec.name};
    var current = fallback;
    while (true) {
      if (!slots.containsKey(current)) {
        throw TokenError(
          'contract slot "${spec.name}" has fallbackSlot "$current", which is '
          'not a declared slot',
          file: file,
        );
      }
      if (!seen.add(current)) {
        final chain = <String>[...seen, current].join(' → ');
        throw TokenError('contract slot fallback cycle: $chain', file: file);
      }
      final next = slots[current]!.fallbackSlot;
      if (next == null) break;
      current = next;
    }
  }
}

void _validateHex(String hex, {required String slot, required String file}) {
  var h = hex.trim();
  if (h.startsWith('#')) h = h.substring(1);
  if ((h.length != 6 && h.length != 8) ||
      !RegExp(r'^[0-9a-fA-F]+$').hasMatch(h)) {
    throw TokenError(
      'contract slot "$slot" fallbackHex "$hex" is not a 6- or 8-digit hex '
      'colour',
      file: file,
    );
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
