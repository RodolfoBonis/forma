// scripts/new_theme.dart
// Uso: dart scripts/new_theme.dart --name=artesier
import 'dart:io';

/// File extensions copied byte-for-byte (never string-substituted): fonts and
/// other binaries would be corrupted by `readAsStringSync` + `replaceAll`.
const _binaryExtensions = <String>{
  '.ttf',
  '.otf',
  '.ttc',
  '.woff',
  '.woff2',
  '.png',
  '.jpg',
  '.jpeg',
  '.webp',
};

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

  if (!Directory(templateDir).existsSync()) {
    stderr.writeln('Template directory not found: $templateDir');
    exit(1);
  }

  if (Directory(dir).existsSync()) {
    stderr.writeln('Directory already exists: $dir');
    exit(1);
  }

  _copyTemplate(templateDir, dir, slug, pascal);
  stdout
    ..writeln('Variante "$pascal" criada em $dir')
    ..writeln('   Proximos passos:')
    ..writeln('   1. Edite $dir/lib/tokens/${slug}_colors.dart')
    ..writeln('   2. Edite $dir/lib/theme/${slug}_theme.dart')
    ..writeln(
      '   3. A nova variante renderiza em Inter (fonte empacotada em '
      '$dir/fonts/, copiada do template). Troque pela sua tipografia quando '
      'tiver (atualize pubspec.yaml e, ao migrar para o pipeline de tokens, '
      'adicione tokens/brands/$slug/typography.json e shape.json).',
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

      // Fonts and other binaries are copied verbatim: reading them as a string
      // and running `replaceAll` would corrupt the bytes.
      if (_isBinary(entity.path)) {
        entity.copySync(newPath);
        continue;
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

bool _isBinary(String path) {
  final dot = path.lastIndexOf('.');
  if (dot < 0) return false;
  return _binaryExtensions.contains(path.substring(dot).toLowerCase());
}
