// Guard: the placeholder _template brand must satisfy EVERY contrast pair the
// v4 contract declares, so a new brand scaffolded from it starts fully AA and
// the template cannot silently drift below 4.5:1. Reads the real contract and
// checks each declared pair against the template's resolved FormaColors.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_foundation/forma_foundation.dart';
import 'package:forma_theme_template/forma_theme_template.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.1 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Resolves a v4 contract token path (e.g. `text.brand`,
/// `feedback.danger.soft`) to the template's colour.
Color _resolve(FormaColors c, String path) {
  final p = path.split('.');
  switch (p[0]) {
    case 'bg':
      return <String, Color>{
        'canvas': c.bg.canvas,
        'subtle': c.bg.subtle,
      }[p[1]]!;
    case 'surface':
      return <String, Color>{
        'base': c.surface.base,
        'raised': c.surface.raised,
        'sunken': c.surface.sunken,
      }[p[1]]!;
    case 'text':
      return <String, Color>{
        'primary': c.text.primary,
        'secondary': c.text.secondary,
        'tertiary': c.text.tertiary,
        'disabled': c.text.disabled,
        'brand': c.text.brand,
        'onBrand': c.text.onBrand,
        'onSecondary': c.text.onSecondary,
        'onAccent': c.text.onAccent,
        'onDanger': c.text.onDanger,
        'interactive': c.text.interactive,
      }[p[1]]!;
    case 'border':
      return <String, Color>{
        'subtle': c.border.subtle,
        'base': c.border.base,
        'strong': c.border.strong,
        'focus': c.border.focus,
      }[p[1]]!;
    case 'icon':
      return <String, Color>{
        'base': c.icon.base,
        'muted': c.icon.muted,
        'onBrand': c.icon.onBrand,
      }[p[1]]!;
    case 'brand':
      return <String, Color>{
        'base': c.brand.base,
        'hover': c.brand.hover,
        'pressed': c.brand.pressed,
        'soft': c.brand.soft,
        'softBorder': c.brand.softBorder,
        'subtle': c.brand.subtle,
      }[p[1]]!;
    case 'secondary':
      return <String, Color>{
        'base': c.secondary.base,
        'soft': c.secondary.soft,
      }[p[1]]!;
    case 'accent':
      return <String, Color>{
        'base': c.accent.base,
        'soft': c.accent.soft,
      }[p[1]]!;
    case 'feedback':
      final tone = <String, FormaFeedbackTone>{
        'success': c.feedback.success,
        'warning': c.feedback.warning,
        'danger': c.feedback.danger,
        'info': c.feedback.info,
      }[p[1]]!;
      return <String, Color>{
        'solid': tone.solid,
        'soft': tone.soft,
        'onSoft': tone.onSoft,
      }[p[2]]!;
    default:
      throw ArgumentError('unknown contract path "$path"');
  }
}

void main() {
  final colors = TemplateTheme.light.extension<FormaThemeData>()!.colors;
  // The repo's real contract: _template is at packages/brands/_template.
  final contractFile = File(
    '${Directory.current.path}/../../../tokens/contract/forma_contract.json',
  );
  final contract =
      jsonDecode(contractFile.readAsStringSync()) as Map<String, Object?>;
  final pairs = contract['contrast']! as List<Object?>;

  group('the _template brand satisfies every contract contrast pair', () {
    for (final raw in pairs) {
      final m = raw! as Map<String, Object?>;
      final id = m['id']! as String;
      final fg = _resolve(colors, m['foreground']! as String);
      final bg = _resolve(colors, m['background']! as String);
      final min = (m['minRatio']! as num).toDouble();
      test(id, () {
        final ratio = _contrast(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(min),
          reason: '$id measured ${ratio.toStringAsFixed(2)}:1 (< $min)',
        );
      });
    }
  });
}
