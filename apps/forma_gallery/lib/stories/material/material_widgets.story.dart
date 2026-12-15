import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/forma_gallery.dart';
import 'package:material_ui/material_ui.dart';

/// "Material widgets" story — plain Material widgets whose styling comes from
/// the `ThemeData` the Forma theme engine builds (the mapped [ColorScheme] and
/// the dialog / snackbar / bottom-sheet / progress / checkbox sub-themes).
///
/// Forma components read the Forma extensions (`context.forma`), so the catalog
/// goldens otherwise never exercise the engine's Material-level mapping. This
/// story renders that mapping statically — every widget here is driven only by
/// `Theme.of(context)` and `context.forma`, with no colour literals — so when a
/// brand's [FormaMaterialSpec] turns the mapped scheme and the component
/// sub-themes on (e.g. a brand that was seed-only), the change shows in a
/// golden.
GalleryComponent materialWidgetsComponent() {
  return GalleryComponent(
    'Material widgets',
    docs: const ComponentDocs(
      description:
          'Plain Material widgets styled by the ThemeData the Forma theme '
          'engine builds: ColorScheme-driven buttons/switch, the themed '
          'checkbox, an inline AlertDialog, a BottomSheet surface, a real '
          'SnackBar and determinate progress indicators. The SnackBar renders '
          'on a settled frame via a completed animation, so its themed, '
          'legible content and action colours (from the v4 tokens, not the '
          'Material-seeded onInverseSurface/inversePrimary) show in the '
          'goldens. '
          'Everything is drawn from Theme.of(context) / context.forma with no '
          'colour literals.',
      codeSnippet: '''
// The engine maps a brand's FormaThemeData onto Material via FormaMaterialSpec.
Theme.of(context).colorScheme; // mapped scheme
Theme.of(context).dialogTheme; // dialog / checkbox / snackbar sub-themes''',
    ),
    useCases: [
      UseCase('Overview', (context, k) => const _MaterialWidgetsShowcase()),
    ],
  );
}

/// Static showcase of theme-driven Material widgets, laid out to fit the
/// mobile golden surface (720×900) without scrolling or overflow.
class _MaterialWidgetsShowcase extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(context, 'ColorScheme-driven controls'),
          const Row(
            children: [
              FilledButton(onPressed: _noop, child: Text('Filled')),
              SizedBox(width: 12),
              OutlinedButton(onPressed: _noop, child: Text('Outlined')),
              SizedBox(width: 12),
              TextButton(onPressed: _noop, child: Text('Text')),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Switch(value: true, onChanged: _noopBool),
              SizedBox(width: 8),
              Switch(value: false, onChanged: _noopBool),
              SizedBox(width: 24),
              Checkbox(value: true, onChanged: _noopNullableBool),
              SizedBox(width: 8),
              Checkbox(value: false, onChanged: _noopNullableBool),
            ],
          ),
          const SizedBox(height: 16),
          _label(context, 'Progress (determinate)'),
          const Row(
            children: [
              Expanded(child: LinearProgressIndicator(value: 0.6)),
              SizedBox(width: 24),
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(value: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _label(context, 'Dialog'),
          const SizedBox(
            height: 240,
            child: AlertDialog(
              title: Text('Confirmar ação'),
              content: Text('Diálogo tematizado pela marca.'),
              actions: [
                TextButton(onPressed: _noop, child: Text('Cancelar')),
                FilledButton(onPressed: _noop, child: Text('Confirmar')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _label(context, 'Bottom sheet'),
          SizedBox(
            height: 96,
            child: BottomSheet(
              enableDrag: false,
              onClosing: _noop,
              builder: (context) => SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Superfície de bottom sheet',
                    style: context.forma.typography.bodyMd.copyWith(
                      color: context.forma.colors.text.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _label(context, 'Snackbar'),
          // A real SnackBar, rendered on a settled frame with a completed
          // animation (no ScaffoldMessenger entry transition needed). Its
          // content and action colours come from the engine's snackBarTheme.
          const SnackBar(
            animation: kAlwaysCompleteAnimation,
            content: Text('Plantão confirmado'),
            action: SnackBarAction(label: 'DESFAZER', onPressed: _noop),
          ),
        ],
      ),
    );
  }

  /// A section heading in the theme's title style and primary text colour.
  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: context.forma.typography.titleSm.copyWith(
          color: context.forma.colors.text.primary,
        ),
      ),
    );
  }
}

void _noop() {}

void _noopBool(bool _) {}

void _noopNullableBool(bool? _) {}
