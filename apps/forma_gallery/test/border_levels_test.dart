// v4 phase 3d: the border contract is named by meaning (subtle / base / strong)
// to match the design, instead of the 3.x off-by-one where `subtle == base`
// (the light hairline) and the default border lived in `strong`.
//
// This pins the three border levels for every brand x mode so the meaning
// cannot silently drift back:
//   * `subtle` — the light hairline (what 3.x put in both `subtle` and `base`);
//   * `base`   — the default border (what 3.x put in `strong`);
//   * `strong` — the brand's real strong border. Only Gestalar designs one
//                (ink.400 in both modes); the others alias their own `base`.
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_core/forma_core.dart';
import 'package:forma_theme_dominus/forma_theme_dominus.dart';
import 'package:forma_theme_gestalar/forma_theme_gestalar.dart';
import 'package:forma_theme_plantao_facil/forma_theme_plantao_facil.dart';
import 'package:forma_theme_spooliq/forma_theme_spooliq.dart';
import 'package:material_ui/material_ui.dart';

/// The three border levels a brand mode resolves to.
typedef _Levels = ({Color subtle, Color base, Color strong});

_Levels _levels(ThemeData theme) {
  final b = theme.extension<FormaThemeData>()!.colors.border;
  return (subtle: b.subtle, base: b.base, strong: b.strong);
}

void main() {
  group('border levels per brand x mode', () {
    const expected = <String, _Levels>{
      // Dominus has no designed strong border; strong aliases base.
      'Dominus Dark': (
        subtle: Color(0xFF2A2430),
        base: Color(0xFF3A3340),
        strong: Color(0xFF3A3340),
      ),
      // Plantão Fácil has no designed strong border; strong aliases base.
      'Plantão Fácil Light': (
        subtle: Color(0xFFE8E4DC),
        base: Color(0xFF9B9693),
        strong: Color(0xFF9B9693),
      ),
      // SpoolIQ has no designed strong border; strong aliases base.
      'SpoolIQ Light': (
        subtle: Color(0xFFE8E8E8),
        base: Color(0xFFD9D9D9),
        strong: Color(0xFFD9D9D9),
      ),
      'SpoolIQ Dark': (
        subtle: Color(0xFF2E2E2E),
        base: Color(0xFF3A3A3A),
        strong: Color(0xFF3A3A3A),
      ),
      // Gestalar is the only brand with a real strong border (ink.400).
      'Gestalar Light': (
        subtle: Color(0xFFEADFCE),
        base: Color(0xFFD9CAB4),
        strong: Color(0xFF93857C),
      ),
      'Gestalar Dark': (
        subtle: Color(0xFF362D29),
        base: Color(0xFF473D38),
        strong: Color(0xFF93857C),
      ),
    };

    final themes = <String, ThemeData>{
      'Plantão Fácil Light': PlantaoFacilTheme.light,
      'Dominus Dark': DominusTheme.dark,
      'SpoolIQ Light': SpooliqTheme.light,
      'SpoolIQ Dark': SpooliqTheme.dark,
      'Gestalar Light': GestalarTheme.light,
      'Gestalar Dark': GestalarTheme.dark,
    };

    for (final entry in expected.entries) {
      test('${entry.key} resolves subtle / base / strong', () {
        final actual = _levels(themes[entry.key]!);
        expect(actual.subtle, entry.value.subtle, reason: 'subtle');
        expect(actual.base, entry.value.base, reason: 'base');
        expect(actual.strong, entry.value.strong, reason: 'strong');
      });
    }
  });

  group('Gestalar border.strong is the real ink.400 strong border', () {
    test('light and dark both resolve border.strong to ink.400', () {
      final light = GestalarTheme.light
          .extension<FormaThemeData>()!
          .colors
          .border
          .strong;
      final dark = GestalarTheme.dark
          .extension<FormaThemeData>()!
          .colors
          .border
          .strong;
      expect(light, GestalarColors.ink400);
      expect(dark, GestalarColors.ink400);
      expect(light, const Color(0xFF93857C));
      expect(dark, const Color(0xFF93857C));
    });
  });
}
