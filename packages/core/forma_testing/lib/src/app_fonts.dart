import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader, rootBundle;

/// Loads every font family declared in the test asset bundle's
/// `FontManifest.json` and registers it with a [FontLoader].
///
/// Flutter's widget tests render all text with a placeholder font unless the
/// real fonts are registered. Call this once (typically from a
/// `flutter_test_config.dart` or at the start of a golden test) so bundled
/// fonts rasterise for real.
///
/// Package fonts appear in the manifest with a `packages/<pkg>/` family prefix
/// (e.g. `packages/forma_theme_gestalar/Fraunces`); this registers them under
/// that same prefixed family, which is exactly how `TextStyle(package: …)`
/// resolves them, so bundled brand fonts render correctly.
///
/// A font not declared in any pubspec is *not* in the manifest; register it
/// from a file with [loadFontFiles], otherwise it falls back to the placeholder
/// test font. (Forma brands all bundle their fonts, so they are in the
/// manifest and this path covers them.)
///
/// Flutter always writes a `FontManifest.json` into the test bundle (an empty
/// list when the package declares no fonts), so a missing manifest is a broken
/// test setup and is allowed to throw.
Future<void> loadAppFonts() async {
  final manifestJson = await rootBundle.loadString('FontManifest.json');

  final manifest = (json.decode(manifestJson) as List<dynamic>)
      .cast<Map<String, dynamic>>();

  for (final family in manifest) {
    final familyName = family['family'] as String?;
    if (familyName == null) continue;

    final loader = FontLoader(familyName);
    final fonts = (family['fonts'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    for (final font in fonts) {
      final asset = font['asset'] as String?;
      if (asset == null) continue;
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}

/// Registers the font files at [paths] under [family].
///
/// For a font not declared in any pubspec and so absent from
/// `FontManifest.json` (e.g. one a test wants to load from an arbitrary file).
/// Paths are relative to the package under test (the working directory of
/// `flutter test`).
///
/// Pass one file per static weight, or a single variable font.
Future<void> loadFontFiles(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}
