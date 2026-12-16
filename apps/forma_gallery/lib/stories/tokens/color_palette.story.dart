import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/forma_gallery.dart';
import 'package:material_ui/material_ui.dart';

/// Color palette token — the active theme's semantic palette, read live from
/// `context.forma.colors` so it reflects the selected theme (Plantão Fácil or
/// Dominus), not hard-coded brand constants.
GalleryComponent colorPaletteComponent() {
  return GalleryComponent(
    'Color Palette',
    docs: const ComponentDocs(
      description:
          'The semantic color palette of the currently selected theme, read '
          'from `context.forma.colors`. Switch themes in the toolbar to '
          'compare. In app code, always read colors from the theme rather than '
          'from raw brand constants so your UI adapts across themes.',
      codeSnippet: '''
final colors = context.forma.colors;
final primary = colors.brand.base;
final surface = colors.surface.base;''',
    ),
    useCases: [UseCase('Semantic', (context, k) => const _SemanticPalette())],
  );
}

class _SemanticPalette extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final forma = context.forma;
    final colors = forma.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section('Backgrounds', [
            _Swatch('bg.canvas', colors.bg.canvas),
            _Swatch('bg.subtle', colors.bg.subtle),
            _Swatch('surface.base', colors.surface.base),
            _Swatch('surface.raised', colors.surface.raised),
            _Swatch('surface.sunken', colors.surface.sunken),
          ]),
          _section('Brand', [
            _Swatch('brand.base', colors.brand.base),
            _Swatch('brand.hover', colors.brand.hover),
            _Swatch('brand.pressed', colors.brand.pressed),
            _Swatch('brand.soft', colors.brand.soft),
            _Swatch('brand.softBorder', colors.brand.softBorder),
            _Swatch('brand.subtle', colors.brand.subtle),
            _Swatch('text.onBrand', colors.text.onBrand),
          ]),
          _section('Secondary', [
            _Swatch('secondary.base', colors.secondary.base),
            _Swatch('secondary.soft', colors.secondary.soft),
            _Swatch('text.onSecondary', colors.text.onSecondary),
          ]),
          _section('Accent', [
            _Swatch('accent.base', colors.accent.base),
            _Swatch('accent.soft', colors.accent.soft),
            _Swatch('text.onAccent', colors.text.onAccent),
          ]),
          _section('Text', [
            _Swatch('text.primary', colors.text.primary),
            _Swatch('text.secondary', colors.text.secondary),
            _Swatch('text.tertiary', colors.text.tertiary),
            _Swatch('text.disabled', colors.text.disabled),
            _Swatch('text.brand', colors.text.brand),
            _Swatch('text.interactive', colors.text.interactive),
            _Swatch('text.onDanger', colors.text.onDanger),
          ]),
          _section('Borders', [
            _Swatch('border.subtle', colors.border.subtle),
            _Swatch('border.base', colors.border.base),
            _Swatch('border.strong', colors.border.strong),
            _Swatch('border.focus', colors.border.focus),
          ]),
          _section('Icon', [
            _Swatch('icon.base', colors.icon.base),
            _Swatch('icon.muted', colors.icon.muted),
            _Swatch('icon.onBrand', colors.icon.onBrand),
          ]),
          _section('Feedback', [
            _Swatch('success.solid', colors.feedback.success.solid),
            _Swatch('success.soft', colors.feedback.success.soft),
            _Swatch('success.onSoft', colors.feedback.success.onSoft),
            _Swatch('warning.solid', colors.feedback.warning.solid),
            _Swatch('warning.soft', colors.feedback.warning.soft),
            _Swatch('warning.onSoft', colors.feedback.warning.onSoft),
            _Swatch('danger.solid', colors.feedback.danger.solid),
            _Swatch('danger.soft', colors.feedback.danger.soft),
            _Swatch('danger.onSoft', colors.feedback.danger.onSoft),
            _Swatch('info.solid', colors.feedback.info.solid),
            _Swatch('info.soft', colors.feedback.info.soft),
            _Swatch('info.onSoft', colors.feedback.info.onSoft),
            _Swatch(
              'alertBanner.urgencySurface',
              forma.components.alertBanner.urgencySurface,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> swatches) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: swatches),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const new(this.name, this.color);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textColor = color.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 80,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black12),
          ),
          alignment: Alignment.center,
          child: Text(
            '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
            style: TextStyle(color: textColor, fontSize: 10),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 88,
          child: Text(
            name,
            style: const TextStyle(fontSize: 10),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
