import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architecture guard: `forma_ui` components read the v4 theme contracts on
/// `context.forma`, never the legacy `ThemeExtension`s.
///
/// Phase 3a migrated every component off `FormaThemeExtension` (colours),
/// `FormaTypographyExtension` / `context.formaTypography` (typography) and
/// `FormaShapeExtension` / `context.formaShape` (shape + density) onto
/// `context.forma.colors`, `context.forma.typography`, `context.forma.shape`
/// and `context.forma.density`. This test fails if any file under `lib/`
/// reintroduces a legacy read, so the migration cannot silently regress.
void main() {
  // The legacy identifiers that must not appear in component code, each paired
  // with what to use instead (surfaced in the failure message).
  const replacements = <String, String>{
    'FormaThemeExtension': 'context.forma.colors.<group>.<slot>',
    'FormaTypographyExtension': 'context.forma.typography.<role>',
    'FormaShapeExtension': 'context.forma.shape.* / context.forma.density.*',
    'formaTypography': 'context.forma.typography.<role>',
    'formaShape': 'context.forma.shape.* / context.forma.density.*',
  };

  // The only sanctioned leftovers, with the reason each is allowed. Every entry
  // maps a `lib/`-relative file path to the legacy identifiers it may still
  // reference.
  //
  // `urgencySurface` is a domain-specific legacy-only slot (`legacyOnly` in
  // `tokens/contract/forma_contract.json`) with no v4 equivalent; it is read
  // from the legacy `FormaThemeExtension` until it is retired in v5. Every
  // other colour in that file already reads `context.forma.colors`.
  const allowList = <String, Set<String>>{
    'lib/src/components/feedback/forma_alert_banner.dart': {
      'FormaThemeExtension',
    },
  };

  List<File> dartFiles() =>
      Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

  test('no component under lib/ reads a legacy theme extension', () {
    final files = dartFiles();
    // Guard against a vacuous pass (e.g. the glob stops matching): forma_ui has
    // well over forty component files plus barrels.
    expect(
      files.length,
      greaterThanOrEqualTo(44),
      reason:
          'Expected to scan the full component tree; found only '
          '${files.length} files under lib/.',
    );

    final offenders = <String>[];
    for (final file in files) {
      final relative = file.path.replaceAll(r'\', '/');
      final allowed = allowList[relative] ?? const <String>{};
      final content = file.readAsStringSync();

      for (final entry in replacements.entries) {
        if (allowed.contains(entry.key)) continue;
        if (content.contains(entry.key)) {
          offenders.add(
            '$relative references `${entry.key}` — use `${entry.value}` '
            'instead.',
          );
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'forma_ui components must read the v4 contracts on `context.forma`, '
          'not the legacy theme extensions:\n${offenders.join('\n')}',
    );
  });

  test('the alert-banner exemption reads only urgencySurface on the legacy '
      'extension', () {
    final file = File('lib/src/components/feedback/forma_alert_banner.dart');
    expect(file.existsSync(), isTrue);
    final content = file.readAsStringSync();

    // Exactly one legacy lookup, held in a variable named `legacy`.
    expect(
      RegExp('extension<FormaThemeExtension>').allMatches(content).length,
      1,
      reason: 'The exemption should hold a single legacy lookup.',
    );
    // The only member access on that `legacy` object is `urgencySurface`; if a
    // second legacy member creeps in, this fails and the exemption must be
    // re-justified.
    final legacyMembers = RegExp(r'\blegacy\.([A-Za-z]+)')
        .allMatches(content)
        .map((m) => m.group(1))
        .toSet();
    expect(legacyMembers, <String>{'urgencySurface'});
  });
}
