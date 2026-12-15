import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architecture guard: `forma_ui` components read their design tokens through
/// `context.forma` (the v4 `FormaThemeData`), never by looking a
/// `ThemeExtension` up directly with `Theme.of(context).extension<…>()`.
///
/// The v4 migration deleted every legacy theme extension (colours, typography
/// and shape) outright, so none can be named here. There is no longer any
/// sanctioned direct extension read in the library — the alert banner's
/// `urgencySurface` now comes from `context.forma.components`. This test fails
/// if any `lib/` file reaches for a `ThemeExtension` directly, so a component
/// cannot silently bypass `context.forma`.
void main() {
  // Matches any `ThemeExtension` lookup, e.g. `Theme.of(context).extension<X>`
  // or `.extension<X>()`.
  final extensionLookup = RegExp(r'\.extension<');

  List<File> dartFiles() =>
      Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

  test('no component under lib/ looks a ThemeExtension up directly', () {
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
      if (extensionLookup.hasMatch(file.readAsStringSync())) {
        offenders.add(
          '$relative looks a ThemeExtension up directly — read it through '
          '`context.forma` instead.',
        );
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'forma_ui components must read their tokens on `context.forma`, not '
          'via `Theme.of(context).extension<…>()`:\n${offenders.join('\n')}',
    );
  });
}
