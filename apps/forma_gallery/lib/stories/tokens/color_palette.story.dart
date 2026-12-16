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
            _Swatch('appBackground', colors.bg.canvas),
            _Swatch('cardBackground', colors.surface.base),
            _Swatch('surfaceElevated', colors.surface.raised),
          ]),
          _section('Primary', [
            _Swatch('primaryColor', colors.brand.base),
            _Swatch('primarySurface', colors.brand.soft),
            _Swatch('primaryBorder', colors.brand.softBorder),
            _Swatch('primaryHover', colors.brand.hover),
            _Swatch('primaryPress', colors.brand.pressed),
            _Swatch('primarySubtle', colors.brand.subtle),
            _Swatch('onPrimary', colors.text.onBrand),
          ]),
          _section('Secondary', [
            _Swatch('secondaryColor', colors.secondary.base),
            _Swatch('secondarySurface', colors.secondary.soft),
          ]),
          _section('Accent', [
            _Swatch('accentColor', colors.accent.base),
            _Swatch('accentSurface', colors.accent.soft),
          ]),
          _section('Text', [
            _Swatch('textPrimary', colors.text.primary),
            _Swatch('textMuted', colors.text.secondary),
            _Swatch('textHint', colors.text.tertiary),
          ]),
          _section('Borders', [
            _Swatch('border', colors.border.subtle),
            _Swatch('borderStrong', colors.border.base),
          ]),
          _section('Semantic', [
            _Swatch('successColor', colors.feedback.success.solid),
            _Swatch('successSurface', colors.feedback.success.soft),
            _Swatch('successText', colors.feedback.success.onSoft),
            _Swatch('warningColor', colors.feedback.warning.solid),
            _Swatch('warningSurface', colors.feedback.warning.soft),
            _Swatch('warningText', colors.feedback.warning.onSoft),
            _Swatch('errorColor', colors.feedback.danger.solid),
            _Swatch('errorSurface', colors.feedback.danger.soft),
            _Swatch('errorText', colors.feedback.danger.onSoft),
            _Swatch('infoSurface', colors.feedback.info.soft),
            _Swatch('infoText', colors.feedback.info.onSoft),
            _Swatch(
              'urgencySurface',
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
