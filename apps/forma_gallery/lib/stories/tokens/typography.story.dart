import 'package:forma_core/forma_core.dart';
import 'package:forma_gallery/forma_gallery.dart';
import 'package:material_ui/material_ui.dart';

/// Typography story — displays the active brand's v4 [FormaTypeScale].
GalleryComponent typographyComponent() {
  return GalleryComponent(
    'Typography',
    docs: const ComponentDocs(
      description:
          'The Forma v4 type scale, named by role (displayHero → navLabel) '
          'rather than by pixel size, read from the active theme via '
          '`context.forma.typography`. Each brand bundles its own fonts.',
      codeSnippet: '''
Text('Título', style: context.forma.typography.headingLg);
Text('Corpo', style: context.forma.typography.bodyMd);''',
    ),
    useCases: [UseCase('Type Scale', (context, k) => const _TypographyScale())],
  );
}

class _TypographyScale extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final t = context.forma.typography;
    final samples = <(String, TextStyle)>[
      ('display', t.display),
      ('headingXl', t.headingXl),
      ('headingLg', t.headingLg),
      ('headingMd', t.headingMd),
      ('headingSm', t.headingSm),
      ('titleLg', t.titleLg),
      ('titleMd', t.titleMd),
      ('titleSm', t.titleSm),
      ('bodyLg', t.bodyLg),
      ('bodyMd', t.bodyMd),
      ('bodyMdStrong', t.bodyMdStrong),
      ('bodySm', t.bodySm),
      ('bodySmStrong', t.bodySmStrong),
      ('caption', t.caption),
      ('captionStrong', t.captionStrong),
      ('overline', t.overline),
      ('navLabel', t.navLabel),
      ('navLabelStrong', t.navLabelStrong),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, style) in samples) ...[
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 2),
            Text('The quick brown fox jumps over the lazy dog', style: style),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
