// scripts/new_theme.dart
// Uso: dart scripts/new_theme.dart --name=artesier
import 'dart:io';

void main(List<String> args) {
  final name = args
      .firstWhere((a) => a.startsWith('--name='), orElse: () => '')
      .replaceFirst('--name=', '');

  if (name.isEmpty) {
    stderr.writeln('Uso: dart scripts/new_theme.dart --name=<slug>');
    exit(1);
  }

  final slug = name.toLowerCase().replaceAll(' ', '_');
  final pascal = slug
      .split('_')
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join();
  final dir = 'packages/brands/forma_theme_$slug';
  const templateDir = 'packages/brands/_template';
  // An existing brand that bundles Inter; its font + licence seed the new one.
  const fontSourceDir = 'packages/brands/forma_theme_plantao_facil/fonts';

  if (!Directory(templateDir).existsSync()) {
    stderr.writeln('Template directory not found: $templateDir');
    exit(1);
  }

  if (Directory(dir).existsSync()) {
    stderr.writeln('Directory already exists: $dir');
    exit(1);
  }

  _copyTemplate(templateDir, dir, slug, pascal);
  _copyFonts(fontSourceDir, '$dir/fonts');
  stdout
    ..writeln('Variante "$pascal" criada em $dir')
    ..writeln('   Proximos passos:')
    ..writeln('   1. Edite $dir/lib/tokens/${slug}_colors.dart')
    ..writeln('   2. Edite $dir/lib/theme/${slug}_theme.dart')
    ..writeln(
      '   3. A nova variante renderiza em Inter (fonte empacotada em '
      '$dir/fonts/). Troque pela sua tipografia quando tiver (atualize '
      'pubspec.yaml e, ao migrar para o pipeline de tokens, adicione '
      'tokens/brands/$slug/typography.json).',
    )
    ..writeln('   4. Adicione $dir em `workspace:` no pubspec.yaml da raiz')
    ..writeln(
      '   5. Registre o tema em apps/forma_gallery/lib/gallery_themes.dart',
    )
    ..writeln('   6. Rode: melos bootstrap')
    ..writeln(
      '   7. Gere os goldens do tema novo: melos run test:golden:update',
    );
}

void _copyTemplate(String src, String dst, String slug, String pascal) {
  final srcDir = Directory(src);

  for (final entity in srcDir.listSync(recursive: true)) {
    final relativePath = entity.path.substring(src.length);
    final newRelativePath = relativePath
        .replaceAll('template', slug)
        .replaceAll('Template', pascal);
    final newPath = '$dst$newRelativePath';

    if (entity is Directory) {
      Directory(newPath).createSync(recursive: true);
    } else if (entity is File) {
      final parent = File(newPath).parent;
      if (!parent.existsSync()) {
        parent.createSync(recursive: true);
      }

      var content = entity.readAsStringSync();
      content = content
          .replaceAll('template', slug)
          .replaceAll('Template', pascal)
          .replaceAll('TEMPLATE_SLUG', slug)
          .replaceAll('TemplatePascal', pascal);
      File(newPath).writeAsStringSync(content);
    }
  }
}

/// Copies the bundled Inter font and its OFL licence from an existing brand
/// package into the new one, so a scaffolded brand renders offline out of the
/// box (a brand must not depend on another brand, so each ships its own copy).
void _copyFonts(String srcDir, String dstDir) {
  final out = Directory(dstDir)..createSync(recursive: true);
  for (final name in const <String>['Inter.ttf', 'Inter-OFL.txt']) {
    final source = File('$srcDir/$name');
    if (!source.existsSync()) {
      stderr.writeln('Font source not found: ${source.path}');
      exit(1);
    }
    source.copySync('${out.path}/$name');
  }
}
