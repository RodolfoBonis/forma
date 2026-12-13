import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Guards the v4 decision that nothing in the workspace depends on
/// `google_fonts`: every brand bundles its own fonts and the type scale is
/// generated, so no package should declare `google_fonts` again.
///
/// Scans every `pubspec.yaml` under the repo (skipping `build`/`.dart_tool`)
/// for a `google_fonts:` dependency line (ignoring comments). This test file is
/// the one legitimate place the string appears in tracked Dart.
void main() {
  test('no pubspec in the workspace depends on google_fonts', () {
    // `dart test` runs with the tool package as the cwd; the repo root is two
    // levels up (tools/forma_tokens -> tools -> repo).
    final root = Directory(
      p.normalize(p.join(Directory.current.path, '..', '..')),
    );
    final dep = RegExp(r'^\s*google_fonts\s*:');

    final offenders = <String>[];
    for (final entity in root.listSync(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      if (p.basename(entity.path) != 'pubspec.yaml') continue;
      final rel = p.relative(entity.path, from: root.path);
      final segments = p.split(rel);
      if (segments.contains('build') || segments.contains('.dart_tool')) {
        continue;
      }
      for (final line in entity.readAsLinesSync()) {
        final trimmed = line.trimLeft();
        if (trimmed.startsWith('#')) continue; // a comment, not a dependency
        if (dep.hasMatch(line)) {
          offenders.add(rel);
          break;
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'These pubspecs re-introduce a google_fonts dependency; brands must '
          'bundle their fonts instead: ${offenders.join(', ')}',
    );
  });
}
